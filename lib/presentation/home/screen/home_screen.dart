import 'package:flutter/material.dart';
import 'package:flutter_animator/flutter_animator.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/services/date_format_service.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/presentation/home/provider/home_provider.dart';
import 'package:task_noviindus/presentation/home/widgets/chip_tap_bar.dart';
import 'package:task_noviindus/core/utils/widgets/feed_video_player.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Consumer<HomeProvider>(
        builder: (context, homeProvider, child) => SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.03),
              Padding(
                padding: const EdgeInsets.all(25.0),
                child: FadeInDown(
                  preferences: AnimationPreferences(
                    duration: Duration(milliseconds: 1200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Hello Maria',
                            style: AppTextStyles.title.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Welcome back to section',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                        child: CircleAvatar(
                          radius: 25,
                          backgroundImage: AssetImage(
                            'assets/images/pngs/image.png',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              FadeInRight(
                preferences: AnimationPreferences(
                  duration: Duration(milliseconds: 1200),
                ),
                child: ChipTabBar(
                  items: homeProvider.items.map((e) => e.title).toList(),
                  selectedIndex: homeProvider.selectedIndex,
                  onTap: (index) {
                    homeProvider.updateIndex(index);
                  },
                ),
              ),
              SizedBox(height: 10),
              homeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : homeProvider.allFeeds.isEmpty
                  ? Center(
                      child: Text(
                        'No feeds available',
                        style: AppTextStyles.body,
                      ),
                    )
                  : FadeInUp(
                      preferences: AnimationPreferences(
                        duration: Duration(milliseconds: 1300),
                      ),
                      child: ListView.separated(
                        separatorBuilder: (context, index) {
                          return const Divider(
                            height: 30,
                            color: AppColors.gray,
                          );
                        },
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: homeProvider.allFeeds.length,
                        itemBuilder: (context, index) {
                          final feed = homeProvider.allFeeds[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // User info with padding
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: AppColors.secondary,
                                        backgroundImage: (feed.image.isNotEmpty)
                                            ? NetworkImage(feed.image)
                                            : null,
                                        child: feed.user.image == null
                                            ? Text(
                                                feed.user.name[0].toUpperCase(),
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
                                              feed.user.name,
                                              style: AppTextStyles.title
                                                  .copyWith(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            Text(
                                              DateFormatService.formatRelativeDate(
                                                feed.createdAt,
                                              ),
                                              style: AppTextStyles.body
                                                  .copyWith(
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

                                // Description with padding
                                const SizedBox(height: 12),
                                // Feed video or image (with thumbnail logic)
                                if (feed.video.isNotEmpty)
                                  SimpleVideoPlayer(
                                    feedId: feed.id,
                                    videoUrl: feed.video,
                                    thumbnailUrl: feed.image,
                                    token:
                                        homeProvider.authToken ??
                                        '', // Get this from your LocalStorageRepository
                                  )
                                else if (feed.image.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                    child: Image.network(
                                      feed.image,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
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
                                Text(
                                  'Lorem ipsum dolor sit amet consectetur. Porta at id hac vitae. Et tortor at vehicula euismod mi viverra.',
                                  style: AppTextStyles.body,
                                ),
                                // Likes count with padding
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        backgroundColor: AppColors.defaultRed,
        child: Icon(Icons.add, color: AppColors.white),
        onPressed: () {
          // Navigate to Add Feed Screen
          Navigator.pushNamed(context, '/addFeed');
        },
      ),
    );
  }
}
