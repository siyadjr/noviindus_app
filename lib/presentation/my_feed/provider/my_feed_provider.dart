// lib/presentation/my_feed/provider/my_feed_provider.dart

import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/data/models/my_feed_model.dart';
import 'package:task_noviindus/data/repositories/feed_repository.dart';
import 'package:task_noviindus/data/repositories/local_storage_repository.dart';

class MyFeedProvider extends ChangeNotifier {
  MyFeedProvider() {
    // don't auto-fetch in constructor if you prefer manual control;
    // keeping it for parity with your existing behavior.
    fetchMyFeeds();
  }

  bool isLoading = false;
  String? authToken;

  // sensible default item so UI has something while loading
  List<MyFeedResult> allFeeds = [
    MyFeedResult(
      id: 2,
      description: 'description',
      image: '',
      video: '',
      likes: [],
      dislikes: [],
      bookmarks: [],
      hide: [],
      createdAt: DateTime.now(),
      follow: false,
      user: FeedUser(id: 1, name: 'name'),
    ),
  ];

  /// Fetches feeds. FeedRepository.getMyFeeds should ideally return MyFeedModel
  /// but we defensively handle multiple response shapes.
  Future<void> fetchMyFeeds() async {
    isLoading = true;
    notifyListeners();

    try {
      authToken = await LocalStorageRepository().getToken();

      final repo = FeedRepository(ApiService());
      final dynamic response = await repo.getMyFeeds(authToken);

      if (response is MyFeedModel) {
        allFeeds = response.results;
      } else if (response is List<MyFeedResult>) {
        allFeeds = response;
      } else if (response is Map<String, dynamic>) {
        final model = MyFeedModel.fromJson(response);
        allFeeds = model.results;
      } else {
        developer.log(
          'Unexpected feeds response type: ${response.runtimeType}',
          name: 'MyFeedProvider',
        );
        allFeeds = [];
      }
    } catch (e, st) {
      developer.log('fetchMyFeeds error: $e\n$st', name: 'MyFeedProvider');
      // keep previous items or clear
      // allFeeds = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
