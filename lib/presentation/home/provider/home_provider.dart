import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:task_noviindus/data/models/category_model.dart';
import 'package:task_noviindus/data/models/feed_model.dart';
import 'package:task_noviindus/data/repositories/categories_repository.dart';
import 'package:task_noviindus/data/repositories/feed_repository.dart';
import 'package:task_noviindus/data/repositories/local_storage_repository.dart';

class HomeProvider extends ChangeNotifier {
  int? playingFeedIndex;
 
  void setPlayingFeedIndex(int? index) {
    playingFeedIndex = index;
    notifyListeners();
  }

  final FeedRepository feedRepository;

  int selectedIndex = 0;
  bool isLoading = true;
  FeedModel? feedModel;
  String? errorMessage;
  String? authToken;
  HomeProvider(this.feedRepository) {
    initialize();
  }



  /// Category items for chip bar
  List<CategoryModel>  items =[];

  /// All feed results
  List<FeedResult> get allFeeds {
    return feedModel?.results ?? [];
  }

  /// Initialize and fetch all feeds
  void initialize() async {
    try {
      isLoading = true;
      notifyListeners();
  authToken = await getToken();
      developer.log('[HomeProvider] Initializing and fetching feeds...');
      final categories=await CategoriesRepository().fetchAllCategories();
      items = categories;

      feedModel = await feedRepository.fetchAllFeed();

      developer.log(
        '[HomeProvider] Feeds initialized. Total results: ${feedModel?.results.length}',
      );
      isLoading = false;
    } catch (e) {
      errorMessage = e.toString();
      developer.log('[HomeProvider] Error initializing feeds: $e', error: e);
      isLoading = false;
    }
    notifyListeners();
  }

  /// Update selected category index
  void updateIndex(int index) {
    selectedIndex = index;
    developer.log('[HomeProvider] Category index updated to: $index');

    notifyListeners();
  }

  /// Refresh feeds
  void refreshFeeds() async {
    initialize();
  }

  Future<String?> getToken() async {
    return await LocalStorageRepository().getToken();
  }
}
