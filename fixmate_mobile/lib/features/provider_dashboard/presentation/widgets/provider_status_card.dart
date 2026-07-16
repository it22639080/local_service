import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';

class ProviderStatusCard extends StatelessWidget {
  const ProviderStatusCard({
    super.key,
    required this.status,
    this.businessName,
  });

  final String status;
  final String? businessName;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final message = switch (normalized) {
      'approved' => 'Your profile is live and ready to receive bookings.',
      'rejected' => 'Your profile needs updates before approval.',
      'suspended' => 'Your account is suspended. Contact FixMate support.',
      _ => 'Your profile is under review by the admin team.',
    };

    return AppCard(
      gradient: AppColors.softGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusBadge(label: status),
          const SizedBox(height: AppSizes.md),
          Text(businessName ?? 'Provider profile', style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.sm),
          Text(message, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
