import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class FeedVideoProvider extends ChangeNotifier {
  int? _playingFeedId;
  Map<int, VideoPlayerController> _controllers = {};
  Map<int, bool> _usingFallback = {};
  Map<int, bool> _isBuffering = {};
  Map<int, bool> _hasError = {};

  int? get playingFeedId => _playingFeedId;
  
  bool isUsingFallback(int feedId) => _usingFallback[feedId] ?? false;
  bool isBuffering(int feedId) => _isBuffering[feedId] ?? false;
  bool hasError(int feedId) => _hasError[feedId] ?? false;
  VideoPlayerController? getController(int feedId) => _controllers[feedId];

  /// Start playing a feed (pauses others)
  Future<void> play(int feedId, String videoUrl, String token, {String? fallbackUrl}) async {
    if (_playingFeedId == feedId) return;
    
    // Pause currently playing video
    if (_playingFeedId != null) {
      await _pauseVideo(_playingFeedId!);
    }
    
    _playingFeedId = feedId;
    
    // Initialize and play the new video
    await _initializeAndPlay(feedId, videoUrl, token, fallbackUrl: fallbackUrl);
    
    notifyListeners();
  }

  /// Stop playback
  Future<void> stop() async {
    if (_playingFeedId == null) return;
    
    await _pauseVideo(_playingFeedId!);
    _playingFeedId = null;
    notifyListeners();
  }

  /// Pause specific video
  Future<void> pauseVideo(int feedId) async {
    await _pauseVideo(feedId);
    if (_playingFeedId == feedId) {
      _playingFeedId = null;
    }
    notifyListeners();
  }

  /// Toggle mute for specific video
  Future<void> toggleMute(int feedId) async {
    final controller = _controllers[feedId];
    if (controller != null) {
      final newVolume = controller.value.volume > 0 ? 0.0 : 1.0;
      await controller.setVolume(newVolume);
      notifyListeners();
    }
  }

  /// Seek to position
  Future<void> seekTo(int feedId, Duration position) async {
    final controller = _controllers[feedId];
    if (controller != null) {
      await controller.seekTo(position);
    }
  }

  /// Initialize and play video
  Future<void> _initializeAndPlay(int feedId, String videoUrl, String token, {String? fallbackUrl}) async {
    try {
      // Dispose existing controller
      await _disposeController(feedId);
      
      // Add authorization header to video URL
      final authenticatedUrl = _addTokenToUrl(videoUrl, token);
      
      final controller = VideoPlayerController.network(authenticatedUrl);
      
      _controllers[feedId] = controller;
      _usingFallback[feedId] = false;
      _hasError[feedId] = false;
      
      // Add listener for state changes
      controller.addListener(() {
        _isBuffering[feedId] = controller.value.isBuffering;
        _hasError[feedId] = controller.value.hasError;
        
        // If error occurs and we're not using fallback, switch to fallback
        if (controller.value.hasError && 
            !(_usingFallback[feedId] ?? false) && 
            fallbackUrl != null) {
          _switchToFallback(feedId, fallbackUrl);
        }
        
        notifyListeners();
      });
      
      await controller.initialize();
      await controller.play();
      
    } catch (e) {
      debugPrint('Error initializing video $feedId: $e');
      _hasError[feedId] = true;
      
      // Try fallback if available
      if (fallbackUrl != null && !(_usingFallback[feedId] ?? false)) {
        await _switchToFallback(feedId, fallbackUrl);
      }
      notifyListeners();
    }
  }

  /// Switch to fallback video
  Future<void> _switchToFallback(int feedId, String fallbackUrl) async {
    debugPrint('Switching to fallback for video $feedId');
    
    _usingFallback[feedId] = true;
    _hasError[feedId] = false;
    
    await _disposeController(feedId);
    
    final fallbackController = VideoPlayerController.network(fallbackUrl);
    _controllers[feedId] = fallbackController;
    
    fallbackController.addListener(() {
      _isBuffering[feedId] = fallbackController.value.isBuffering;
      _hasError[feedId] = fallbackController.value.hasError;
      notifyListeners();
    });
    
    await fallbackController.initialize();
    
    // Only play if this is still the currently playing video
    if (_playingFeedId == feedId) {
      await fallbackController.play();
    }
    
    notifyListeners();
  }

  /// Add token to URL
  String _addTokenToUrl(String url, String token) {
    final uri = Uri.parse(url);
    final params = Map<String, String>.from(uri.queryParameters);
    params['token'] = token;
    
    return uri.replace(queryParameters: params).toString();
  }

  /// Pause video
  Future<void> _pauseVideo(int feedId) async {
    final controller = _controllers[feedId];
    if (controller != null && controller.value.isPlaying) {
      await controller.pause();
    }
  }

  /// Dispose controller for specific feed
  Future<void> _disposeController(int feedId) async {
    final controller = _controllers[feedId];
    if (controller != null) {
      controller.removeListener(() {});
      await controller.pause();
      await controller.dispose();
      _controllers.remove(feedId);
    }
  }

  /// Dispose all controllers
  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.removeListener(() {});
      controller.pause();
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }
}