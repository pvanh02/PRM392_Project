import 'package:flutter/material.dart';

class OrigamiModel {
  final String id;
  final String title;
  final String difficulty; // 'Dễ' | 'Trung bình' | 'Khó'
  final String duration;
  final int steps;
  final String imageUrl;
  final double rating;

  OrigamiModel({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.duration,
    required this.steps,
    required this.imageUrl,
    required this.rating,
  });
}

class BookmarkProvider extends ChangeNotifier {
  final List<OrigamiModel> _allModels = [
    OrigamiModel(
      id: '1',
      title: 'Chim hạc truyền thống',
      difficulty: 'Dễ',
      duration: '10 phút',
      steps: 12,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAQXIXX6hTmbl2cHrKx513Kk8tCOzHpZNUjLqiypR9iPz35pulxHBJwznmDjD66wAmP_y1AN1EC-5P2-eJy-C9jJqvZ7Dd_VoIxSbnuSK2hNeBud8_bVuf71gUBwT4N_eAdW2S8odkyp7BUSysTh8g-V3boW0gFopXeJOnjdO6mpdsWKvJTU63O1vcaExfpNfAVt_FAYbVsKRQIGoLiiMwnXNyV2EL7lg7aPzhnxkxLicdehyEgpHMRPOOAF7AYjf7Taqcw8shVUA0',
      rating: 4.8,
    ),
    OrigamiModel(
      id: '2',
      title: 'Rồng thần thoại',
      difficulty: 'Khó',
      duration: '45 phút',
      steps: 42,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuD5YqEP7TZTl-GPRZZxUxx0sCl3v6GPy9OWqpbbFAQbePxZPPGD0vZ9aPUWarVxOQR6AXZZPLHQ3bkKmZ56A8gaIGSkACUiDCcTKB42caLcckZkyWFTma_UqmXJ2MIEbzYnvPgRwFnn6MQ528zNnPZjh9JPH4d4Esy4u8daE9CT96n7tNYddE0CRkfrv-ZW1T-MDJ61EdSDyR-bNFwF591q9HwrXxLgnuoZ-yd7GNWbxbB-1fhpKnYn7Y892ygrS5DuFfTwEHHuRug',
      rating: 4.9,
    ),
    OrigamiModel(
      id: '3',
      title: 'Bướm xuân tinh tế',
      difficulty: 'Trung bình',
      duration: '18 phút',
      steps: 20,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuB_XMhIECSlN3R72S5gY0GbWZcNOWNqklAm3bVqxQs8v4FNh2WhN7EgxSZUs4V9WvGS2Af5aS7gw29cZxkc2nwGa9hCvnJ470drYF78z_VizyVSEZtpVyoBOZ8tTqtCtWs-BQ3h5J0eck2DJ9loTk8W02IZCNb7AuLqgmC-hJxWv2MWgCxUgcxW5yevgJ45A5P0LZqv3tnWqF4iEtBUCSFvRr6Y1QNzMQwn2vLMhgxBe_98BCBLcvaL7KWPs-dheJjHObtT9mkexHQ',
      rating: 4.6,
    ),
    OrigamiModel(
      id: '4',
      title: 'Ếch xanh nhảy xa',
      difficulty: 'Dễ',
      duration: '8 phút',
      steps: 9,
      imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCfolBknvqxb-BXQr_9ap_nFTp6Q-c7yDaZfwAzneED2-yxFnegbk36FcjbT5N43MEr5pzKuJtB6zpIxl2GjLlPcYqB1Pj6oQMuEdHGzEYDwhrTzPKNAStrGpX7mTFJao6xzLZj3BD7POjN2lKW_ho4-S3DCZP94pvXY10d3KiNaBr7ZOAybtAtelKQViCFgJ8_9knylUslQfulnC9YHCXIzdg9it0ga0BqhHdcL-1MKmcI3vOTKBqu7jeckc-0xFEeqltPxXjrAtw',
      rating: 4.5,
    ),
  ];

  final Set<String> _bookmarkedIds = {};

  List<OrigamiModel> get allModels => _allModels;
  List<OrigamiModel> get bookmarkedModels => 
      _allModels.where((model) => _bookmarkedIds.contains(model.id)).toList();

  bool isBookmarked(String id) => _bookmarkedIds.contains(id);

  void toggleBookmark(String id) {
    if (_bookmarkedIds.contains(id)) {
      _bookmarkedIds.remove(id);
    } else {
      _bookmarkedIds.add(id);
    }
    notifyListeners();
  }
}
