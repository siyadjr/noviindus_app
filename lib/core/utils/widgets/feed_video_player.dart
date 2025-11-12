import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:task_noviindus/presentation/home/provider/feed_playing_provider.dart';

class SimpleVideoPlayer extends StatelessWidget {
  final int feedId;
  final String videoUrl;
  final String thumbnailUrl;
  final String token;

  static const String fallbackUrl =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';

  const SimpleVideoPlayer({
    Key? key,
    required this.feedId,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.token,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<FeedVideoProvider>(
      builder: (context, videoProvider, child) {
        final isPlaying = videoProvider.playingFeedId == feedId;
        final controller = videoProvider.getController(feedId);
        final isUsingFallback = videoProvider.isUsingFallback(feedId);
        final isBuffering = videoProvider.isBuffering(feedId);
        final hasError = videoProvider.hasError(feedId);

        // Show thumbnail when not playing
        if (!isPlaying) {
          return _buildThumbnailView(
            context,
            videoProvider,
            hasError,
            isUsingFallback,
            isBuffering,
          );
        }

        // Show video player when playing
        return _buildVideoPlayerView(
          context,
          videoProvider,
          controller,
          isBuffering,
          hasError,
          isUsingFallback,
        );
      },
    );
  }

  Widget _buildThumbnailView(
    BuildContext context,
    FeedVideoProvider videoProvider,
    bool hasError,
    bool isUsingFallback,
    bool isBuffering,
  ) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Thumbnail
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, e, st) => Container(
                  color: Colors.grey,
                  child: const Center(child: Icon(Icons.broken_image)),
                ),
              ),
            ),
          ),

          // Error/fallback indicator
          if (hasError || isUsingFallback)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isUsingFallback ? 'Sample Video' : 'Error',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Show progress indicator instead of play button during buffering or error
          if (isBuffering || hasError)
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            )
          else
            GestureDetector(
              onTap: () => videoProvider.play(
                feedId,
                videoUrl,
                token,
                fallbackUrl: fallbackUrl,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.play_arrow,
                  size: 56,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayerView(
    BuildContext context,
    FeedVideoProvider videoProvider,
    VideoPlayerController? controller,
    bool isBuffering,
    bool hasError,
    bool isUsingFallback,
  ) {
    final aspectRatio = (controller?.value.aspectRatio ?? (16 / 9)).clamp(
      0.1,
      10.0,
    );

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Video player
          if (controller != null && controller.value.isInitialized)
            VideoPlayer(controller),

          // Buffering indicator
          if (isBuffering)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),

          // Error/fallback banner
          if (hasError || isUsingFallback)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isUsingFallback ? Colors.orange : Colors.red,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isUsingFallback ? 'Playing Sample Video' : 'Playback Error',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Play/pause overlay
          _buildPlayPauseOverlay(context, videoProvider, controller),

          // Bottom controls
          _buildBottomControls(context, videoProvider, controller),
        ],
      ),
    );
  }

  Widget _buildPlayPauseOverlay(
    BuildContext context,
    FeedVideoProvider videoProvider,
    VideoPlayerController? controller,
  ) {
    return GestureDetector(
      onTap: () async {
        if (controller == null) return;

        if (controller.value.isPlaying) {
          await videoProvider.pauseVideo(feedId);
        } else {
          await controller.play();
          videoProvider.play(feedId, videoUrl, token, fallbackUrl: fallbackUrl);
        }
      },
      child: Container(
        color: Colors.transparent,
        child: Center(
          child: AnimatedOpacity(
            opacity: (controller?.value.isPlaying ?? false) ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(16),
              child: Icon(
                (controller?.value.isPlaying ?? false)
                    ? Icons.pause
                    : Icons.play_arrow,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(
    BuildContext context,
    FeedVideoProvider videoProvider,
    VideoPlayerController? controller,
  ) {
    return Positioned(
      left: 8,
      right: 8,
      bottom: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar
          if (controller != null && controller.value.isInitialized)
            VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Colors.red,
                bufferedColor: Colors.grey,
                backgroundColor: Colors.white24,
              ),
            ),

          // Control buttons
          Row(
            children: [
              // Play/pause button
              IconButton(
                onPressed: () async {
                  if (controller == null) return;

                  if (controller.value.isPlaying) {
                    await videoProvider.pauseVideo(feedId);
                  } else {
                    await controller.play();
                    videoProvider.play(
                      feedId,
                      videoUrl,
                      token,
                      fallbackUrl: fallbackUrl,
                    );
                  }
                },
                icon: Icon(
                  controller?.value.isPlaying ?? false
                      ? Icons.pause
                      : Icons.play_arrow,
                  color: Colors.white,
                ),
              ),

              // Current time
              Text(
                controller != null
                    ? _formatDuration(controller.value.position)
                    : '00:00',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),

              const Text(' / ', style: TextStyle(color: Colors.white70)),

              // Total duration
              Text(
                controller != null
                    ? _formatDuration(controller.value.duration)
                    : '00:00',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),

              const Spacer(),

              // Volume control
              IconButton(
                onPressed: () => videoProvider.toggleMute(feedId),
                icon: Icon(
                  (controller?.value.volume ?? 1) > 0
                      ? Icons.volume_up
                      : Icons.volume_off,
                  color: Colors.white,
                ),
              ),

              // Fullscreen
              IconButton(
                onPressed: () => _openFullscreen(context, controller),
                icon: const Icon(Icons.fullscreen, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openFullscreen(
    BuildContext context,
    VideoPlayerController? controller,
  ) {
    if (controller == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final mins = twoDigits(d.inMinutes.remainder(60));
    final secs = twoDigits(d.inSeconds.remainder(60));
    final hours = d.inHours;
    if (hours > 0) return '${twoDigits(hours)}:$mins:$secs';
    return '$mins:$secs';
  }
}
