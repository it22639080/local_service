import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../bookings/data/models/booking_model.dart';

class ProviderJobCard extends StatelessWidget {
  const ProviderJobCard({
    super.key,
    required this.booking,
    this.onDetails,
  });

  final BookingModel booking;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(booking.title, style: AppTextStyles.h3)),
              StatusBadge(label: booking.status),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            booking.customer?.fullName ?? 'Customer',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            '${booking.category?.name ?? 'Service'} - ${DateFormatter.formatDate(booking.scheduledDate)} at ${booking.scheduledTime}',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSizes.xs),
          Text(booking.address, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Payment ${booking.paymentStatus} - ${booking.finalPrice == null ? 'Estimate: ${booking.estimatedPrice ?? 'N/A'}' : 'Final: ${booking.finalPrice}'}',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSizes.md),
          CustomButton(
            label: 'View Details',
            variant: CustomButtonVariant.outline,
            onPressed: onDetails,
          ),
        ],
      ),
    );
  }
}
