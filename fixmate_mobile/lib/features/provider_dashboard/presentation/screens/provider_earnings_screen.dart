import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/provider_dashboard_provider.dart';
import '../widgets/earnings_summary_card.dart';

class ProviderEarningsScreen extends ConsumerWidget {
  const ProviderEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsState = ref.watch(providerEarningsProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Earnings'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(providerEarningsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Earnings overview',
                subtitle: 'Payment payouts connect in a later phase.',
                icon: Icons.payments_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              earningsState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading earnings...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(providerEarningsProvider),
                ),
                data: (summary) {
                  return Column(
                    children: [
                      EarningsSummaryCard(
                        completedJobs: summary.completedJobs,
                        estimatedEarnings: summary.totalEarnings,
                      ),
                      const SizedBox(height: AppSizes.md),
                      _InfoCard(
                        title: 'Pending payout',
                        value: 'LKR ${summary.pendingPayout.round()}',
                        subtitle:
                            'Placeholder payout balance until settlements ship.',
                      ),
                      const SizedBox(height: AppSizes.md),
                      _InfoCard(
                        title: 'This month',
                        value: 'LKR ${summary.thisMonthEarnings.round()}',
                        subtitle: 'Earnings received during this month.',
                      ),
                      const SizedBox(height: AppSizes.md),
                      _InfoCard(
                        title: 'Platform commission',
                        value: 'LKR ${summary.platformCommissionTotal.round()}',
                        subtitle:
                            'Total FixMate commission calculated from payments.',
                      ),
                      const SizedBox(height: AppSizes.md),
                      _InfoCard(
                        title: 'Cash vs online',
                        value:
                            '${summary.cashJobs} cash • ${summary.onlineJobs} online',
                        subtitle: '${summary.paidJobs} paid online jobs.',
                      ),
                      const SizedBox(height: AppSizes.lg),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Recent payments',
                          style: AppTextStyles.h3,
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      if (summary.recentPayments.isEmpty)
                        const _InfoCard(
                          title: 'No payments yet',
                          value: 'LKR 0',
                          subtitle:
                              'Cash and online payments will appear here.',
                        )
                      else
                        ...summary.recentPayments.map(
                          (payment) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: AppCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          payment.booking?.title ??
                                              'Service payment',
                                          style: AppTextStyles.h4,
                                        ),
                                        const SizedBox(height: AppSizes.xs),
                                        Text(
                                          'LKR ${payment.providerAmount.round()} provider amount',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(label: payment.paymentStatus),
                                ],
                              ),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.label),
          const SizedBox(height: AppSizes.sm),
          Text(value, style: AppTextStyles.h2),
          const SizedBox(height: AppSizes.xs),
          Text(subtitle, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
