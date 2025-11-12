// lib/presentation/add_feed/add_feed_screen.dart
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/presentation/add_feed/provider/add_feed_provider.dart';
import 'package:task_noviindus/presentation/add_feed/widgets/add_feed_category.dart';
import 'package:task_noviindus/presentation/add_feed/widgets/description_section.dart';

class AddFeedScreen extends StatelessWidget {
  const AddFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AddFeedProvider>(
      builder: (context, provider, child) => Scaffold(
        key: provider.navigatorKey,
        backgroundColor: AppColors.primary,

        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _AppBarSection(),
              SizedBox(height: 12),
              _VideoPickerSection(),
              SizedBox(height: 20),
              _ThumbnailPickerSection(),
              SizedBox(height: 24),
              DescriptionSection(),
              SizedBox(height: 24),
              CategorySection(),
              SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

// AppBar Section
class _AppBarSection extends StatelessWidget {
  const _AppBarSection();

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(72),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.white),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      size: 14,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Feeds',
                style: AppTextStyles.title.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const Spacer(),
              Consumer<AddFeedProvider>(
                builder: (context, provider, child) => OutlinedButton(
                  onPressed: () => provider.submitFeed(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    'Share Post',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Video Picker Section
class _VideoPickerSection extends StatelessWidget {
  const _VideoPickerSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<AddFeedProvider>(
      builder: (context, provider, child) => GestureDetector(
        onTap: provider.pickVideo,
        child: _dashedCard(
          height: 190,
          child: provider.selectedVideo == null
              ? _buildEmptyVideoContent()
              : _buildPickedVideoPreview(provider),
        ),
      ),
    );
  }

  Widget _dashedCard({
    required Widget child,
    double radius = 12,
    double height = 160,
  }) {
    return DottedBorder(
      options: RectDottedBorderOptions(
        dashPattern: [12, 8],
        color: AppColors.gray,
      ),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
        child: child,
      ),
    );
  }

  Widget _buildEmptyVideoContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white12,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.play_circle_outline,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Select a video from Gallery',
          style: AppTextStyles.body.copyWith(color: AppColors.gray),
        ),
        const SizedBox(height: 8),
        Text(
          'MP4, up to 5 minutes',
          style: AppTextStyles.body.copyWith(
            color: AppColors.gray,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPickedVideoPreview(AddFeedProvider provider) {
    final fileName = provider.selectedVideo?.name ?? 'selected_video.mp4';
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          width: double.infinity,
          height: double.infinity,
          child: Row(
            children: [
              Container(
                width: 120,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.videocam,
                  size: 44,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 14,
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      provider.selectedVideo!.path,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        color: AppColors.gray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit, color: AppColors.white, size: 16),
          ),
        ),
      ],
    );
  }
}

// Thumbnail Picker Section
class _ThumbnailPickerSection extends StatelessWidget {
  const _ThumbnailPickerSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<AddFeedProvider>(
      builder: (context, provider, child) => GestureDetector(
        onTap: provider.pickThumbnail,
        child: DottedBorder(
          options: RectDottedBorderOptions(
            dashPattern: [12, 8],
            color: AppColors.gray,
          ),
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: provider.selectedThumbnail == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        color: AppColors.gray,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add a Thumbnail',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(provider.selectedThumbnail!.path),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const SizedBox(),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
