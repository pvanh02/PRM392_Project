import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:project_prm/core/theme/app_colors.dart';
import 'package:project_prm/core/network/api_client.dart';
import 'package:project_prm/features/bookmarks/presentation/providers/bookmark_provider.dart';

class ModelDetailsPage extends StatelessWidget {
  const ModelDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final model = ModalRoute.of(context)!.settings.arguments as OrigamiModel;
    final bookmarkProvider = Provider.of<BookmarkProvider>(context);
    final isBookmarked = bookmarkProvider.isBookmarked(model.id);

    return Scaffold(
      body: Stack(
        children: [
          // Banner Image (Top 40% of screen)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    model.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: AppColors.surfaceContainer),
                  ),
                ),
                // Gradient overlay to make text readable
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                          Colors.black.withOpacity(0.6),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Header app actions
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: isBookmarked ? AppColors.secondary : AppColors.primary,
                        ),
                        onPressed: () {
                          bookmarkProvider.toggleBookmark(model.id);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Detail Content (Bottom overlapping card)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.6,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                  // Title and Difficulty row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          model.title,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(model.difficulty).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          model.difficulty,
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            color: _getDifficultyColor(model.difficulty),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Rating and Stats Info row
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        model.rating.toString(),
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${model.steps} bước',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        model.duration,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.outlineVariant, height: 1),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'Giới thiệu',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getMockDescription(model.title),
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      color: AppColors.onSurfaceVariant,
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Materials Needed
                  const Text(
                    'Chuẩn bị nguyên liệu',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.check, color: AppColors.secondary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        '1 tờ giấy vuông origami màu (kích thước 15x15cm)',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 14, color: AppColors.onSurface),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.check, color: AppColors.secondary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Bàn tay khéo léo & sự kiên nhẫn',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 14, color: AppColors.onSurface),
                      ),
                    ],
                  ),
                  
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  // Start button CTA
                  StatefulBuilder(
                    builder: (context, setState) {
                      bool _isFetching = false;
                      return InkWell(
                        onTap: _isFetching ? null : () async {
                          setState(() { _isFetching = true; });
                          try {
                            // Fetch detailed model with steps
                            final response = await ApiClient().dio.get('/origami/${model.id}');
                            if (response.statusCode == 200) {
                              final detailedModel = OrigamiModel.fromJson(response.data);
                              if (context.mounted) {
                                Navigator.of(context).pushNamed('/process-view', arguments: detailedModel);
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Lỗi tải dữ liệu hướng dẫn gấp'))
                              );
                            }
                          } finally {
                            setState(() { _isFetching = false; });
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 18),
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
                          child: _isFetching 
                            ? const SizedBox(
                                height: 24, width: 24, 
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                              )
                            : const Text(
                                'Bắt đầu gấp ngay',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Dễ':
        return AppColors.success;
      case 'Trung bình':
        return AppColors.warning;
      case 'Khó':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  String _getMockDescription(String title) {
    if (title.contains('hạc')) {
      return 'Mẫu gấp hạc giấy truyền thống tượng trưng cho hòa bình, hy vọng và sự may mắn. Đây là mẫu gấp kinh điển nhất phù hợp cho mọi lứa tuổi bắt đầu học nghệ thuật gấp giấy Origami.';
    } else if (title.contains('Rồng')) {
      return 'Tác phẩm gấp rồng thần thoại vô cùng tinh xảo với các chi tiết vảy, sừng và đuôi uốn lượn. Đòi hỏi kỹ thuật gấp xếp nhiều lớp chồng và sự kiên nhẫn cao độ từ nghệ nhân.';
    } else if (title.contains('Bướm')) {
      return 'Mẫu gấp bướm xuân nhẹ nhàng kết hợp các nếp gấp quạt tinh tế để tạo độ bồng bềnh cho đôi cánh. Thích hợp trang trí hộp quà tặng hoặc treo tường nghệ thuật.';
    } else {
      return 'Mẫu gấp ếch nhảy vui nhộn có thể bật nhảy khi nhấn nhẹ vào phần đuôi. Đây là mẫu gấp truyền thống thú vị và có độ tương tác cao sau khi hoàn thành.';
    }
  }
}
