import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../bookings/data/models/booking_model.dart';

class PaymentSummaryCard extends StatelessWidget {
  const PaymentSummaryCard({super.key, required this.booking});

  final BookingModel booking;

  @override
  Widget build(BuildContext context) {
    final amount = booking.finalPrice ?? booking.estimatedPrice ?? 0;
    return AppCard(
      gradient: AppColors.softGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Payment summary', style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.md),
          Text(booking.title, style: AppTextStyles.h4),
          const SizedBox(height: AppSizes.xs),
          Text(
            booking.provider?.businessName ?? 'Service provider',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSizes.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Amount', style: AppTextStyles.label),
              Text(
                'LKR ${amount.round()}',
                style: AppTextStyles.h2.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            'Secure checkout - cash and demo online payments supported.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
