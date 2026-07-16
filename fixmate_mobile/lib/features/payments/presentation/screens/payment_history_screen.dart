import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/payment_model.dart';
import '../providers/payment_provider.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  static const _filters = ['all', 'paid', 'cash', 'pending', 'failed'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(paymentStatusFilterProvider);
    final historyState = ref.watch(paymentHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Payment history'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(paymentHistoryProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Payments',
                subtitle: 'Track cash and online service payments.',
                icon: Icons.receipt_long_outlined,
              ),
              const SizedBox(height: AppSizes.lg),
              Wrap(
                spacing: AppSizes.sm,
                children: _filters
                    .map(
                      (filter) => ChoiceChip(
                        label: Text(filter.replaceAll('_', ' ')),
                        selected: selected == filter,
                        onSelected: (_) => ref
                            .read(paymentStatusFilterProvider.notifier)
                            .state = filter,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSizes.lg),
              historyState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading payments...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(paymentHistoryProvider),
                ),
                data: (history) {
                  if (history.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No payments yet',
                      subtitle:
                          'Your payment history appears after booking payments.',
                    );
                  }
                  return Column(
                    children: history.items
                        .map(
                          (payment) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: _PaymentTile(payment: payment),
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
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final PaymentModel payment;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push(AppRoutes.paymentDetails(payment.id)),
      child: Row(
        children: [
          const CircleAvatar(child: Icon(Icons.receipt_long_outlined)),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.booking?.title ?? 'Service payment',
                  style: AppTextStyles.h4,
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  '${payment.paymentMethod} • LKR ${payment.amount.round()}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          StatusBadge(label: payment.paymentStatus),
        ],
      ),
    );
  }
}
