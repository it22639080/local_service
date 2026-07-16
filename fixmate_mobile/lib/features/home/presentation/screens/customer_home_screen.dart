import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../../../ads/presentation/widgets/rewarded_ad_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../categories/presentation/widgets/category_card.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../notifications/presentation/widgets/notification_badge.dart';
import '../../../providers/presentation/providers/provider_provider.dart';
import '../../../providers/presentation/widgets/provider_card.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).valueOrNull;
    final categoriesState = ref.watch(categoriesProvider);
    const filters = ProviderFilters();
    final providersState = ref.watch(nearbyProvidersProvider(filters));
    final unreadCount =
        ref.watch(notificationsProvider).valueOrNull?.unreadCount ?? 0;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(nearbyProvidersProvider(filters));
          },
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              AppGradientHeader(
                leading: const AppBackButton(
                  fallbackRoute: AppRoutes.login,
                  color: Colors.white,
                ),
                title: 'Hi, ${user?.fullName.split(' ').first ?? 'Kavindu'}',
                subtitle: 'What service do you need today?',
                icon: Icons.waving_hand_outlined,
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NotificationBadge(
                      icon: Icons.notifications_outlined,
                      count: unreadCount,
                      onPressed: () => context.push(AppRoutes.notifications),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    IconButton.filledTonal(
                      onPressed: () => context.push(AppRoutes.profile),
                      icon: const Icon(Icons.person_outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              AppSearchBar(
                hintText: 'Search plumbers, electricians, cleaners...',
                onFilterTap: () => context.push(AppRoutes.nearbyProviders),
              ),
              const SizedBox(height: AppSizes.xl),
              Row(
                children: [
                  const Expanded(
                    child: Text('Quick services', style: AppTextStyles.h2),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.categories),
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              categoriesState.when(
                loading: () => const SizedBox(
                  height: 132,
                  child: LoadingWidget(message: 'Loading services...'),
                ),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(categoriesProvider),
                ),
                data: (categories) {
                  final quick = categories.take(6).toList();
                  if (quick.isEmpty) {
                    return const EmptyStateWidget(title: 'No services yet');
                  }
                  return GridView.builder(
                    itemCount: quick.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSizes.md,
                      mainAxisSpacing: AppSizes.md,
                      childAspectRatio: 1.05,
                    ),
                    itemBuilder: (context, index) {
                      final category = quick[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => context.push(
                          '${AppRoutes.nearbyProviders}?categoryId=${category.id}',
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: AppSizes.xl),
              Row(
                children: [
                  const Expanded(
                    child: Text('Nearby providers', style: AppTextStyles.h2),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.nearbyProviders),
                    child: const Text('Explore'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              providersState.when(
                loading: () =>
                    const LoadingWidget(message: 'Finding nearby pros...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () =>
                      ref.invalidate(nearbyProvidersProvider(filters)),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No providers nearby',
                      subtitle:
                          'Try exploring all services or widening filters.',
                    );
                  }
                  return Column(
                    children: [
                      for (final provider in response.items.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: ProviderCard(
                            provider: provider,
                            onTap: () => context.push(
                              AppRoutes.providerDetails(provider.id),
                            ),
                            onBookNow: () => context.push(
                              AppRoutes.bookingForm(
                                provider.id,
                                categoryId: provider.categories.isEmpty
                                    ? null
                                    : provider.categories.first.id,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSizes.xl),
              AppCard(
                gradient: AppColors.softGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Booking shortcut', style: AppTextStyles.h3),
                    const SizedBox(height: AppSizes.sm),
                    const Text(
                      'Track pending, accepted, and completed bookings.',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomButton(
                      label: 'View My Bookings',
                      icon: Icons.receipt_long_outlined,
                      onPressed: () => context.push(AppRoutes.myBookings),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    CustomButton(
                      label: 'Messages',
                      icon: Icons.forum_outlined,
                      variant: CustomButtonVariant.outline,
                      onPressed: () => context.push(AppRoutes.chats),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              const RewardedAdButton(label: 'Unlock service tips'),
              const SizedBox(height: AppSizes.lg),
              const Center(child: BannerAdWidget()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
        onDestinationSelected: (index) {
          if (index == 1) context.push(AppRoutes.categories);
          if (index == 2) context.push(AppRoutes.myBookings);
          if (index == 3) context.push(AppRoutes.chats);
          if (index == 4) context.push(AppRoutes.profile);
        },
      ),
    );
  }
}
