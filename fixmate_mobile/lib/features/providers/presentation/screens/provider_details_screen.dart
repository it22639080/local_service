import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/provider_provider.dart';
import '../widgets/provider_rating_row.dart';

class ProviderDetailsScreen extends ConsumerWidget {
  const ProviderDetailsScreen({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerState = ref.watch(providerDetailsProvider(providerId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.nearbyProviders),
        title: const Text('Provider details'),
      ),
      body: SafeArea(
        child: providerState.when(
          loading: () => const LoadingWidget(message: 'Loading provider...'),
          error: (error, stackTrace) => ErrorStateWidget(
            error: error.toString(),
            onRetry: () => ref.invalidate(providerDetailsProvider(providerId)),
          ),
          data: (provider) {
            if (provider.id.isEmpty) {
              return const EmptyStateWidget(title: 'Provider not found');
            }
            final categoryId = provider.categories.isEmpty
                ? null
                : provider.categories.first.id;
            return ListView(
              padding: AppSizes.pagePadding,
              children: [
                AppCard(
                  gradient: AppColors.brandGradient,
                  padding: const EdgeInsets.all(AppSizes.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.home_repair_service_outlined,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      Text(
                        provider.businessName,
                        style: AppTextStyles.h1.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        provider.categoryNames,
                        style: AppTextStyles.body.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProviderRatingRow(
                        rating: provider.ratingAverage,
                        totalReviews: provider.totalReviews,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          StatusBadge(
                            label: '${provider.completedJobs} completed jobs',
                            icon: Icons.check_circle_outline,
                          ),
                          StatusBadge(
                            label: provider.priceRangeText,
                            icon: Icons.payments_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                _DetailSection(
                  title: 'About',
                  value: provider.bio ?? 'No bio has been added yet.',
                ),
                _DetailSection(
                  title: 'Experience',
                  value: '${provider.experienceYears} years',
                ),
                _DetailSection(
                  title: 'Service area',
                  value: provider.address ?? 'Address unavailable',
                ),
                const _DetailSection(
                  title: 'Reviews preview',
                  value: 'Customer review cards will be connected later.',
                ),
                const SizedBox(height: AppSizes.xl),
                CustomButton(
                  label: 'Book Now',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => context.push(
                    AppRoutes.bookingForm(provider.id, categoryId: categoryId),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.h4),
            const SizedBox(height: AppSizes.sm),
            Text(value, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    );
  }
}
