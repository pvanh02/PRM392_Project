import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/core/network/api_client.dart';
import 'package:project_prm/features/auth/presentation/providers/auth_provider.dart';
import 'folding_history_page.dart';
import 'user_info_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  
  int _completedCount = 0;
  String _totalTime = '0h';
  String _title = 'Học việc';

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final responses = await Future.wait([
        ApiClient().dio.get('/user/me'),
        ApiClient().dio.get('/recap/my-recap')
      ]);

      final userData = responses[0].data;
      final List<dynamic> recaps = responses[1].data;

      int count = recaps.length;
      String title = 'Học việc';
      if (count >= 15) {
        title = 'Nghệ nhân';
      } else if (count >= 5) title = 'Thợ gấp';

      double hours = (count * 15) / 60.0;
      String timeStr = hours > 0 ? '${hours.toStringAsFixed(1)}h' : '0h';

      if (mounted) {
        setState(() {
          _userData = userData;
          _completedCount = count;
          _title = title;
          _totalTime = timeStr;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Hồ sơ cá nhân',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.primary),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User info header
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.secondaryContainer,
                      backgroundImage: const NetworkImage(
                        'https://lh3.googleusercontent.com/a/default-user=s120-c',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _userData?['username'] ?? 'Người dùng',
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userData?['email'] ?? '',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Statistics Section
              const Text(
                'Thành tích của bạn',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  _buildStatCard(
                    context,
                    title: 'Đã hoàn thành',
                    value: '$_completedCount',
                    icon: Icons.check_circle_outline,
                    iconColor: AppColors.success,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    context,
                    title: 'Thời gian gấp',
                    value: _totalTime,
                    icon: Icons.access_time,
                    iconColor: AppColors.warning,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    context,
                    title: 'Danh hiệu',
                    value: _title,
                    icon: Icons.workspace_premium_outlined,
                    iconColor: AppColors.primaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Settings Options
              const Text(
                'Tùy chọn',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.auto_awesome,
                      title: 'Nhìn lại hành trình',
                      onTap: () {
                        Navigator.pushNamed(context, '/recap');
                      },
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.history_edu,
                      title: 'Lịch sử gấp giấy',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FoldingHistoryPage()),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.person_outline,
                      title: 'Thông tin cá nhân',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserInfoPage()),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.logout,
                      title: 'Đăng xuất',
                      titleColor: AppColors.error,
                      iconColor: AppColors.error,
                      showChevron: false,
                      onTap: () {
                        // Confirm logout then redirect
                        showDialog(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('Đăng xuất'),
                            content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c),
                                child: const Text('Hủy'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(c);
                                  await Provider.of<AuthProvider>(context, listen: false).logout();
                                  if (mounted) {
                                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                                  }
                                },
                                child: const Text('Đăng xuất', style: TextStyle(color: AppColors.error)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
    Color? iconColor,
    bool showChevron = true,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.primary),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w500,
          color: titleColor ?? AppColors.primary,
          fontSize: 15,
        ),
      ),
      trailing: showChevron 
          ? const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant, size: 20) 
          : null,
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: AppColors.outlineVariant.withOpacity(0.3),
    );
  }
}
