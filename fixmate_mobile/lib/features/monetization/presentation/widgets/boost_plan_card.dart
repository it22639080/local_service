import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';

class BoostPlanCard extends StatelessWidget {
  const BoostPlanCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.price,
    required this.onActivate,
    this.isLoading = false,
  });

  final String title;
  final String subtitle;
  final String duration;
  final String price;
  final VoidCallback onActivate;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.softGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.rocket_launch_outlined, color: AppColors.primary),
          const SizedBox(height: AppSizes.md),
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.xs),
          Text(subtitle, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSizes.md),
          Text('$duration • $price', style: AppTextStyles.label),
          const SizedBox(height: AppSizes.lg),
          CustomButton(
            label: 'Activate',
            isLoading: isLoading,
            onPressed: isLoading ? null : onActivate,
          ),
        ],
      ),
    );
  }
}
