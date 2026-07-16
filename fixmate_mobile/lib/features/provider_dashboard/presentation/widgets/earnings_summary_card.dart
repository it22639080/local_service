import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class EarningsSummaryCard extends StatelessWidget {
  const EarningsSummaryCard({
    super.key,
    required this.completedJobs,
    required this.estimatedEarnings,
  });

  final int completedJobs;
  final double estimatedEarnings;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.brandGradient,
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Earnings placeholder',
              style: AppTextStyles.h3.copyWith(color: Colors.white)),
          const SizedBox(height: AppSizes.sm),
          Text(
            'LKR ${estimatedEarnings.round()}',
            style: AppTextStyles.h1.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            '$completedJobs completed jobs - payouts and commission connect later.',
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
