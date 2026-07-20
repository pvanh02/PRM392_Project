import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/core/network/api_client.dart';
import 'package:project_prm/features/bookmarks/presentation/providers/bookmark_provider.dart';

class SuccessCameraPage extends StatefulWidget {
  const SuccessCameraPage({super.key});

  @override
  State<SuccessCameraPage> createState() => _SuccessCameraPageState();
}

class _SuccessCameraPageState extends State<SuccessCameraPage> with SingleTickerProviderStateMixin {
  bool _photoCaptured = false;
  bool _showFlash = false;
  final List<String> _capturedImages = [];
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _capturePhoto(OrigamiModel model) async {
    setState(() {
      _showFlash = true;
    });
    
    await Future.delayed(const Duration(milliseconds: 150));
    
    setState(() {
      _showFlash = false;
      // Simulate taking a different photo each time by adding a unique query param
      _capturedImages.add('${model.imageUrl}?seq=${_capturedImages.length}');
    });
  }

  Future<void> _saveSequence(OrigamiModel model, {bool skipPhoto = false}) async {
    if (_capturedImages.isEmpty && !skipPhoto) return;
    try {
      await ApiClient().dio.post('/usermemory', data: {
        'modelId': int.tryParse(model.id) ?? 0,
        'title': model.title,
        'description': 'Hoàn thành mẫu gấp ${model.title}',
        'imageUrls': _capturedImages,
      });
    } catch (e) {
      print("Error saving memory: $e");
    }

    if (mounted && !skipPhoto) {
      setState(() {
        _photoCaptured = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final model = ModalRoute.of(context)!.settings.arguments as OrigamiModel;

    return Scaffold(
      body: Stack(
        children: [
          // Simulated Camera Viewfinder or Success Image
          Positioned.fill(
            child: _photoCaptured 
                ? Image.network(
                    model.imageUrl,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: Colors.black87,
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Viewfinder box frame
                          Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Camera crop brackets in corners
                                Positioned(
                                  top: 20,
                                  left: 20,
                                  child: Container(width: 20, height: 2, color: AppColors.secondary),
                                ),
                                Positioned(
                                  top: 20,
                                  left: 20,
                                  child: Container(width: 2, height: 20, color: AppColors.secondary),
                                ),
                                Positioned(
                                  bottom: 20,
                                  right: 20,
                                  child: Container(width: 20, height: 2, color: AppColors.secondary),
                                ),
                                Positioned(
                                  bottom: 20,
                                  right: 20,
                                  child: Container(width: 2, height: 20, color: AppColors.secondary),
                                ),
                                
                                // Viewfinder instructions
                                const Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: Text(
                                    'Hãy hướng camera vào tác phẩm giấy của bạn',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      color: Colors.white70,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // Blurred Card overlay for info
          Positioned(
            left: 20,
            right: 20,
            bottom: 32,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_photoCaptured) ...[
                        // Success Badge
                        ScaleTransition(
                          scale: _pulseAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.workspace_premium,
                              color: AppColors.primaryContainer,
                              size: 40,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tuyệt vời!',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Chúc mừng bạn đã hoàn thành ${model.title}!',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            color: AppColors.onSurfaceVariant,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        
                        // Button: Capture Photo
                        InkWell(
                          onTap: () => _capturePhoto(model),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.secondary, AppColors.primary],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, color: Colors.white),
                                SizedBox(width: 10),
                                Text(
                                  'Chụp ảnh lưu kỷ niệm',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_capturedImages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => _saveSequence(model),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.save, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Hoàn thành & Lưu (${_capturedImages.length} ảnh)',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ] else ...[
                        // After photo captured, show options
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 44,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Ảnh của bạn đã được lưu!',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        Row(
                          children: [
                            // Share Button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Đã sao chép liên kết chia sẻ!'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.outline),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.share, size: 18),
                                    SizedBox(width: 8),
                                    Text('Chia sẻ', style: TextStyle(fontFamily: 'Outfit', fontSize: 14)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Save Button
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.home, size: 18),
                                    SizedBox(width: 8),
                                    Text('Trang chủ', style: TextStyle(fontFamily: 'Outfit', fontSize: 14)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      
                      const SizedBox(height: 12),
                      
                      // Skip camera link
                      if (!_photoCaptured)
                        TextButton(
                          onPressed: () async {
                            await _saveSequence(model, skipPhoto: true);
                            if (context.mounted) {
                              Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                            }
                          },
                          child: const Text(
                            'Bỏ qua & Về trang chủ',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              color: AppColors.onSurfaceVariant,
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Camera flash overlay animation
          if (_showFlash)
            Positioned.fill(
              child: Container(
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}
