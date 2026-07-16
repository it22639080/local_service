import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../providers/payment_provider.dart';
import '../widgets/payment_method_card.dart';
import '../widgets/payment_summary_card.dart';

class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  String _method = 'cash';

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingDetailsProvider(widget.bookingId));
    final actionState = ref.watch(paymentActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(
          fallbackRoute: AppRoutes.bookingDetails(widget.bookingId),
        ),
        title: const Text('Payment method'),
      ),
      body: SafeArea(
        child: bookingState.when(
          loading: () => const LoadingWidget(message: 'Loading checkout...'),
          error: (error, stackTrace) => ErrorStateWidget(
            error: error.toString(),
            onRetry: () =>
                ref.invalidate(bookingDetailsProvider(widget.bookingId)),
          ),
          data: (booking) => ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Secure checkout',
                subtitle:
                    'Choose cash or demo online payment. Real gateways connect with production keys.',
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: AppSizes.xl),
              PaymentSummaryCard(booking: booking),
              const SizedBox(height: AppSizes.lg),
              PaymentMethodCard(
                title: 'Cash',
                subtitle: 'Pay the provider directly after service.',
                icon: Icons.payments_outlined,
                isSelected: _method == 'cash',
                onTap: () => setState(() => _method = 'cash'),
              ),
              const SizedBox(height: AppSizes.md),
              PaymentMethodCard(
                title: 'Online payment',
                subtitle: 'Stripe/PayHere-ready demo payment mode.',
                icon: Icons.credit_card_outlined,
                badge: 'Demo',
                isSelected: _method == 'online',
                onTap: () => setState(() => _method = 'online'),
              ),
              const SizedBox(height: AppSizes.xl),
              CustomButton(
                label: _method == 'cash' ? 'Confirm Cash' : 'Pay Demo Online',
                icon: Icons.verified_outlined,
                isLoading: actionState.isLoading,
                onPressed:
                    actionState.isLoading ? null : () => _submit(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(paymentActionProvider.notifier);
    final payment = _method == 'cash'
        ? await controller.payCash(widget.bookingId)
        : await controller.payOnlineMock(widget.bookingId);

    if (payment == null || !context.mounted) return;
    ref.invalidate(bookingDetailsProvider(widget.bookingId));
    ref.invalidate(paymentHistoryProvider);
    context.go(AppRoutes.paymentConfirmation(payment.id));
  }
}
