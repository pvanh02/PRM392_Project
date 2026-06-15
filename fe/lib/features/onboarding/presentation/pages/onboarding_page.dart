import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  final int _totalSlides = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onNext() {
    if (_currentIndex < _totalSlides - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _onSkip() {
    _pageController.animateToPage(
      _totalSlides - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Header Actions
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerRight,
                child: _currentIndex == _totalSlides - 1
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: _onSkip,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.5),
                          foregroundColor: AppColors.onSurfaceVariant,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Skip',
                          style: textTheme.labelLarge?.copyWith(fontSize: 14),
                        ),
                      ),
              ),
            ),
          ),

          // Sliding Content
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: [
              // Slide 1
              _buildSlide(
                context,
                title: 'Học gấp dễ dàng',
                description: 'Bắt đầu từ những nếp gấp đơn giản nhất đến những tác phẩm nghệ thuật phức tạp.',
                imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuB_XMhIECSlN3R72S5gY0GbWZcNOWNqklAm3bVqxQs8v4FNh2WhN7EgxSZUs4V9WvGS2Af5aS7gw29cZxkc2nwGa9hCvnJ470drYF78z_VizyVSEZtpVyoBOZ8tTqtCtWs-BQ3h5J0eck2DJ9loTk8W02IZCNb7AuLqgmC-hJxWv2MWgCxUgcxW5yevgJ45A5P0LZqv3tnWqF4iEtBUCSFvRr6Y1QNzMQwn2vLMhgxBe_98BCBLcvaL7KWPs-dheJjHObtT9mkexHQ',
                glowColors: [AppColors.secondary.withOpacity(0.1), AppColors.primary.withOpacity(0.05)],
              ),
              // Slide 2
              _buildSlide(
                context,
                title: 'Gấp giấy từng bước',
                description: 'Hướng dẫn trực quan theo thời gian thực giúp bạn hoàn thành mọi mẫu gấp hoàn hảo.',
                imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCfolBknvqxb-BXQr_9ap_nFTp6Q-c7yDaZfwAzneED2-yxFnegbk36FcjbT5N43MEr5pzKuJtB6zpIxl2GjLlPcYqB1Pj6oQMuEdHGzEYDwhrTzPKNAStrGpX7mTFJao6xzLZj3BD7POjN2lKW_ho4-S3DCZP94pvXY10d3KiNaBr7ZOAybtAtelKQViCFgJ8_9knylUslQfulnC9YHCXIzdg9it0ga0BqhHdcL-1MKmcI3vOTKBqu7jeckc-0xFEeqltPxXjrAtw',
                glowColors: [AppColors.secondary.withOpacity(0.1), AppColors.primary.withOpacity(0.05)],
                isMockUI: true,
              ),
              // Slide 3
              _buildSlide(
                context,
                title: 'Ghi nhận thành quả',
                description: 'Lưu giữ khoảnh khắc hoàn thành và chia sẻ bộ sưu tập của bạn với cộng đồng.',
                imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAQXIXX6hTmbl2cHrKx513Kk8tCOzHpZNUjLqiypR9iPz35pulxHBJwznmDjD66wAmP_y1AN1EC-5P2-eJy-C9jJqvZ7Dd_VoIxSbnuSK2hNeBud8_bVuf71gUBwT4N_eAdW2S8odkyp7BUSysTh8g-V3boW0gFopXeJOnjdO6mpdsWKvJTU63O1vcaExfpNfAVt_FAYbVsKRQIGoLiiMwnXNyV2EL7lg7aPzhnxkxLicdehyEgpHMRPOOAF7AYjf7Taqcw8shVUA0',
                glowColors: [AppColors.secondary.withOpacity(0.1), AppColors.primary.withOpacity(0.05)],
                isAchievement: true,
              ),
            ],
          ),

          // Bottom Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 128,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_totalSlides, (index) => _buildIndicatorDot(index)),
                  ),
                  const SizedBox(height: 24),
                  
                  // Action Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.secondary, AppColors.primary],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: _currentIndex == _totalSlides - 1 ? 32.0 : 24.0,
                                vertical: 14.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _currentIndex == _totalSlides - 1 ? 'Bắt đầu ngay' : 'Next',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                if (_currentIndex != _totalSlides - 1) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward, size: 20),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorDot(int index) {
    final bool isActive = index == _currentIndex;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.outlineVariant,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildSlide(
    BuildContext context, {
    required String title,
    required String description,
    required String imageUrl,
    required List<Color> glowColors,
    bool isMockUI = false,
    bool isAchievement = false,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Decorative Illustration Box
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 320),
              height: 320,
              margin: const EdgeInsets.only(bottom: 48),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Glow Effect
                  Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: glowColors,
                      ),
                    ),
                  ),
                  
                  // Main graphic content
                  if (isMockUI)
                    _buildMockUI(imageUrl)
                  else if (isAchievement)
                    _buildAchievementGraphic(imageUrl)
                  else
                    // Simple Crane Progression Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        height: 260,
                        errorBuilder: (c, e, s) => const Icon(Icons.image, size: 100),
                      ),
                    ),
                ],
              ),
            ),
            
            // Text Details
            Text(
              title,
              style: textTheme.headlineMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 120), // Spacing for bottom controls
          ],
        ),
      ),
    );
  }

  Widget _buildMockUI(String imageUrl) {
    return Container(
      width: 180,
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow,
                  size: 14,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 80,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tutorial image
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (c, e, s) => Container(color: AppColors.surfaceContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Skeleton details
          Container(
            width: double.infinity,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withOpacity(0.8),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: '75%'.widthPercent(160), // standard fallback helper
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withOpacity(0.8),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementGraphic(String imageUrl) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main Crane / Trophy photo
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              imageUrl,
              width: 220,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const Icon(Icons.workspace_premium, size: 80),
            ),
          ),
        ),
        // Overlaid premium badge
        Positioned(
          bottom: -10,
          right: -10,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(2, 4),
                )
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: Colors.amber,
                  size: 24,
                ),
                SizedBox(height: 2),
                Text(
                  '100%',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Extension helper to parse percentage string representation
extension WidthPercentage on String {
  double widthPercent(double parentWidth) {
    final val = double.tryParse(replaceAll('%', '')) ?? 100.0;
    return parentWidth * (val / 100.0);
  }
}
