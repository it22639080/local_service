import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/monetization_provider.dart';
import '../widgets/boost_plan_card.dart';

class ProviderBoostScreen extends ConsumerWidget {
  const ProviderBoostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boostsState = ref.watch(myBoostsProvider);
    final actionState = ref.watch(monetizationActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Boost profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSizes.pagePadding,
          children: [
            const AppGradientHeader(
              title: 'Boost your visibility',
              subtitle:
                  'Demo boost activation uses cash/mock mode until real gateway billing is enabled.',
              icon: Icons.rocket_launch_outlined,
            ),
            const SizedBox(height: AppSizes.xl),
            BoostPlanCard(
              title: 'Featured for 7 days',
              subtitle:
                  'Get a featured badge and priority marketplace ranking.',
              duration: '7 days',
              price: 'LKR 3,500',
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'featured', 7),
            ),
            const SizedBox(height: AppSizes.md),
            BoostPlanCard(
              title: 'Featured for 30 days',
              subtitle: 'Stay visible for a full month of customer searches.',
              duration: '30 days',
              price: 'LKR 15,000',
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'featured', 30),
            ),
            const SizedBox(height: AppSizes.md),
            BoostPlanCard(
              title: 'Top Search',
              subtitle: 'Extra priority for high-intent local search results.',
              duration: '7 days',
              price: 'LKR 6,300',
              isLoading: actionState.isLoading,
              onActivate: () => _activate(context, ref, 'top_search', 7),
            ),
            const SizedBox(height: AppSizes.xl),
            boostsState.maybeWhen(
              data: (boosts) => boosts.isEmpty
                  ? const EmptyStateWidget(
                      title: 'No boosts yet',
                      subtitle: 'Activated boosts will appear here.',
                    )
                  : Wrap(
                      spacing: AppSizes.sm,
                      runSpacing: AppSizes.sm,
                      children: boosts
                          .map(
                            (boost) => StatusBadge(
                              label: '${boost.boostType} • ${boost.status}',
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
    String boostType,
    int durationDays,
  ) async {
    final ok = await ref
        .read(monetizationActionProvider.notifier)
        .activateBoost(boostType, durationDays);
    if (!context.mounted) return;
    if (ok) {
      ref.invalidate(myBoostsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provider boost activated.')),
      );
    }
  }
}
