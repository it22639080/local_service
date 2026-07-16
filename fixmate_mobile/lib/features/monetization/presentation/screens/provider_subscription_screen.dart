import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/monetization_provider.dart';
import '../widgets/subscription_plan_card.dart';

class ProviderSubscriptionScreen extends ConsumerWidget {
  const ProviderSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsState = ref.watch(mySubscriptionsProvider);
    final actionState = ref.watch(monetizationActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Subscription plans'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSizes.pagePadding,
          children: [
            const AppGradientHeader(
              title: 'Provider plans',
              subtitle:
                  'Subscription billing is ready for mock activation and gateway wiring.',
              icon: Icons.workspace_premium_outlined,
            ),
            const SizedBox(height: AppSizes.xl),
            SubscriptionPlanCard(
              title: 'Basic Provider',
              price: 'LKR 1,500 / month',
              benefits: const ['More leads', 'Basic analytics placeholder'],
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'basic'),
            ),
            const SizedBox(height: AppSizes.md),
            SubscriptionPlanCard(
              title: 'Pro Provider',
              price: 'LKR 3,000 / month',
              benefits: const [
                'Featured badge',
                'Priority listing',
                'Profile boost placeholder',
              ],
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'pro'),
            ),
            const SizedBox(height: AppSizes.md),
            SubscriptionPlanCard(
              title: 'Business Provider',
              price: 'LKR 5,000 / month',
              benefits: const [
                'More leads',
                'Priority listing',
                'Business analytics placeholder',
              ],
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'business'),
            ),
            const SizedBox(height: AppSizes.xl),
            subscriptionsState.maybeWhen(
              data: (subscriptions) => subscriptions.isEmpty
                  ? const EmptyStateWidget(
                      title: 'No subscriptions yet',
                      subtitle: 'Activated plans will appear here.',
                    )
                  : Wrap(
                      spacing: AppSizes.sm,
                      runSpacing: AppSizes.sm,
                      children: subscriptions
                          .map(
                            (plan) => StatusBadge(
                              label: '${plan.planName} • ${plan.status}',
                            ),
                          )
                          .toList(),
                    ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _activate(
    BuildContext context,
    WidgetRef ref,
    String planName,
  ) async {
    final ok = await ref
        .read(monetizationActionProvider.notifier)
        .activateSubscription(planName);
    if (!context.mounted) return;
    if (ok) {
      ref.invalidate(mySubscriptionsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription activated.')),
      );
    }
  }
}
