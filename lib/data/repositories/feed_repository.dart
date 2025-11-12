import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/data/models/feed_model.dart';
import 'package:task_noviindus/data/models/my_feed_model.dart'; // Updated to use MyFeedResult

class FeedRepository {
  final ApiService apiService;

  FeedRepository(this.apiService);

  /// Fetch all feed data from the home endpoint
  /// Returns a FeedModel object with categorized results
  Future<FeedModel> fetchAllFeed() async {
    try {
      final String path = 'home';
      developer.log('[FeedRepository] Fetching feed from path: $path');

      final response = await apiService.get(path);

      developer.log('[FeedRepository] Raw response: ${response.data}');

      if (response.data is Map<String, dynamic>) {
        final feedModel = FeedModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        developer.log(
          '[FeedRepository] Successfully parsed feed. Found ${feedModel.results.length} results',
        );
        return feedModel;
      } else {
        throw Exception(
          'Unexpected response format: expected Map<String, dynamic>, got ${response.data.runtimeType}',
        );
      }
    } catch (e) {
      developer.log('[FeedRepository] Error fetching feed: $e', error: e);
      rethrow;
    }
  }

  /// Fetch feed results by category ID
  Future<FeedModel> fetchFeedByCategory(String categoryId) async {
    try {
      final String path = 'home?category_id=$categoryId';
      developer.log('[FeedRepository] Fetching feed by category: $categoryId');

      final response = await apiService.get(path);

      if (response.data is Map<String, dynamic>) {
        final feedModel = FeedModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        developer.log(
          '[FeedRepository] Successfully parsed categorized feed. Found ${feedModel.results.length} results',
        );
        return feedModel;
      } else {
        throw Exception(
          'Unexpected response format: expected Map<String, dynamic>, got ${response.data.runtimeType}',
        );
      }
    } catch (e) {
      developer.log(
        '[FeedRepository] Error fetching feed by category: $e',
        error: e,
      );
      rethrow;
    }
  }

  Future<void> submitFeed({
    required String videoPath,
    required String thumbnailPath,
    required String description,
    required List<String> categories,
    String? token, // Optional token
  }) async {
    try {
      final String path = 'my_feed';
      developer.log('[FeedRepository] Submitting feed to path: $path');

      final formData = FormData.fromMap({
        'video': await MultipartFile.fromFile(
          videoPath,
          filename: videoPath.split('/').last,
        ),
        'image': await MultipartFile.fromFile(
          thumbnailPath,
          filename: thumbnailPath.split('/').last,
        ),
        'desc': description,
        'categories': categories,
      });

      final response = await apiService.postFormWithProgress(
        path,
        formData,
        token: token,
        onSendProgress: (sent, total) {
          developer.log('[FeedRepository] Upload progress: $sent/$total');
        },
      );

      developer.log(
        '[FeedRepository] Feed submission response: ${response.data}',
      );
    } catch (e) {
      developer.log('[FeedRepository] Error submitting feed: $e', error: e);
      rethrow;
    }
  }

  Future<List<MyFeedResult>> getMyFeeds(String? token) async {
    try {
      final String path = 'my_feed';
      developer.log('[FeedRepository] Fetching feed from path: $path');
      final response = await apiService.get(path, token: token);
      developer.log('[FeedRepository] Raw response: ${response.data}');
      if (response.data is Map<String, dynamic>) {
        final feedModel = MyFeedModel.fromJson(response.data as Map<String, dynamic>);
        developer.log('[FeedRepository] Successfully parsed feed. Found ${feedModel.results.length} results');
        return List<MyFeedResult>.from(feedModel.results);
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      developer.log('[FeedRepository] Error fetching feed: $e', error: e);
      rethrow;
    }
  }

  // New method for pagination
  Future<List<MyFeedResult>> getMyFeedsFromUrl(String? token, String url) async {
    try {
      developer.log('[FeedRepository] Fetching feed from URL: $url');
      final response = await apiService.get(url, token: token);
      developer.log('[FeedRepository] Raw response: ${response.data}');
      if (response.data is Map<String, dynamic>) {
        final feedModel = MyFeedModel.fromJson(response.data as Map<String, dynamic>);
        developer.log('[FeedRepository] Successfully parsed feed. Found ${feedModel.results.length} results');
        return List<MyFeedResult>.from(feedModel.results);
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      developer.log('[FeedRepository] Error fetching feed from URL: $e', error: e);
      rethrow;
    }
  }

}