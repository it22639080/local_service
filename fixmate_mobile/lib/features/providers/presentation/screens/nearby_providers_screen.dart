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
import '../../../ads/presentation/widgets/native_ad_placeholder.dart';
import '../providers/provider_provider.dart';
import '../widgets/provider_card.dart';
import '../widgets/provider_filter_sheet.dart';

class NearbyProvidersScreen extends ConsumerStatefulWidget {
  const NearbyProvidersScreen({super.key, this.categoryId});

  final String? categoryId;

  @override
  ConsumerState<NearbyProvidersScreen> createState() =>
      _NearbyProvidersScreenState();
}

class _NearbyProvidersScreenState extends ConsumerState<NearbyProvidersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(providerFiltersProvider.notifier).state =
          ref.read(providerFiltersProvider).copyWith(
                categoryId: widget.categoryId,
                clearCategory: widget.categoryId == null,
              );
    });
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(providerFiltersProvider);
    final providersState = ref.watch(nearbyProvidersProvider(filters));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Nearby providers'),
        actions: [
          IconButton(
            onPressed: () => _openFilters(context, filters),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(nearbyProvidersProvider(filters).future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Trusted providers nearby',
                subtitle:
                    'Using sample Colombo coordinates until real GPS is added.',
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              providersState.when(
                loading: () => const LoadingWidget(
                  message: 'Finding providers near you...',
                ),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () =>
                      ref.invalidate(nearbyProvidersProvider(filters)),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No providers found',
                      subtitle: 'Try widening the radius or clearing filters.',
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < response.items.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: ProviderCard(
                            provider: response.items[i],
                            onTap: () => context.push(
                              AppRoutes.providerDetails(response.items[i].id),
                            ),
                            onBookNow: () => context.push(
                              AppRoutes.bookingForm(
                                response.items[i].id,
                                categoryId: response.items[i].categories.isEmpty
                                    ? null
                                    : response.items[i].categories.first.id,
                              ),
                            ),
                          ),
                        ),
                        if ((i + 1) % 5 == 0)
                          const Padding(
                            padding: EdgeInsets.only(bottom: AppSizes.md),
                            child: NativeAdPlaceholder(),
                          ),
                      ],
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

  Future<void> _openFilters(
    BuildContext context,
    ProviderFilters filters,
  ) async {
    final updated = await showModalBottomSheet<ProviderFilters>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ProviderFilterSheet(initialFilters: filters),
    );
    if (updated != null) {
      ref.read(providerFiltersProvider.notifier).state = updated;
    }
  }
}
