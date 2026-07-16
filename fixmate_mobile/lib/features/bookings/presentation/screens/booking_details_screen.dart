import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_status_timeline.dart';
import 'package:go_router/go_router.dart';

class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingState = ref.watch(bookingDetailsProvider(bookingId));
    final actionState = ref.watch(bookingActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.myBookings),
        title: const Text('Booking details'),
      ),
      body: SafeArea(
        child: bookingState.when(
          loading: () => const LoadingWidget(message: 'Loading booking...'),
          error: (error, stackTrace) => ErrorStateWidget(
            error: error.toString(),
            onRetry: () => ref.invalidate(bookingDetailsProvider(bookingId)),
          ),
          data: (booking) => ListView(
            padding: AppSizes.pagePadding,
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(booking.title, style: AppTextStyles.h2),
                        ),
                        StatusBadge(label: booking.status),
                      ],
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Text(booking.description, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Provider', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      booking.provider?.businessName ?? 'Provider',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSizes.md),
                    const Text('Category', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      booking.category?.name ?? 'Service',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Schedule', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      '${DateFormatter.formatDate(booking.scheduledDate)} at ${booking.scheduledTime}',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppSizes.md),
                    const Text('Address', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.sm),
                    Text(booking.address, style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppSizes.md),
                    const Text('Payment', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      '${booking.paymentStatus} - Estimate: ${booking.estimatedPrice == null ? 'N/A' : 'LKR ${booking.estimatedPrice!.round()}'}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Timeline', style: AppTextStyles.h4),
                    const SizedBox(height: AppSizes.md),
                    BookingStatusTimeline(status: booking.status),
                  ],
                ),
              ),
              if (booking.canCancel) ...[
                const SizedBox(height: AppSizes.xl),
                CustomButton(
                  label: 'Cancel booking',
                  isLoading: actionState.isLoading,
                  variant: CustomButtonVariant.outline,
                  onPressed: actionState.isLoading
                      ? null
                      : () => _confirmCancel(context, ref),
                ),
              ],
              if (_canPay(booking.status, booking.paymentStatus)) ...[
                const SizedBox(height: AppSizes.md),
                CustomButton(
                  label: 'Pay Now',
                  icon: Icons.payments_outlined,
                  onPressed: () =>
                      context.push(AppRoutes.paymentMethod(booking.id)),
                ),
              ],
              if (booking.status == 'accepted' ||
                  booking.status == 'in_progress') ...[
                const SizedBox(height: AppSizes.md),
                CustomButton(
                  label: 'Chat with Provider',
                  icon: Icons.forum_outlined,
                  onPressed: () => context.push(AppRoutes.chats),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _canPay(String status, String paymentStatus) {
    return ['accepted', 'in_progress', 'completed'].contains(status) &&
        paymentStatus == 'pending';
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason optional',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Cancel booking',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final updated = await ref.read(bookingActionProvider.notifier).cancel(
          bookingId,
          reason: reasonController.text,
        );
    if (updated != null && context.mounted) {
      ref.invalidate(bookingDetailsProvider(bookingId));
      ref.invalidate(myBookingsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully.')),
      );
    }
  }
}
