import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../bookings/data/models/booking_model.dart';
import '../../../bookings/presentation/widgets/booking_status_timeline.dart';
import '../providers/provider_booking_provider.dart';
import '../providers/provider_dashboard_provider.dart';
import '../widgets/job_action_buttons.dart';
import 'package:go_router/go_router.dart';

class ProviderJobDetailsScreen extends ConsumerWidget {
  const ProviderJobDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsState = ref.watch(providerJobDetailsProvider(bookingId));
    final actionState = ref.watch(providerBookingActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.providerJobs),
        title: const Text('Job Details'),
      ),
      body: SafeArea(
        child: detailsState.when(
          loading: () => const LoadingWidget(message: 'Loading job details...'),
          error: (error, stackTrace) => Padding(
            padding: AppSizes.pagePadding,
            child: ErrorStateWidget(
              error: error.toString(),
              onRetry: () =>
                  ref.invalidate(providerJobDetailsProvider(bookingId)),
            ),
          ),
          data: (booking) => RefreshIndicator(
            onRefresh: () =>
                ref.refresh(providerJobDetailsProvider(bookingId).future),
            child: ListView(
              padding: AppSizes.pagePadding,
              children: [
                AppCard(
                  gradient: AppColors.brandGradient,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(label: booking.status, color: Colors.white),
                      const SizedBox(height: AppSizes.md),
                      Text(
                        booking.title,
                        style: AppTextStyles.h1.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        booking.customer?.fullName ?? 'Customer',
                        style:
                            AppTextStyles.body.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                _DetailSection(booking: booking),
                const SizedBox(height: AppSizes.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Job timeline', style: AppTextStyles.h3),
                      const SizedBox(height: AppSizes.md),
                      BookingStatusTimeline(status: booking.status),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                JobActionButtons(
                  status: booking.status,
                  isLoading: actionState.isLoading,
                  onAccept: () => _accept(context, ref, booking.id),
                  onReject: () => _reject(context, ref, booking.id),
                  onStart: () => _start(context, ref, booking.id),
                  onComplete: () => _complete(context, ref, booking.id),
                ),
                if (booking.status == 'accepted' ||
                    booking.status == 'in_progress') ...[
                  const SizedBox(height: AppSizes.md),
                  FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.chats),
                    icon: const Icon(Icons.forum_outlined),
                    label: const Text('Chat with Customer'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await _confirm(
      context,
      title: 'Accept this job?',
      message: 'The customer will see this booking as accepted.',
      action: 'Accept',
    );
    if (!confirmed || !context.mounted) return;
    await _runAction(context, ref, () {
      return ref.read(providerBookingActionProvider.notifier).accept(id);
    }, 'Job accepted.');
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final reason = await _reasonDialog(context);
    if (reason == null || !context.mounted) return;
    await _runAction(context, ref, () {
      return ref
          .read(providerBookingActionProvider.notifier)
          .reject(id, reason: reason.isEmpty ? null : reason);
    }, 'Job rejected.');
  }

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await _confirm(
      context,
      title: 'Start this job?',
      message: 'This marks the job as in progress.',
      action: 'Start',
    );
    if (!confirmed || !context.mounted) return;
    await _runAction(context, ref, () {
      return ref.read(providerBookingActionProvider.notifier).start(id);
    }, 'Job started.');
  }

  Future<void> _complete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final input = await _finalPriceDialog(context);
    if (input == null || !context.mounted) return;
    await _runAction(context, ref, () {
      return ref
          .read(providerBookingActionProvider.notifier)
          .complete(id, finalPrice: input.finalPrice);
    }, 'Job completed.');
  }

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<BookingModel?> Function() action,
    String successMessage,
  ) async {
    final result = await action();
    if (!context.mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action failed. Please try again.')),
      );
      return;
    }
    ref.invalidate(providerJobDetailsProvider(bookingId));
    ref.invalidate(providerRequestsProvider);
    ref.invalidate(providerJobsProvider);
    ref.invalidate(providerDashboardProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(successMessage)));
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<String?> _reasonDialog(BuildContext context) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject job'),
        content: CustomTextField(
          label: 'Reason optional',
          hint: 'Short note for the customer',
          controller: controller,
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    return reason;
  }

  Future<_CompletionInput?> _finalPriceDialog(BuildContext context) async {
    final controller = TextEditingController();
    final input = await showDialog<_CompletionInput>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete job'),
        content: CustomTextField(
          label: 'Final price optional',
          hint: 'Example: 4500',
          controller: controller,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              Navigator.pop(context, _CompletionInput(value));
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
    controller.dispose();
    return input;
  }
}

class _CompletionInput {
  const _CompletionInput(this.finalPrice);

  final double? finalPrice;
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.booking});

  final BookingModel booking;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Job information', style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.md),
          _DetailRow('Customer', booking.customer?.fullName ?? 'Customer'),
          _DetailRow('Category', booking.category?.name ?? 'Service'),
          _DetailRow('Date', DateFormatter.formatDate(booking.scheduledDate)),
          _DetailRow('Time', booking.scheduledTime),
          _DetailRow('Address', booking.address),
          _DetailRow('Payment', booking.paymentStatus),
          _DetailRow(
            'Price',
            booking.finalPrice == null
                ? 'Estimate: ${_money(booking.estimatedPrice)}'
                : 'Final: ${_money(booking.finalPrice)}',
          ),
          const SizedBox(height: AppSizes.sm),
          const Text('Description', style: AppTextStyles.label),
          const SizedBox(height: AppSizes.xs),
          Text(booking.description, style: AppTextStyles.body),
        ],
      ),
    );
  }

  String _money(double? value) {
    if (value == null) return 'N/A';
    return 'LKR ${value.round()}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label, style: AppTextStyles.label),
          ),
          Expanded(child: Text(value, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
