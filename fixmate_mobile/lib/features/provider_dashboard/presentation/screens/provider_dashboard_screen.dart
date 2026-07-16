import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../../../ads/presentation/widgets/rewarded_ad_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../notifications/presentation/widgets/notification_badge.dart';
import '../providers/provider_dashboard_provider.dart';
import '../widgets/earnings_summary_card.dart';
import '../widgets/provider_request_card.dart';
import '../widgets/provider_stat_card.dart';
import '../widgets/provider_status_card.dart';

class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(providerDashboardProvider);
    final unreadCount =
        ref.watch(notificationsProvider).valueOrNull?.unreadCount ?? 0;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(providerDashboardProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              dashboardState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading dashboard...'),
                error: (error, stackTrace) {
                  final message = error.toString();
                  final needsApplication =
                      message.toLowerCase().contains('provider profile');
                  return Column(
                    children: [
                      ErrorStateWidget(
                        error: needsApplication
                            ? 'Create your provider application to continue.'
                            : message,
                        onRetry: () => needsApplication
                            ? context.go(AppRoutes.providerApplication)
                            : ref.invalidate(providerDashboardProvider),
                      ),
                      if (needsApplication) ...[
                        const SizedBox(height: AppSizes.md),
                        CustomButton(
                          label: 'Start provider application',
                          icon: Icons.assignment_outlined,
                          onPressed: () =>
                              context.go(AppRoutes.providerApplication),
                        ),
                      ],
                    ],
                  );
                },
                data: (dashboard) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppGradientHeader(
                      leading: const AppBackButton(
                        fallbackRoute: AppRoutes.login,
                        color: Colors.white,
                      ),
                      title: 'Welcome back',
                      subtitle: dashboard.profile.businessName,
                      icon: Icons.business_center_outlined,
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NotificationBadge(
                            icon: Icons.notifications_outlined,
                            count: unreadCount,
                            onPressed: () =>
                                context.push(AppRoutes.notifications),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          IconButton.filledTonal(
                            onPressed: () =>
                                context.push(AppRoutes.providerServiceProfile),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          IconButton.filledTonal(
                            tooltip: 'Logout',
                            onPressed: () => _logout(context, ref),
                            icon: const Icon(Icons.logout_outlined),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    ProviderStatusCard(
                      status: dashboard.profile.approvalStatus,
                      businessName: dashboard.profile.businessName,
                    ),
                    const SizedBox(height: AppSizes.xl),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: AppSizes.md,
                      mainAxisSpacing: AppSizes.md,
                      childAspectRatio: 1.08,
                      children: [
                        ProviderStatCard(
                          label: 'Pending requests',
                          value: dashboard.pendingRequests.toString(),
                          icon: Icons.inbox_outlined,
                          color: AppColors.warning,
                          onTap: () =>
                              context.push(AppRoutes.providerBookingRequests),
                        ),
                        ProviderStatCard(
                          label: 'Accepted jobs',
                          value: dashboard.acceptedJobs.toString(),
                          icon: Icons.work_outline,
                          onTap: () => context.push(AppRoutes.providerJobs),
                        ),
                        ProviderStatCard(
                          label: 'In progress',
                          value: dashboard.inProgressJobs.toString(),
                          icon: Icons.play_circle_outline,
                          color: AppColors.secondary,
                          onTap: () => context.push(AppRoutes.providerJobs),
                        ),
                        ProviderStatCard(
                          label: 'Completed',
                          value: dashboard.completedJobs.toString(),
                          icon: Icons.check_circle_outline,
                          color: AppColors.success,
                          onTap: () => context.push(AppRoutes.providerEarnings),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.xl),
                    EarningsSummaryCard(
                      completedJobs: dashboard.completedJobs,
                      estimatedEarnings: dashboard.estimatedEarnings,
                    ),
                    const SizedBox(height: AppSizes.md),
                    ProviderStatCard(
                      label: 'Messages',
                      value: 'Open',
                      icon: Icons.forum_outlined,
                      color: AppColors.secondary,
                      onTap: () => context.push(AppRoutes.chats),
                    ),
                    const SizedBox(height: AppSizes.md),
                    Row(
                      children: [
                        Expanded(
                          child: ProviderStatCard(
                            label: 'Boost Profile',
                            value: 'Featured',
                            icon: Icons.rocket_launch_outlined,
                            color: AppColors.primary,
                            onTap: () => context.push(AppRoutes.providerBoost),
                          ),
                        ),
                        const SizedBox(width: AppSizes.md),
                        Expanded(
                          child: ProviderStatCard(
                            label: 'Plans',
                            value: 'Pro',
                            icon: Icons.workspace_premium_outlined,
                            color: AppColors.warning,
                            onTap: () =>
                                context.push(AppRoutes.providerSubscription),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.xl),
                    const RewardedAdButton(label: 'Preview boost discount'),
                    const SizedBox(height: AppSizes.md),
                    const Center(child: BannerAdWidget()),
                    const SizedBox(height: AppSizes.xl),
                    const Text('Recent requests', style: AppTextStyles.h2),
                    const SizedBox(height: AppSizes.md),
                    if (dashboard.recentRequests.isEmpty)
                      const EmptyStateWidget(
                        title: 'No pending requests',
                        subtitle: 'New customer requests will appear here.',
                      )
                    else
                      ...dashboard.recentRequests.map(
                        (booking) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.md),
                          child: ProviderRequestCard(
                            booking: booking,
                            onDetails: () => context.push(
                              AppRoutes.providerJobDetails(booking.id),
                            ),
                            onAccept: () {},
                            onReject: () {},
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined), label: 'Requests'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Jobs'),
          NavigationDestination(
              icon: Icon(Icons.forum_outlined), label: 'Messages'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        onDestinationSelected: (index) {
          if (index == 1) context.push(AppRoutes.providerBookingRequests);
          if (index == 2) context.push(AppRoutes.providerJobs);
          if (index == 3) context.push(AppRoutes.chats);
          if (index == 4) context.push(AppRoutes.providerServiceProfile);
        },
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('You will be signed out of your provider account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    ref.invalidate(providerDashboardProvider);
    if (context.mounted) context.go(AppRoutes.login);
  }
}
