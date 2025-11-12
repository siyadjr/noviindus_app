// lib/presentation/my_feed/screen/my_feed_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/services/date_format_service.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/core/utils/widgets/feed_video_player.dart';
import 'package:task_noviindus/presentation/my_feed/provider/my_feed_provider.dart';
import 'package:task_noviindus/data/models/my_feed_model.dart';

class MyFeedScreen extends StatelessWidget {
  const MyFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myFeedProvider = Provider.of<MyFeedProvider>(context, listen: false);

    // fetch once after frame if necessary
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!myFeedProvider.isLoading && (myFeedProvider.allFeeds.isEmpty)) {
        myFeedProvider.fetchMyFeeds();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Consumer<MyFeedProvider>(
        builder: (context, myFeedProvider, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 25),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 8.0,
                  ),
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
                        'My Feeds',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),

                // List only when loaded and not empty
                if (!myFeedProvider.isLoading &&
                    myFeedProvider.allFeeds.isNotEmpty)
                  ListView.separated(
                    separatorBuilder: (context, index) {
                      return const Divider(height: 30, color: AppColors.gray);
                    },
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myFeedProvider.allFeeds.length,
                    itemBuilder: (context, index) {
                      final MyFeedResult feed = myFeedProvider.allFeeds[index];

                      // runtime-safety guard for createdAt in case of unexpected type
                      final dynamic createdAtRaw = feed.createdAt;
                      final DateTime? createdAt = createdAtRaw is String
                          ? DateTime.tryParse(createdAtRaw)
                          : (createdAtRaw is DateTime ? createdAtRaw : null);

                      final String description = feed.description;
                      final String imageUrl = feed.image;
                      final String videoUrl = feed.video;
                      final FeedUser? user = feed.user;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppColors.secondary,
                                    backgroundImage:
                                        (user?.image != null &&
                                            user!.image!.isNotEmpty)
                                        ? NetworkImage(user.image!)
                                        : null,
                                    child:
                                        (user?.image == null ||
                                            user!.image!.isEmpty)
                                        ? Text(
                                            (user?.name != null &&
                                                    user!.name!.isNotEmpty)
                                                ? user.name![0].toUpperCase()
                                                : 'U',
                                            style: const TextStyle(
                                              color: AppColors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user?.name ?? 'Unknown',
                                          style: AppTextStyles.title.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          DateFormatService.formatRelativeDate(
                                            createdAt,
                                          ),
                                          style: AppTextStyles.body.copyWith(
                                            fontSize: 11,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Video or Image
                            if (videoUrl.isNotEmpty)
                              SimpleVideoPlayer(
                                feedId: feed.id,
                                videoUrl: videoUrl,
                                thumbnailUrl: imageUrl,
                                token: myFeedProvider.authToken ?? '',
                              )
                            else if (imageUrl.isNotEmpty)
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                child: Image.network(
                                  imageUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 150,
                                      width: double.infinity,
                                      color: AppColors.gray,
                                      child: const Center(
                                        child: Text(
                                          'Image not available',
                                          style: TextStyle(
                                            color: Color(0xFF9A9A9A),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                            // Description with padding
                            if (description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  12,
                                  16,
                                ),
                                child: Text(
                                  description,
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),

                // Loading indicator
                if (myFeedProvider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.white),
                    ),
                  ),

                // Empty state
                if (!myFeedProvider.isLoading &&
                    myFeedProvider.allFeeds.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'No feeds available',
                        style: TextStyle(color: AppColors.white),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
