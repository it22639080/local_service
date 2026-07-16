import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  static const filters = [
    ('all', 'All'),
    ('pending', 'Pending'),
    ('accepted', 'Accepted'),
    ('in_progress', 'In Progress'),
    ('completed', 'Completed'),
    ('cancelled', 'Cancelled'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(bookingStatusFilterProvider);
    final bookingsState = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('My bookings'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myBookingsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Booking history',
                subtitle:
                    'Track requests, accepted jobs, and completed services.',
                icon: Icons.receipt_long_outlined,
              ),
              const SizedBox(height: AppSizes.lg),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in filters)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSizes.sm),
                        child: ChoiceChip(
                          label: Text(filter.$2),
                          selected: selected == filter.$1,
                          onSelected: (_) {
                            ref
                                .read(bookingStatusFilterProvider.notifier)
                                .state = filter.$1;
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              bookingsState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading bookings...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(myBookingsProvider),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No bookings yet',
                      subtitle:
                          'Your customer booking requests will show here.',
                    );
                  }
                  return Column(
                    children: [
                      for (final booking in response.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: BookingCard(
                            booking: booking,
                            onTap: () => context.push(
                              AppRoutes.bookingDetails(booking.id),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
