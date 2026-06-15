import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/features/bookmarks/presentation/providers/bookmark_provider.dart';

class FoldingStep {
  final int stepNumber;
  final String description;
  final String imageUrl;

  FoldingStep({
    required this.stepNumber,
    required this.description,
    required this.imageUrl,
  });
}

class ProcessViewPage extends StatefulWidget {
  const ProcessViewPage({super.key});

  @override
  State<ProcessViewPage> createState() => _ProcessViewPageState();
}

class _ProcessViewPageState extends State<ProcessViewPage> {
  int _currentStepIndex = 0;
  bool _isPlayingVideo = false;

  final List<FoldingStep> _mockSteps = [
    FoldingStep(
      stepNumber: 1,
      description: 'Bắt đầu với một tờ giấy vuông màu. Gấp đôi tờ giấy theo chiều dọc và chiều ngang để tạo hai nếp gấp giao nhau ở trung tâm, sau đó mở phẳng giấy ra.',
      imageUrl: 'https://images.unsplash.com/photo-1559982907-fb5782928507?q=80&w=400&auto=format&fit=crop',
    ),
    FoldingStep(
      stepNumber: 2,
      description: 'Lật ngược tờ giấy sang mặt trắng. Gấp chéo tờ giấy ở cả hai góc đối diện nhau tạo thành hình chữ X, rồi tiếp tục mở phẳng tờ giấy ra.',
      imageUrl: 'https://images.unsplash.com/photo-1605721911519-3dfeb3be25e7?q=80&w=400&auto=format&fit=crop',
    ),
    FoldingStep(
      stepNumber: 3,
      description: 'Đưa các góc của tờ giấy chụm lại với nhau dọc theo các nếp gấp đã tạo. Ép phẳng giấy xuống để tạo thành một hình vuông nhỏ hơn (Cấu trúc Square Base).',
      imageUrl: 'https://images.unsplash.com/photo-1544816155-12df9643f363?q=80&w=400&auto=format&fit=crop',
    ),
    FoldingStep(
      stepNumber: 4,
      description: 'Gấp hai mép bên của hình vuông vào đường nếp gấp trung tâm ở lớp trên cùng. Tiếp tục gấp phần chóp tam giác phía trên xuống.',
      imageUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=400&auto=format&fit=crop',
    ),
    FoldingStep(
      stepNumber: 5,
      description: 'Mở hai mép vừa gấp ra, kéo lớp giấy trên cùng từ dưới lên và ấn phẳng theo các nếp gấp cũ để tạo thành hình thoi dài (Cấu trúc Petal Fold). Lặp lại tương tự ở mặt sau.',
      imageUrl: 'https://images.unsplash.com/photo-1516259762381-22954d7d3ad2?q=80&w=400&auto=format&fit=crop',
    ),
  ];

  void _onNextStep(OrigamiModel model) {
    if (_currentStepIndex < _mockSteps.length - 1) {
      setState(() {
        _currentStepIndex++;
        _isPlayingVideo = false;
      });
    } else {
      // Completed last step! Route to success camera view
      Navigator.of(context).pushReplacementNamed('/success-camera', arguments: model);
    }
  }

  void _onPrevStep() {
    if (_currentStepIndex > 0) {
      setState(() {
        _currentStepIndex--;
        _isPlayingVideo = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final model = ModalRoute.of(context)!.settings.arguments as OrigamiModel;

    final step = _mockSteps[_currentStepIndex];
    final double progress = (_currentStepIndex + 1) / _mockSteps.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.primary),
          onPressed: () {
            // Confirm quit tutorial dialog
            showDialog(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Thoát hướng dẫn?'),
                content: const Text('Tiến trình gấp giấy của bạn sẽ không được lưu lại. Bạn chắc chắn muốn thoát?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(c);
                      Navigator.pop(context);
                    },
                    child: const Text('Thoát', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            );
          },
        ),
        title: Text(
          model.title,
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.primary),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress tracker bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bước ${_currentStepIndex + 1} / ${_mockSteps.length}',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}% hoàn thành',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          color: AppColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.outlineVariant.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),

            // Step illustration / Video display card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Image Display
                      Positioned.fill(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _isPlayingVideo
                              ? Container(
                                  key: const ValueKey('video'),
                                  color: Colors.black87,
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.slow_motion_video, color: Colors.white, size: 64),
                                        SizedBox(height: 12),
                                        Text(
                                          'Đang tải video hướng dẫn 3D...',
                                          style: TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'Outfit'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Image.network(
                                  step.imageUrl,
                                  key: ValueKey(step.stepNumber),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (c, e, s) => Container(color: AppColors.surfaceContainer),
                                ),
                        ),
                      ),
                      
                      // Floating Action Button overlay for play
                      if (!_isPlayingVideo)
                        Positioned(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _isPlayingVideo = true;
                              });
                            },
                            borderRadius: BorderRadius.circular(36),
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow,
                                color: AppColors.primary,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Step Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Container(
                constraints: const BoxConstraints(minHeight: 88),
                child: Text(
                  step.description,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    height: 1.6,
                    color: AppColors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Footer controls row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Row(
                children: [
                  // Prev Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _currentStepIndex > 0 ? _onPrevStep : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.arrow_back, size: 20),
                          SizedBox(width: 8),
                          Text('Trở về', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Next / Complete Button
                  Expanded(
                    child: InkWell(
                      onTap: () => _onNextStep(model),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.secondary, AppColors.primary],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentStepIndex == _mockSteps.length - 1 ? 'Hoàn thành' : 'Tiếp tục',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Outfit',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _currentStepIndex == _mockSteps.length - 1 ? Icons.check : Icons.arrow_forward,
                              size: 20,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
