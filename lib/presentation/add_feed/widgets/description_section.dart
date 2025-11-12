import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/presentation/add_feed/provider/add_feed_provider.dart';

class DescriptionSection extends StatelessWidget {
  const DescriptionSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<AddFeedProvider>(
      builder: (context, provider, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Description',
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: TextField(
              controller: TextEditingController(text: provider.description),
              onChanged: (value) => provider.updateDescription(value),
              maxLines: 6,
              style: AppTextStyles.body.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Enter your description here...',
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.gray,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
