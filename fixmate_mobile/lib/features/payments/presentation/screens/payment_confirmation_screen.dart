import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/payment_provider.dart';
import '../widgets/payment_status_card.dart';

class PaymentConfirmationScreen extends ConsumerWidget {
  const PaymentConfirmationScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentDetailsProvider(paymentId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.paymentHistory),
        title: const Text('Payment confirmation'),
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
              PaymentStatusCard(payment: payment),
              const SizedBox(height: AppSizes.xl),
              CustomButton(
                label: 'View Booking',
                onPressed: () =>
                    context.push(AppRoutes.bookingDetails(payment.bookingId)),
              ),
              const SizedBox(height: AppSizes.md),
              CustomButton(
                label: 'Payment History',
                variant: CustomButtonVariant.outline,
                onPressed: () => context.push(AppRoutes.paymentHistory),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
