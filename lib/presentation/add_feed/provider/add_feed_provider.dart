// lib/presentation/add_feed/provider/add_feed_provider.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/data/repositories/feed_repository.dart';
import 'package:task_noviindus/data/repositories/local_storage_repository.dart';
import 'package:video_player/video_player.dart';

class AddFeedProvider extends ChangeNotifier {
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedVideo;
  XFile? _selectedThumbnail;
  TextEditingController descriptionController=TextEditingController();
  final List<String> _categories = [
    'Physics',
    'Artificial Intelligence',
    'Mathematics',
    'Chemistry',
    'Micro Biology',
    'Lorem ipsum dolor sit gre',
  ];
  final List<String> _selectedCategories = [];
  bool isLoading = false;
  XFile? get selectedVideo => _selectedVideo;
  XFile? get selectedThumbnail => _selectedThumbnail;
  TextEditingController get _descriptionController => descriptionController;
  List<String> get categories => _categories;
  List<String> get selectedCategories => _selectedCategories;

  Future<void> pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );
      if (video != null) {
        // Initialize VideoPlayerController to check duration
        final controller = VideoPlayerController.file(File(video.path));
        await controller.initialize();
        final duration = controller.value.duration;

        if (duration > const Duration(minutes: 5)) {
          await controller.dispose();
          _showErrorSnackBar('Please select a video shorter than 5 minutes');
          return;
        }
        _selectedVideo = video;
        notifyListeners();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick video: $e');
    }
  }

  Future<void> pickThumbnail() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        _selectedThumbnail = image;
        notifyListeners();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  void updateDescription(String value) {
      descriptionController.text = value;
    notifyListeners();
  }

  void toggleCategory(String category) {
    if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    notifyListeners();
  }

  void _showErrorSnackBar(String message) {
    if (navigatorKey.currentContext != null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void submitFeed(BuildContext context) async {
    if (_selectedVideo == null) {
      _showErrorSnackBar('Please select a video');
      return;
    }
    if (_selectedThumbnail == null) {
      _showErrorSnackBar('Please select a thumbnail');
      return;
    }
    if (_selectedCategories.isEmpty) {
      _showErrorSnackBar('Please select at least one category');
      return;
    }
    if(descriptionController.text.isEmpty){
      _showErrorSnackBar('Please provide Descrption');
      return;
    }

    isLoading = true;
    notifyListeners();
    final token = await LocalStorageRepository().getToken();
    try {
      await FeedRepository(ApiService()).submitFeed(
        videoPath: _selectedVideo!.path,
        thumbnailPath: _selectedThumbnail!.path,
        description: descriptionController.text,
        categories: _selectedCategories,
        token: token,
      );
      // Clear the state after successful submission
      _selectedVideo = null;
      _selectedThumbnail = null;
      descriptionController.clear(); // Or '' for empty
      _selectedCategories.clear();
      notifyListeners();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feed submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.of(context).pop();
      });
    } catch (e) {
      _showErrorSnackBar('Failed to submit feed: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Global key for ScaffoldMessenger access
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
