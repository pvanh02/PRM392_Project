import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // Interactivity: card rotation tilt effect
  double _rotateX = 0.0;
  double _rotateY = 0.0;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onMouseMove(PointerEvent details, Size size) {
    // Calculate tilt angles based on cursor position relative to the screen center
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    setState(() {
      _rotateX = (centerY - details.position.dy) / 10000; // very subtle
      _rotateY = (details.position.dx - centerX) / 10000;
    });
  }

  void _onMouseLeave() {
    setState(() {
      _rotateX = 0.0;
      _rotateY = 0.0;
    });
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(
        _usernameController.text,
        _passwordController.text,
      );

      if (success) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Đăng nhập thất bại'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Ambient Background Folds (asymmetric gradients)
          Positioned(
            top: -size.height * 0.1,
            left: -size.width * 0.1,
            width: size.width * 0.6,
            height: size.height * 0.4,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryContainer.withOpacity(0.12),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.1,
            right: -size.width * 0.1,
            width: size.width * 0.5,
            height: size.height * 0.4,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryContainer.withOpacity(0.08),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: const SizedBox.shrink(),
              ),
            ),
          ),

          // Main Scrollable Body
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: MouseRegion(
                onHover: (event) => _onMouseMove(event, size),
                onExit: (_) => _onMouseLeave(),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001) // perspective
                          ..rotateX(_rotateX)
                          ..rotateY(_rotateY),
                        alignment: Alignment.center,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 440),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryContainer.withOpacity(0.04),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo icon
                                Container(
                                  width: 80,
                                  height: 80,
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                      )
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.network(
                                      'https://lh3.googleusercontent.com/aida/ADBb0ujsWJjrRu3wNUUgWsTfQ9qS8K13_J6nyBfBOc2PmDk30sXt9T7_0bd8mKFUOQRJpBFhHqfHfyLZ63EOIwgYujr1c3h8K5cggTeBn2BR_tOES11MYoo2kbsXZdQdwOc4wIsTx94OW8iDLv2ii_kGpXfjkzCvmIEhKWXanQ-TLPkKSr4EgYJVOK9zP6XleD8aAmA7ie6xhu7tdqXxm_b2lhbH0Z70vQHDvzf2mRlC71jP6CbKwWT86xernQ',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                
                                // Welcome Text
                                Text(
                                  'Chào mừng bạn quay lại!',
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tiếp tục hành trình sáng tạo cùng FoldCraft.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 32),

                                // Username Input
                                TextFormField(
                                  controller: _usernameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Email hoặc Tên đăng nhập',
                                    prefixIcon: Icon(Icons.mail_outline, color: AppColors.onSurfaceVariant),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Vui lòng nhập email hoặc tên đăng nhập';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Password Input
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText: 'Mật khẩu',
                                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.onSurfaceVariant),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Vui lòng nhập mật khẩu';
                                    }
                                    if (value.length < 6) {
                                      return 'Mật khẩu phải chứa ít nhất 6 ký tự';
                                    }
                                    return null;
                                  },
                                ),
                                
                                // Forgot Password Link
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pushNamed('/auth', arguments: 'forgot');
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.secondary,
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Quên mật khẩu?',
                                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ),

                                // Login Button (Teal-to-blue gradient)
                                Consumer<AuthProvider>(
                                  builder: (context, authProvider, child) {
                                    return InkWell(
                                      onTap: authProvider.isLoading ? null : _handleLogin,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [AppColors.secondary, AppColors.primaryContainer],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primaryContainer.withOpacity(0.12),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            )
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: authProvider.isLoading 
                                          ? const SizedBox(
                                              height: 24, 
                                              width: 24, 
                                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                            )
                                          : const Text(
                                              'Đăng nhập',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                      ),
                                    );
                                  }
                                ),
                                const SizedBox(height: 20),

                                // Divider "Or"
                                Row(
                                  children: [
                                    Expanded(child: Divider(color: AppColors.outlineVariant.withOpacity(0.5))),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Text(
                                        'Hoặc',
                                        style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
                                      ),
                                    ),
                                    Expanded(child: Divider(color: AppColors.outlineVariant.withOpacity(0.5))),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Social login (Google)
                                OutlinedButton(
                                  onPressed: () {
                                    // Social Login mock success
                                    Navigator.of(context).pushReplacementNamed('/home');
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.onSurfaceVariant,
                                    side: const BorderSide(color: AppColors.outlineVariant),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    backgroundColor: Colors.white,
                                    minimumSize: const Size(double.infinity, 48),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.network(
                                        'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/24px-Google_%22G%22_logo.svg.png',
                                        width: 18,
                                        height: 18,
                                        errorBuilder: (c, e, s) => const Icon(Icons.g_mobiledata, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Đăng nhập với Google',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // Footer Link: SignUp
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Chưa có tài khoản? ',
                                      style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 14),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).pushNamed('/auth', arguments: 'register');
                                      },
                                      child: const Text(
                                        'Đăng ký tài khoản mới',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
