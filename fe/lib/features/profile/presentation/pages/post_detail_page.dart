import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/core/network/api_client.dart';
import 'package:dio/dio.dart';
import '../../../recap/presentation/pages/recap_page.dart';
import '../../../recap/presentation/pages/community_page.dart';

class PostDetailPage extends StatefulWidget {
  const PostDetailPage({super.key});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  RecapMemoryItem? _post;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is RecapMemoryItem && _post == null) {
      _post = args;
    }
  }

  Future<void> _react(String reactionType) async {
    if (_post == null) return;
    try {
      final response = await ApiClient().dio.post(
        '/usermemory/${_post!.id}/react',
        data: {'reactionType': reactionType},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (mounted) {
          setState(() {
            _post = RecapMemoryItem(
              id: _post!.id,
              modelId: _post!.modelId,
              month: _post!.month,
              title: _post!.title,
              subtitle: _post!.subtitle,
              imageUrls: _post!.imageUrls,
              likesCount: data['likesCount'] ?? _post!.likesCount,
              heartsCount: data['heartsCount'] ?? _post!.heartsCount,
              sadsCount: data['sadsCount'] ?? _post!.sadsCount,
              hahasCount: data['hahasCount'] ?? _post!.hahasCount,
              isPublic: _post!.isPublic,
              hasCustomPhoto: _post!.hasCustomPhoto,
              user: _post!.user,
            );
          });
        }
      }
    } catch (_) {}
  }

  void _showReactionsBottomSheet() {
    if (_post == null) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return FutureBuilder(
          future: ApiClient().dio.get('/usermemory/${_post!.id}/reactions'),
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
                children: [
                  const Text(
                    'Danh sách tương tác',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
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
    if (_post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy bài viết.')),
      );
    }

    final post = _post!;
    final username = post.user?['username'] ?? 'Người dùng';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chi tiết bài viết',
          style: TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Author Header
            ListTile(
              leading: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/user-profile', arguments: username),
                child: CircleAvatar(
                  backgroundColor: AppColors.primaryContainer,
                  child: Text(
                    username.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              title: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/user-profile', arguments: username),
                child: Text(
                  username,
                  style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
              subtitle: Text(
                post.month,
                style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
              ),
            ),

            // Image / Video Recap
            if (post.imageUrls.isNotEmpty)
              SizedBox(
                height: MediaQuery.of(context).size.width, // square
                child: post.imageUrls.length > 1
                    ? AutoPlaySequence(imageUrls: post.imageUrls)
                    : Image.network(post.imageUrls.first, fit: BoxFit.cover),
              ),

            // Title & Description
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Reactions Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildReactionButton(Icons.thumb_up_alt_outlined, AppColors.primary, '${post.likesCount}', () => _react('Like')),
                    _buildReactionButton(Icons.favorite_border, Colors.red, '${post.heartsCount}', () => _react('Heart')),
                    _buildReactionButton(Icons.sentiment_very_satisfied, Colors.orange, '${post.hahasCount}', () => _react('Haha')),
                    _buildReactionButton(Icons.sentiment_dissatisfied, Colors.blueGrey, '${post.sadsCount}', () => _react('Sad')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // "Who reacted?" button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton(
                onPressed: _showReactionsBottomSheet,
                child: const Text(
                  'Xem ai đã tương tác',
                  style: TextStyle(fontFamily: 'Outfit', color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionButton(IconData icon, Color color, String count, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
