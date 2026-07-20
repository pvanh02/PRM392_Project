import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project_prm/core/theme/app_colors.dart';

import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';

import 'dart:convert';

class RecapMemoryItem {
  final int id;
  final int? modelId;
  final String month;
  final String title;
  final String subtitle;
  final List<String> imageUrls;
  final int likesCount;
  final int heartsCount;
  final int sadsCount;
  final int hahasCount;
  final bool isPublic;
  final bool hasCustomPhoto;
  final Map<String, dynamic>? user;

  const RecapMemoryItem({
    required this.id,
    this.modelId,
    required this.month,
    required this.title,
    required this.subtitle,
    required this.imageUrls,
    this.likesCount = 0,
    this.heartsCount = 0,
    this.sadsCount = 0,
    this.hahasCount = 0,
    this.isPublic = false,
    this.hasCustomPhoto = true,
    this.user,
  });

  factory RecapMemoryItem.fromJson(Map<String, dynamic> json) {
    String monthStr = 'Tháng ?';
    if (json['createdAt'] != null) {
      try {
        DateTime date = DateTime.parse(json['createdAt']);
        monthStr = 'Tháng ${date.month}';
      } catch (e) {
        // ignore
      }
    }
    
    final origami = json['origamiModel'] as Map<String, dynamic>?;
    
    List<String> parsedUrls = [];
    String? rawImg = json['imageUrl'];
    bool hasCustom = false;
    if (rawImg != null && rawImg.isNotEmpty && rawImg != '[]') {
      if (rawImg.startsWith('[')) {
        try {
          final List<dynamic> decoded = jsonDecode(rawImg);
          parsedUrls = decoded.map((e) => e.toString()).where((u) => u.isNotEmpty && u != '[]').toList();
          if (parsedUrls.isNotEmpty) hasCustom = true;
        } catch (_) {
          parsedUrls = [rawImg];
          hasCustom = true;
        }
      } else {
        parsedUrls = [rawImg];
        hasCustom = true;
      }
    }

    parsedUrls = parsedUrls.toSet().toList();

    if (parsedUrls.isEmpty) {
      if (origami?['imageUrl'] != null && origami!['imageUrl'].toString().isNotEmpty) {
        parsedUrls = [origami['imageUrl'].toString()];
      } else {
        parsedUrls = ['https://images.unsplash.com/photo-1572945281704-75228ae7f13b?auto=format&fit=crop&q=80&w=800'];
      }
    }

    return RecapMemoryItem(
      id: json['id'] ?? 0,
      modelId: json['modelId'] as int?,
      month: monthStr,
      title: origami?['title'] ?? json['title'] ?? 'Tác phẩm',
      subtitle: origami?['difficulty'] != null ? 'Độ khó: ${origami!['difficulty']}' : (json['description'] ?? 'Tác phẩm gấp giấy'),
      imageUrls: parsedUrls,
      likesCount: json['likesCount'] ?? 0,
      heartsCount: json['heartsCount'] ?? 0,
      sadsCount: json['sadsCount'] ?? 0,
      hahasCount: json['hahasCount'] ?? 0,
      isPublic: json['isPublic'] ?? false,
      hasCustomPhoto: hasCustom,
      user: json['user'] as Map<String, dynamic>?,
    );
  }
}

class RecapPage extends StatefulWidget {
  const RecapPage({super.key});

  @override
  State<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends State<RecapPage> with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  int _currentIndex = 0;
  bool _isPlaying = true;
  double _downloadProgress = 0.0;
  bool _isDownloading = false;

  List<RecapMemoryItem> _memories = [];

