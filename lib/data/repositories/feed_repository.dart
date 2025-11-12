import 'dart:developer' as developer;
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/data/models/feed_model.dart';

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

      // Extract response data and deserialize into FeedModel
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
}
