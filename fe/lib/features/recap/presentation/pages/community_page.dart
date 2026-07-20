import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import 'recap_page.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  List<RecapMemoryItem> _feed = [];
  bool _isLoading = true;
  String? _currentUsername;

  @override
  void initState() {
    super.initState();
    _fetchFeed();
  }

  Future<void> _fetchFeed() async {
    try {
      try {
        final meRes = await ApiClient().dio.get('/user/me');
        _currentUsername = meRes.data['username'];
      } catch (_) {}

      final response = await ApiClient().dio.get('/recap/community');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        if (mounted) {
          setState(() {
            _feed = data.map((item) => RecapMemoryItem.fromJson(item)).toList();
            _isLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  Future<void> _react(int memoryId, String type) async {
    try {
      final response = await ApiClient().dio.post(
        '/usermemory/$memoryId/react',
        data: {'reactionType': type},
      );
      if (response.statusCode == 200) {
        final likes = response.data['likes'] as int;
        final hearts = response.data['hearts'] as int;
        final sads = response.data['sads'] as int;
        final hahas = response.data['hahas'] as int;
        setState(() {
          final index = _feed.indexWhere((m) => m.id == memoryId);
          if (index != -1) {
            final old = _feed[index];
            _feed[index] = RecapMemoryItem(
              id: old.id,
              modelId: old.modelId,
              month: old.month,
              title: old.title,
              subtitle: old.subtitle,
              imageUrls: old.imageUrls,
              likesCount: likes,
              heartsCount: hearts,
              sadsCount: sads,
              hahasCount: hahas,
              isPublic: old.isPublic,
              hasCustomPhoto: old.hasCustomPhoto,
              user: old.user,
            ); 
          }
        });
      }
    } catch (e) {
      if (mounted ) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Có lỗi xảy ra khi cập nhật cảm xúc.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _unshare(int memoryId) async {
    try {
      final response = await ApiClient().dio.put('/usermemory/$memoryId/unshare');
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _feed.removeWhere((item) => item.id == memoryId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã thu hồi bài viết thành công!'), backgroundColor: AppColors.success),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể thu hồi bài viết lúc này.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showReactionsBottomSheet(int memoryId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return FutureBuilder(
          future: ApiClient().dio.get('/usermemory/$memoryId/reactions'),
          builder: (context, AsyncSnapshot<Response> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return const SizedBox(height: 300, child: Center(child: Text('Không thể tải danh sách')));
            }
            
            final List<dynamic> reactions = snapshot.data!.data;
            if (reactions.isEmpty) {
              return const SizedBox(height: 300, child: Center(child: Text('Chưa có ai tương tác')));
            }

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              height: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Danh sách tương tác', style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: reactions.length,
                      itemBuilder: (context, index) {
                        final r = reactions[index];
                        final type = r['reactionType'] as String;
                        IconData iconData = Icons.thumb_up;
                        Color iconColor = AppColors.primary;
                        if (type == 'Heart') { iconData = Icons.favorite; iconColor = Colors.red; }
                        else if (type == 'Haha') { iconData = Icons.sentiment_very_satisfied; iconColor = Colors.orange; }
                        else if (type == 'Sad') { iconData = Icons.sentiment_dissatisfied; iconColor = Colors.blueGrey; }

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryContainer,
                            child: Text(r['username'].toString().substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(r['username'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          trailing: Icon(iconData, color: iconColor),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cộng đồng FoldCraft', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: AppColors.primary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchFeed,
        color: AppColors.primary,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _feed.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                      const Center(child: Text('Chưa có bài chia sẻ nào.', style: TextStyle(color: AppColors.onSurfaceVariant))),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: _feed.length,
                    itemBuilder: (context, index) {
                      final item = _feed[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ListTile(
                              leading: GestureDetector(
                                onTap: () {
                                  final username = item.user?['username'];
                                  if (username != null) {
                                    Navigator.pushNamed(context, '/user-profile', arguments: username);
                                  }
                                },
                                child: CircleAvatar(
                                  backgroundColor: AppColors.primaryContainer,
                                  child: Text(
                                    item.user?['username']?.toString().substring(0, 1).toUpperCase() ?? 'U',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              title: GestureDetector(
                                onTap: () {
                                  final username = item.user?['username'];
                                  if (username != null) {
                                    Navigator.pushNamed(context, '/user-profile', arguments: username);
                                  }
                                },
                                child: Text(
                                  item.user?['username'] ?? 'Người dùng',
                                  style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ),
                              subtitle: Text(
                                item.month,
                                style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                              ),
                              trailing: item.user?['username'] == _currentUsername
                                  ? IconButton(
                                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                      onPressed: () => _unshare(item.id),
                                    )
                                  : null,
                            ),
                            if (item.imageUrls.isNotEmpty)
                              SizedBox(
                                height: 250,
                                child: AutoPlaySequence(imageUrls: item.imageUrls),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title, style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                                  const SizedBox(height: 4),
                                  Text(item.subtitle, style: const TextStyle(fontFamily: 'Outfit', fontSize: 14, color: AppColors.onSurfaceVariant)),
                                ],
                              ),
                            ),
                            // Tương tác
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () => _react(item.id, 'Like'),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.thumb_up_alt_outlined, color: AppColors.primary),
                                            const SizedBox(width: 4),
                                            Text('${item.likesCount}'),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      InkWell(
                                        onTap: () => _react(item.id, 'Heart'),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.favorite_border, color: Colors.red),
                                            const SizedBox(width: 4),
                                            Text('${item.heartsCount}'),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      InkWell(
                                        onTap: () => _react(item.id, 'Haha'),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.sentiment_very_satisfied, color: Colors.orange),
                                            const SizedBox(width: 4),
                                            Text('${item.hahasCount}'),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      InkWell(
                                        onTap: () => _react(item.id, 'Sad'),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.sentiment_dissatisfied, color: Colors.blueGrey),
                                            const SizedBox(width: 4),
                                            Text('${item.sadsCount}'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () => _showReactionsBottomSheet(item.id),
                                    child: const Text('Ai đã tương tác?', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class AutoPlaySequence extends StatefulWidget {
  final List<String> imageUrls;
  const AutoPlaySequence({super.key, required this.imageUrls});

  @override
  State<AutoPlaySequence> createState() => _AutoPlaySequenceState();
}

class _AutoPlaySequenceState extends State<AutoPlaySequence> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: widget.imageUrls.length * 2))..repeat();
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void didUpdateWidget(AutoPlaySequence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrls.length != widget.imageUrls.length) {
      _controller.duration = Duration(seconds: widget.imageUrls.length * 2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      if (_isPlaying) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
      _isPlaying = !_isPlaying;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) return const SizedBox();
    if (widget.imageUrls.length == 1) {
      return Image.network(widget.imageUrls[0], fit: BoxFit.cover);
    }
    int frameIndex = (_controller.value * widget.imageUrls.length).floor().clamp(0, widget.imageUrls.length - 1);
    
    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(widget.imageUrls[frameIndex], fit: BoxFit.cover, gaplessPlayback: true),
          if (!_isPlaying)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              value: _controller.value,
              backgroundColor: Colors.black54,
              color: AppColors.primary,
              minHeight: 6,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.videocam, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text('Video Recap', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
