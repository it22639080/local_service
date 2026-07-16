import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';

class SubscriptionPlanCard extends StatelessWidget {
  const SubscriptionPlanCard({
    super.key,
    required this.title,
    required this.benefits,
    required this.price,
    required this.onActivate,
    this.isLoading = false,
  });

  final String title;
  final List<String> benefits;
  final String price;
  final VoidCallback onActivate;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.sm),
          Text(price,
              style: AppTextStyles.h2.copyWith(color: AppColors.primary)),
          const SizedBox(height: AppSizes.md),
          ...benefits.map(
            (benefit) => Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.xs),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                    size: AppSizes.iconSm,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                      child: Text(benefit, style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          CustomButton(
            label: 'Choose plan',
            isLoading: isLoading,
            onPressed: isLoading ? null : onActivate,
          ),
        ],
      ),
    );
  }
}