  @override
  void initState() {
    super.initState();
    _fetchRecapData();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _progressController.addListener(() {
      setState(() {});
    });

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });
  }

  Future<void> _fetchRecapData() async {
    try {
      // Fetch recap for the current user
      final response = await ApiClient().dio.get('/recap/my-recap');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        if (data.isNotEmpty) {
          setState(() {
            _memories = data.map((item) => RecapMemoryItem.fromJson(item)).toList();
          });
          _startPlay();
        }
      }
    } on DioException {
      print("Lỗi tải dữ liệu Recap: \${e.message}");
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  // Lọc chỉ lấy ảnh kỷ niệm, loại bỏ trùng lặp theo mẫu gấp (giữ bản mới nhất)
  List<RecapMemoryItem> get _videoRecapMemories {
    final filtered = _memories
        .where((m) => m.hasCustomPhoto && m.title != "Hành trình sáng tạo")
        .toList();
    
    // Deduplicate: giữ bản ghi mới nhất cho mỗi mẫu gấp (theo title)
    // Vì danh sách đã sắp xếp theo thời gian từ API, bản ghi sau sẽ ghi đè bản cũ
    final Map<String, RecapMemoryItem> uniqueByTitle = {};
    for (final m in filtered) {
      uniqueByTitle[m.title] = m; // bản ghi sau (mới hơn) ghi đè bản cũ
    }
    return uniqueByTitle.values.toList();
  }

  void _startPlay() {
    if (_videoRecapMemories.isEmpty || _videoRecapMemories.length < 2) return;
    _progressController.forward(from: 0.0);
    setState(() {
      _isPlaying = true;
    });
  }

  void _pausePlay() {
    _progressController.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  void _resumePlay() {
    if (_videoRecapMemories.isEmpty || _videoRecapMemories.length < 2) return;
    _progressController.forward();
    setState(() {
      _isPlaying = true;
    });
  }

  void _nextStory() {
    if (_videoRecapMemories.isEmpty || _videoRecapMemories.length < 2) return;
    if (_currentIndex < _videoRecapMemories.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _startPlay();
    } else {
      // Loop back to start
      setState(() {
        _currentIndex = 0;
      });
      _startPlay();
    }
  }

  void _previousStory() {
    if (_videoRecapMemories.isEmpty || _videoRecapMemories.length < 2) return;
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _startPlay();
    } else {
      // Go to last slide
      setState(() {
        _currentIndex = _videoRecapMemories.length - 1;
      });
      _startPlay();
    }
  }

  void _handleTap(TapUpDetails details, double width) {
    final dx = details.localPosition.dx;
    if (dx < width * 0.3) {
      _previousStory();
    } else if (dx > width * 0.7) {
      _nextStory();
    } else {
      // Tap center toggles play/pause
      if (_isPlaying) {
        _pausePlay();
      } else {
        _resumePlay();
      }
    }
  }

  bool _validateRecapAvailable() {
    if (_videoRecapMemories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(child: Text('Bạn chưa có ảnh chụp kỷ niệm nào để tạo hoặc chia sẻ Video Recap!')),
            ],
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return false;
    }
    if (_videoRecapMemories.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(child: Text('Cần ít nhất 2 ảnh chụp kỷ niệm để tạo thành thước phim Video Recap! Hiện bạn chỉ có 1 ảnh.')),
            ],
          ),
          backgroundColor: AppColors.warning,
          duration: Duration(seconds: 3),
        ),
      );
      return false;
    }
    return true;
  }

  // Simulate downloading the recap video
  void _startDownload() {
    if (!_validateRecapAvailable()) return;
    _pausePlay();
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _downloadProgress += 0.05;
        if (_downloadProgress >= 1.0) {
          _downloadProgress = 1.0;
          _isDownloading = false;
          timer.cancel();
          _showDownloadSuccess();
        }
      });
    });
  }

  void _showDownloadSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Đã lưu video recap vào thư viện của bạn!'),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 3),
      ),
    );
    _resumePlay();
  }

  void _shareRecap() {
    if (!_validateRecapAvailable()) return;
    _pausePlay();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Chia sẻ hành trình',
          style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Chia sẻ thước phim nhìn lại 1 năm sáng tạo FoldCraft của bạn lên các mạng xã hội để bạn bè cùng chiêm ngưỡng nhé!',
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resumePlay();
            },
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              navigator.pop();
              try {
                await ApiClient().dio.post('/recap/share');
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Đã chia sẻ thước phim nhìn lại hành trình lên cộng đồng!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Có lỗi xảy ra khi chia sẻ.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
              _resumePlay();
            },
            child: const Text('Chia sẻ ngay', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _memories.isEmpty 
        ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)))
        : SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.primary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'NHÌN LẠI HÀNH TRÌNH',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.5,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 48), // Balancing spacer
                  ],
                ),
              ),

              // Title Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  children: [
                    Text(
                      'Nhìn Lại Hành Trình',
                      style: textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Một năm đầy sáng tạo cùng FoldCraft',
                      style: textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Outfit',
                        color: AppColors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Stories/Slideshow Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: 450,
                      maxHeight: size.height * 0.5,
                    ),
                    child: _videoRecapMemories.isEmpty
                        ? Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(24.0),
                              border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                            ),
                            padding: const EdgeInsets.all(24.0),
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.videocam_off, size: 48, color: AppColors.onSurfaceVariant),
                                  SizedBox(height: 16),
                                  Text(
                                    'Chưa có ảnh chụp kỷ niệm cho Video Recap',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Các mẫu gấp hoàn thành không có ảnh chụp vẫn được lưu trọn vẹn trong lịch sử gấp giấy của bạn.',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 13,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(24.0),
                            child: Stack(
                              children: [
                                // Story Image with Ken Burns zoom scale effect
                                GestureDetector(
                                  onTapUp: (details) => _handleTap(details, size.width),
                                  onLongPress: _pausePlay,
                                  onLongPressEnd: (_) => _resumePlay(),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Transform.scale(
                                        scale: 1.0 + (_progressController.value * 0.12),
                                        child: Image.network(
                                          (() {
                                            final currentStory = _videoRecapMemories[_currentIndex.clamp(0, _videoRecapMemories.length - 1)];
                                            final imgIndex = (_progressController.value * currentStory.imageUrls.length).floor().clamp(0, currentStory.imageUrls.length - 1);
                                            return currentStory.imageUrls[imgIndex];
                                          })(),
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child, progress) {
                                            if (progress == null) return child;
                                            return Container(
                                              color: Colors.black12,
                                              child: const Center(
                                                child: CircularProgressIndicator(
                                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                            );
                                          },
                                        ),
                                      ),
                                      // Gradient shading for readability
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withOpacity(0.4),
                                              Colors.transparent,
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.65),
                                            ],
                                            stops: const [0.0, 0.2, 0.7, 1.0],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Progress Bar Indicators at top
                                Positioned(
                                  top: 16,
                                  left: 12,
                                  right: 12,
                                  child: Row(
                                    children: List.generate(
                                      _videoRecapMemories.length,
                                      (index) => Expanded(
                                        child: Container(
                                          height: 3,
                                          margin: const EdgeInsets.symmetric(horizontal: 2.0),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(10),
                                            color: Colors.white.withOpacity(0.35),
                                          ),
                                          child: LayoutBuilder(
                                            builder: (context, constraints) {
                                              double progressWidth = 0.0;
                                              if (index < _currentIndex) {
                                                progressWidth = constraints.maxWidth;
                                              } else if (index == _currentIndex) {
                                                progressWidth = constraints.maxWidth * _progressController.value;
                                              }
                                              return Align(
                                                alignment: Alignment.centerLeft,
                                                child: Container(
                                                  width: progressWidth,
                                                  height: 3,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(10),
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Center Control Overlay (Play/Pause indicator and month/text)
                                Positioned(
                                  bottom: 24,
                                  left: 20,
                                  right: 20,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Play/Pause Action Button
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          borderRadius: BorderRadius.circular(50),
                                          border: Border.all(color: Colors.white30),
                                        ),
                                        child: IconButton(
                                          iconSize: 32,
                                          icon: Icon(
                                            _isPlaying ? Icons.pause : Icons.play_arrow,
                                            color: Colors.white,
                                          ),
                                          onPressed: () {
                                            if (_isPlaying) {
                                              _pausePlay();
                                            } else {
                                              _resumePlay();
                                            }
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        _videoRecapMemories[_currentIndex.clamp(0, _videoRecapMemories.length - 1)].month,
                                        style: const TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _videoRecapMemories[_currentIndex.clamp(0, _videoRecapMemories.length - 1)].subtitle,
                                        style: const TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 14,
                                          color: Color(0xE6FFFFFF),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Summary Stat Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome, color: AppColors.primary, size: 32),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_memories.length}',
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const Text(
                            'Tác phẩm hoàn thành',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Timeline milestones
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cột mốc đáng nhớ',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      if (_memories.isEmpty)
                        const Text('Chưa có hành trình nào được ghi lại', style: TextStyle(fontFamily: 'Outfit', color: AppColors.onSurfaceVariant))
                      else
                        ...List.generate(_memories.length > 3 ? 3 : _memories.length, (index) {
                          final mem = _memories[index];
                          final isFirst = index == 0;
                          final isLast = index == (_memories.length > 3 ? 2 : _memories.length - 1);
                          final colors = [AppColors.primary, AppColors.secondary, AppColors.warning];
                          final color = colors[index % colors.length];
                          return _buildMilestoneRow(
                            month: mem.month,
                            detail: mem.title,
                            dotColor: color,
                            isFirst: isFirst,
                            isLast: isLast,
                          );
                        }),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryContainer,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.share, color: Colors.white),
                      label: const Text(
                        'Chia sẻ lên Mạng xã hội',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: _isDownloading ? null : _shareRecap,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryContainer, width: 2),
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      icon: _isDownloading
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                value: _downloadProgress,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryContainer),
                              ),
                            )
                          : const Icon(Icons.download, color: AppColors.primaryContainer),
                      label: Text(
                        _isDownloading ? 'Đang tạo video... ${( _downloadProgress * 100).toInt()}%' : 'Lưu Video vào máy',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryContainer,
                        ),
                      ),
                      onPressed: _isDownloading ? null : _startDownload,
                    ),
                  ],
                ),
              ),
      

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
  

  Widget _buildMilestoneRow({
    required String month,
    required String detail,
    required Color dotColor,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: dotColor.withOpacity(0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.outlineVariant.withOpacity(0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    month,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
