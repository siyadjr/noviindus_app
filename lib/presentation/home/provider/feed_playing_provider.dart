import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class FeedVideoProvider extends ChangeNotifier {
  int? _playingFeedId;
  final Map<int, VideoPlayerController> _controllers = {};
  final Map<int, bool> _usingFallback = {};
  final Map<int, bool> _isBuffering = {};
  final Map<int, bool> _hasError = {};

  // keep per-feed listener so we can cleanly remove it later
  final Map<int, VoidCallback> _controllerListeners = {};

  int? get playingFeedId => _playingFeedId;

  bool isUsingFallback(int feedId) => _usingFallback[feedId] ?? false;
  bool isBuffering(int feedId) => _isBuffering[feedId] ?? false;
  bool hasError(int feedId) => _hasError[feedId] ?? false;
  VideoPlayerController? getController(int feedId) => _controllers[feedId];

  /// Start playing a feed (pauses others)
  Future<void> play(int feedId, String videoUrl, String token, {String? fallbackUrl}) async {
    if (_playingFeedId == feedId) return;

    // Pause currently playing video (but don't dispose it yet)
    if (_playingFeedId != null) {
      await _pauseVideo(_playingFeedId!);
    }

    _playingFeedId = feedId;
    notifyListeners();

    // Initialize and play the new video (this sets buffering flags)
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
    if (_playingFeedId == feedId) _playingFeedId = null;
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

  /// Initialize and play video with robust buffering handling
  Future<void> _initializeAndPlay(int feedId, String videoUrl, String token, {String? fallbackUrl}) async {
    try {
      // Dispose any previous controller for this feed
      await _disposeController(feedId);

      // mark as buffering before we start initialization so UI can show loader
      _isBuffering[feedId] = true;
      _hasError[feedId] = false;
      _usingFallback[feedId] = false;
      notifyListeners();

      // Build a URL with token if needed (you already had this method)
      final authenticatedUrl = _addTokenToUrl(videoUrl, token);

      final controller = VideoPlayerController.network(authenticatedUrl);

      // store controller and set up listener
      _controllers[feedId] = controller;

      // listener updates buffering/error flags from controller.value
      void listener() {
        final c = _controllers[feedId];
        if (c == null) return;
        _isBuffering[feedId] = c.value.isBuffering;
        _hasError[feedId] = c.value.hasError;
        // if an error happened and we have fallback and not already using it -> switch
        if (c.value.hasError && !( _usingFallback[feedId] ?? false ) && fallbackUrl != null) {
          // switch in next microtask to avoid reentrancy inside listener
          Future.microtask(() => _switchToFallback(feedId, fallbackUrl));
        }
        notifyListeners();
      }

      _controllerListeners[feedId] = listener;
      controller.addListener(listener);

      // initialize then try to play
      await controller.initialize();

      // After initialize, if controller isn't buffering and we're still the playing feed -> play
      if (_playingFeedId == feedId) {
        // play returns Future but may not complete until playback actually starts
        await controller.play();
      }

      // once we've attempted to play, update buffering based on actual controller state
      _isBuffering[feedId] = controller.value.isBuffering || !(controller.value.isInitialized);
      _hasError[feedId] = controller.value.hasError;

      // If initialization succeeded and no error, ensure usingFallback false
      if (!controller.value.hasError) {
        _usingFallback[feedId] = false;
      }

      notifyListeners();
    } catch (e, st) {
      debugPrint('Error initializing video $feedId: $e\n$st');
      _hasError[feedId] = true;
      _isBuffering[feedId] = false;

      // Try fallback if available
      if (fallbackUrl != null && !(_usingFallback[feedId] ?? false)) {
        await _switchToFallback(feedId, fallbackUrl);
      } else {
        notifyListeners();
      }
    }
  }

  /// Switch to fallback video. This sets buffering = true until fallback is ready.
  Future<void> _switchToFallback(int feedId, String fallbackUrl) async {
    debugPrint('Switching to fallback for video $feedId');

    // mark that we're switching
    _usingFallback[feedId] = true;
    _hasError[feedId] = false;
    _isBuffering[feedId] = true;
    notifyListeners();

    // Dispose old controller properly
    await _disposeController(feedId);

    final fallbackController = VideoPlayerController.network(fallbackUrl);
    _controllers[feedId] = fallbackController;

    // create listener for fallback controller
    void fallbackListener() {
      final c = _controllers[feedId];
      if (c == null) return;
      _isBuffering[feedId] = c.value.isBuffering;
      _hasError[feedId] = c.value.hasError;
      notifyListeners();
    }

    _controllerListeners[feedId] = fallbackListener;
    fallbackController.addListener(fallbackListener);

    try {
      await fallbackController.initialize();
      if (_playingFeedId == feedId) {
        await fallbackController.play();
      }
      // once playing, clear buffering if not buffering
      _isBuffering[feedId] = fallbackController.value.isBuffering;
      _hasError[feedId] = fallbackController.value.hasError;
    } catch (e, st) {
      debugPrint('Fallback init error for $feedId: $e\n$st');
      _hasError[feedId] = true;
      _isBuffering[feedId] = false;
    }

    notifyListeners();
  }

  /// Add token to URL (same logic you had)
  String _addTokenToUrl(String url, String token) {
    if (token.isEmpty) return url;
    try {
      final uri = Uri.parse(url);
      final params = Map<String, String>.from(uri.queryParameters);
      params['token'] = token;
      return uri.replace(queryParameters: params).toString();
    } catch (_) {
      // if url parse fails, append token naive way
      return url.contains('?') ? '$url&token=$token' : '$url?token=$token';
    }
  }

  /// Pause video (internal)
  Future<void> _pauseVideo(int feedId) async {
    final controller = _controllers[feedId];
    if (controller != null && controller.value.isPlaying) {
      await controller.pause();
    }
  }

  /// Dispose controller for specific feed and remove its listener
  Future<void> _disposeController(int feedId) async {
    final controller = _controllers[feedId];
    if (controller != null) {
      final listener = _controllerListeners.remove(feedId);
      if (listener != null) controller.removeListener(listener);
      try {
        if (controller.value.isPlaying) await controller.pause();
      } catch (_) {}
      try {
        await controller.dispose();
      } catch (_) {}
      _controllers.remove(feedId);
    }
    // clear state flags for this feed (optional: keep them)
    _isBuffering.remove(feedId);
    _hasError.remove(feedId);
    _usingFallback.remove(feedId);
    notifyListeners();
  }

  /// Dispose all controllers
  @override
  void dispose() {
    for (final entry in Map<int, VideoPlayerController>.from(_controllers).entries) {
      final controller = entry.value;
      final id = entry.key;
      final listener = _controllerListeners.remove(id);
      if (listener != null) controller.removeListener(listener);
      try {
        if (controller.value.isPlaying) controller.pause();
      } catch (_) {}
      try {
        controller.dispose();
      } catch (_) {}
    }
    _controllers.clear();
    _controllerListeners.clear();
    _isBuffering.clear();
    _hasError.clear();
    _usingFallback.clear();
    super.dispose();
  }
}
