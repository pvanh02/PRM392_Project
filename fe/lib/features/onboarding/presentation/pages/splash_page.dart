import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  double _progress = 0.0;
  Timer? _timer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: const Interval(0.0, 0.8, curve: Curves.easeOutBack)),
    );

    _fadeController.forward();

    // Smooth progress simulation
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        if (_progress < 1.0) {
          _progress += 0.02;
        } else {
          _progress = 1.0;
          _timer?.cancel();
          _navigateToOnboarding();
        }
      });
    });
  }

  void _navigateToOnboarding() {
    Navigator.of(context).pushReplacementNamed('/onboarding');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Background Ethereal Glow
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.8,
                  colors: [
                    Color(0x11BDC2FF),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Decorative Corner Folds (Glassmorphic Accents)
          Positioned(
            top: -60,
            right: -60,
            child: Transform.rotate(
              angle: 45 * 3.14159 / 180,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                    )
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Transform.rotate(
              angle: 45 * 3.14159 / 180,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                    )
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Spacer(),
                    
                    // Logo and Brand Info
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Crane Logo with Glow
                        Container(
                          width: 160,
                          height: 160,
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.12),
                                blurRadius: 48,
                                spreadRadius: 12,
                              ),
                            ],
                          ),
                          child: Hero(
                            tag: 'app_logo',
                            child: Image.network(
                              'https://lh3.googleusercontent.com/aida/ADBb0ujsWJjrRu3wNUUgWsTfQ9qS8K13_J6nyBfBOc2PmDk30sXt9T7_0bd8mKFUOQRJpBFhHqfHfyLZ63EOIwgYujr1c3h8K5cggTeBn2BR_tOES11MYoo2kbsXZdQdwOc4wIsTx94OW8iDLv2ii_kGpXfjkzCvmIEhKWXanQ-TLPkKSr4EgYJVOK9zP6XleD8aAmA7ie6xhu7tdqXxm_b2lhbH0Z70vQHDvzf2mRlC71jP6CbKwWT86xernQ',
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.ac_unit_outlined,
                                  size: 80,
                                  color: AppColors.primary,
                                );
                              },
                            ),
                          ),
                        ),
                        
                        // Brand Name (Gradient Text)
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary, AppColors.primary],
                          ).createShader(bounds),
                          child: Text(
                            'FoldCraft',
                            style: textTheme.displayLarge?.copyWith(
                              color: Colors.white,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Slogan
                        Text(
                          'PRECISION IN EVERY FOLD',
                          style: textTheme.labelLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            letterSpacing: 3,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    
                    const Spacer(),
                    
                    // Loading and Footer
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 32.0),
                      child: Column(
                        children: [
                          // Loading Bar Indicator
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              height: 3,
                              width: 160,
                              child: LinearProgressIndicator(
                                value: _progress,
                                backgroundColor: AppColors.outlineVariant.withOpacity(0.5),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryContainer),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Version
                          Text(
                            'v1.0.0 (Local DB)',
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.onSurfaceVariant.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Systems status indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'SYSTEMS READY',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.onSurfaceVariant.withOpacity(0.4),
                                  fontSize: 9,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
