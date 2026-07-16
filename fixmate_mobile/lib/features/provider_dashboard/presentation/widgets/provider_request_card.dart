import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../bookings/data/models/booking_model.dart';

class ProviderRequestCard extends StatelessWidget {
  const ProviderRequestCard({
    super.key,
    required this.booking,
    this.onAccept,
    this.onReject,
    this.onDetails,
  });

  final BookingModel booking;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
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
            booking.description,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            '${booking.category?.name ?? 'Service'} - ${DateFormatter.formatDate(booking.scheduledDate)} at ${booking.scheduledTime}',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            '${booking.address} - ${booking.estimatedPrice == null ? 'No estimate' : 'LKR ${booking.estimatedPrice!.round()}'}',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: 'Reject',
                  variant: CustomButtonVariant.outline,
                  onPressed: onReject,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: CustomButton(label: 'Accept', onPressed: onAccept),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          TextButton(
            onPressed: onDetails,
            child: const Text('View Details'),
          ),
        ],
      ),
    );
  }
}
