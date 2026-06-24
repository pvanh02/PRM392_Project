import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import 'package:dio/dio.dart';

class FoldingStep {
  final int id;
  final int stepNumber;
  final String description;
  final String? imageUrl;
  final String? videoUrl;

  FoldingStep({
    required this.id,
    required this.stepNumber,
    required this.description,
    this.imageUrl,
    this.videoUrl,
  });

  factory FoldingStep.fromJson(Map<String, dynamic> json) {
    return FoldingStep(
      id: json['id'] ?? 0,
      stepNumber: json['stepNumber'] ?? 0,
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'],
      videoUrl: json['videoUrl'],
    );
  }
}

class OrigamiModel {
  final String id;
  final String title;
  final String difficulty;
  final String duration;
  final int steps;
  final String imageUrl;
  final double rating;
  final List<FoldingStep>? foldingSteps;

  OrigamiModel({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.duration,
    required this.steps,
    required this.imageUrl,
    required this.rating,
    this.foldingSteps,
  });

  factory OrigamiModel.fromJson(Map<String, dynamic> json) {
    var list = json['steps'] as List?;
    List<FoldingStep>? parsedSteps;
    if (list != null) {
      parsedSteps = list.map((i) => FoldingStep.fromJson(i)).toList();
    }

    return OrigamiModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      difficulty: json['difficulty'] ?? '',
      duration: json['duration'] ?? '',
      steps: json['stepsCount'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      foldingSteps: parsedSteps,
    );
  }
}

class BookmarkProvider extends ChangeNotifier {
  List<OrigamiModel> _allModels = [];
  final Set<String> _bookmarkedIds = {};
  bool _isLoading = false;

  List<OrigamiModel> get allModels => _allModels;
  List<OrigamiModel> get bookmarkedModels => 
      _allModels.where((model) => _bookmarkedIds.contains(model.id)).toList();
  bool get isLoading => _isLoading;

  bool isBookmarked(String id) => _bookmarkedIds.contains(id);

  Future<void> fetchModels() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiClient().dio.get('/origami');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _allModels = data.map((item) => OrigamiModel.fromJson(item)).toList();
      }

      // Lấy danh sách Bookmark
      final bookmarkRes = await ApiClient().dio.get('/bookmark');
      if (bookmarkRes.statusCode == 200) {
        final List<dynamic> bIds = bookmarkRes.data;
        _bookmarkedIds.clear();
        _bookmarkedIds.addAll(bIds.map((e) => e.toString()));
      }
    } on DioException catch (e) {
      print("Error fetching models/bookmarks: ${e.message}");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleBookmark(String id) async {
    final bool isAdding = !_bookmarkedIds.contains(id);

    // Optimistic UI Update
    if (isAdding) {
      _bookmarkedIds.add(id);
    } else {
      _bookmarkedIds.remove(id);
    }
    notifyListeners();

    try {
      if (isAdding) {
        await ApiClient().dio.post('/bookmark/$id');
      } else {
        await ApiClient().dio.delete('/bookmark/$id');
      }
    } catch (e) {
      // Revert if API fails
      if (isAdding) {
        _bookmarkedIds.remove(id);
      } else {
        _bookmarkedIds.add(id);
      }
      notifyListeners();
      print("Bookmark Error: $e");
    }
  }
}
