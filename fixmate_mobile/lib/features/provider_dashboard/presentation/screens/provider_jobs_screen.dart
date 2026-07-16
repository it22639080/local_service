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
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../providers/provider_booking_provider.dart';
import '../widgets/provider_job_card.dart';

class ProviderJobsScreen extends ConsumerWidget {
  const ProviderJobsScreen({super.key});

  static const _filters = {
    'all': 'All',
    'accepted': 'Accepted',
    'in_progress': 'In Progress',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(providerJobFilterProvider);
    final jobsState = ref.watch(providerJobsProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('My Jobs'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(providerJobsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Active job board',
                subtitle: 'Track accepted, in-progress, and completed work.',
                icon: Icons.work_outline,
              ),
              const SizedBox(height: AppSizes.lg),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.entries
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(right: AppSizes.sm),
                          child: ChoiceChip(
                            label: Text(entry.value),
                            selected: selectedFilter == entry.key,
                            onSelected: (_) => ref
                                .read(providerJobFilterProvider.notifier)
                                .state = entry.key,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              jobsState.when(
                loading: () => const LoadingWidget(message: 'Loading jobs...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(providerJobsProvider),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No jobs here yet',
                      subtitle: 'Accepted and active jobs will appear here.',
                    );
                  }
                  return Column(
                    children: [
                      ...response.items.map(
                        (booking) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: ProviderJobCard(
                            booking: booking,
                            onDetails: () => context.push(
                              AppRoutes.providerJobDetails(booking.id),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      const Center(child: BannerAdWidget()),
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
