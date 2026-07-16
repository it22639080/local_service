import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/payment_provider.dart';

class PaymentDetailsScreen extends ConsumerWidget {
  const PaymentDetailsScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentDetailsProvider(paymentId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.paymentHistory),
        title: const Text('Payment details'),
      ),
      body: SafeArea(
        child: paymentState.when(
          loading: () => const LoadingWidget(message: 'Loading payment...'),
          error: (error, stackTrace) => ErrorStateWidget(
            error: error.toString(),
            onRetry: () => ref.invalidate(paymentDetailsProvider(paymentId)),
          ),
          data: (payment) => ListView(
            padding: AppSizes.pagePadding,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Payment', style: AppTextStyles.h2),
                        ),
                        StatusBadge(label: payment.paymentStatus),
                      ],
                    ),
                    const SizedBox(height: AppSizes.lg),
                    _Line('Amount', 'LKR ${payment.amount.round()}'),
                    _Line('Method', payment.paymentMethod),
                    _Line(
                      'Commission',
                      'LKR ${payment.platformCommission.round()}',
                    ),
                    _Line(
                      'Provider amount',
                      'LKR ${payment.providerAmount.round()}',
                    ),
                    _Line('Transaction', payment.transactionId ?? payment.id),
                    _Line(
                        'Booking', payment.booking?.title ?? payment.bookingId),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.label,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
