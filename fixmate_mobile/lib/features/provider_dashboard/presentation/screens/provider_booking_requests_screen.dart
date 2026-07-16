import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/provider_booking_provider.dart';
import '../providers/provider_dashboard_provider.dart';
import '../widgets/provider_request_card.dart';

class ProviderBookingRequestsScreen extends ConsumerWidget {
  const ProviderBookingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsState = ref.watch(providerRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Booking Requests'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(providerRequestsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'New customer requests',
                subtitle: 'Review incoming jobs and keep your schedule clean.',
                icon: Icons.inbox_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              const Text('Pending requests', style: AppTextStyles.h2),
              const SizedBox(height: AppSizes.md),
              requestsState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading requests...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(providerRequestsProvider),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No pending requests',
                      subtitle: 'Fresh booking requests will show up here.',
                    );
                  }
                  return Column(
                    children: response.items
                        .map(
                          (booking) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: ProviderRequestCard(
                              booking: booking,
                              onDetails: () => context.push(
                                AppRoutes.providerJobDetails(booking.id),
                              ),
                              onAccept: () => _confirmAccept(
                                context,
                                ref,
                                booking.id,
                              ),
                              onReject: () => _rejectWithReason(
                                context,
                                ref,
                                booking.id,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAccept(
    BuildContext context,
    WidgetRef ref,
    String bookingId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept request?'),
        content: const Text('This booking will move into your jobs list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await ref
        .read(providerBookingActionProvider.notifier)
        .accept(bookingId);
    if (!context.mounted) return;
    if (result == null) {
      _showMessage(context, 'Could not accept this request.');
      return;
    }
    _refreshProviderLists(ref);
    _showMessage(context, 'Request accepted.');
  }

  Future<void> _rejectWithReason(
    BuildContext context,
    WidgetRef ref,
    String bookingId,
  ) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject request'),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Reason optional',
            hintText: 'Add a short note for the customer',
          ),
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
    if (reason == null || !context.mounted) return;
    final result = await ref
        .read(providerBookingActionProvider.notifier)
        .reject(bookingId, reason: reason.isEmpty ? null : reason);
    if (!context.mounted) return;
    if (result == null) {
      _showMessage(context, 'Could not reject this request.');
      return;
    }
    _refreshProviderLists(ref);
    _showMessage(context, 'Request rejected.');
  }

  void _refreshProviderLists(WidgetRef ref) {
    ref.invalidate(providerRequestsProvider);
    ref.invalidate(providerJobsProvider);
    ref.invalidate(providerDashboardProvider);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
