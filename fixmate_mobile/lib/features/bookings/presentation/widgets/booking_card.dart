import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/premium_animated.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    this.onTap,
  });

  final BookingModel booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PremiumEntrance(
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.title,
                    style: AppTextStyles.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StatusBadge(label: booking.status),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              booking.provider?.businessName ?? 'Provider',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              '${booking.category?.name ?? 'Service'} - ${DateFormatter.formatDate(booking.scheduledDate)} at ${booking.scheduledTime}',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Payment: ${booking.paymentStatus} - Estimate: ${booking.estimatedPrice == null ? 'N/A' : 'LKR ${booking.estimatedPrice!.round()}'}',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
