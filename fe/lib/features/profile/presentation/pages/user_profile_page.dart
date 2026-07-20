import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/core/network/api_client.dart';
import '../../../recap/presentation/pages/recap_page.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool _isLoading = true;
  Map<String, dynamic>? _profile;
  List<RecapMemoryItem> _posts = [];
  String _username = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is String && args != _username) {
      _username = args;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final profileRes = await ApiClient().dio.get('/user/$_username/profile');
      final postsRes = await ApiClient().dio.get('/user/$_username/posts');

      if (mounted) {
        setState(() {
          _profile = profileRes.data;
          _posts = (postsRes.data as List)
              .map((item) => RecapMemoryItem.fromJson(item))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải trang cá nhân.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _toggleFollow() async {
    if (_profile == null) return;
    final isFollowing = _profile!['isFollowing'] == true;

    try {
      if (isFollowing) {
        await ApiClient().dio.delete('/user/$_username/unfollow');
      } else {
        await ApiClient().dio.post('/user/$_username/follow');
      }
      await _loadProfile(); // Refresh profile data
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _getFirstImageUrl(RecapMemoryItem item) {
    if (item.imageUrls.isNotEmpty) {
      return item.imageUrls.first;
    }
    return 'https://images.unsplash.com/photo-1572945281704-75228ae7f13b?auto=format&fit=crop&q=80&w=400';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _username,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _profile == null
              ? const Center(child: Text('Không tìm thấy người dùng.'))
              : RefreshIndicator(
                  onRefresh: _loadProfile,
                  color: AppColors.primary,
                  child: CustomScrollView(
                    slivers: [
                      // Profile Header
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              // Avatar
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [AppColors.secondary, AppColors.primary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    _username.isNotEmpty ? _username[0].toUpperCase() : 'U',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Username
                              Text(
                                _username,
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Thành viên FoldCraft',
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 13,
                                  color: AppColors.onSurfaceVariant.withOpacity(0.7),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Stats Row
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildStat('${_profile!['postsCount'] ?? 0}', 'Bài viết'),
                                    Container(width: 1, height: 36, color: AppColors.outlineVariant.withOpacity(0.3)),
                                    _buildStat('${_profile!['followersCount'] ?? 0}', 'Followers'),
                                    Container(width: 1, height: 36, color: AppColors.outlineVariant.withOpacity(0.3)),
                                    _buildStat('${_profile!['followingCount'] ?? 0}', 'Following'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Follow / Unfollow Button
                              if (_profile!['isOwnProfile'] != true)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _toggleFollow,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _profile!['isFollowing'] == true
                                          ? Colors.white
                                          : AppColors.primary,
                                      foregroundColor: _profile!['isFollowing'] == true
                                          ? AppColors.primary
                                          : Colors.white,
                                      elevation: 0,
                                      side: _profile!['isFollowing'] == true
                                          ? const BorderSide(color: AppColors.primary, width: 1.5)
                                          : null,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                    ),
                                    child: Text(
                                      _profile!['isFollowing'] == true ? 'Đang theo dõi' : 'Theo dõi',
                                      style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Divider + Posts Title
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(color: AppColors.outlineVariant.withOpacity(0.3)),
                              const SizedBox(height: 8),
                              const Row(
                                children: [
                                  Icon(Icons.grid_on, color: AppColors.primary, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Bài viết',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),

                      // Posts Grid
                      _posts.isEmpty
                          ? const SliverToBoxAdapter(
                              child: SizedBox(
                                height: 200,
                                child: Center(
                                  child: Text(
                                    'Chưa có bài viết nào.',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              sliver: SliverGrid(
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 4,
                                  crossAxisSpacing: 4,
                                  childAspectRatio: 1,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final post = _posts[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(context, '/post-detail', arguments: post);
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8),
                                          image: DecorationImage(
                                            image: NetworkImage(_getFirstImageUrl(post)),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        child: post.imageUrls.length > 1
                                            ? Align(
                                                alignment: Alignment.topRight,
                                                child: Padding(
                                                  padding: const EdgeInsets.all(4),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black54,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: const Icon(Icons.videocam, color: Colors.white, size: 14),
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                    );
                                  },
                                  childCount: _posts.length,
                                ),
                              ),
                            ),

                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 12,
            color: AppColors.onSurfaceVariant.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}
