import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/presentation/add_feed/provider/add_feed_provider.dart';

class CategorySection extends StatelessWidget {
  const CategorySection();

  @override
  Widget build(BuildContext context) {
    return Consumer<AddFeedProvider>(
      builder: (context, provider, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Categories This Project',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.categories.map((category) {
              final isSelected = provider.selectedCategories.contains(category);
              return GestureDetector(
                onTap: () => provider.toggleCategory(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.red : AppColors.gray,
                    ),
                  ),
                  child: Text(
                    category,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
