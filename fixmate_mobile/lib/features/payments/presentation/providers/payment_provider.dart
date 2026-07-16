import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/payment_remote_datasource.dart';
import '../../data/models/payment_history_response_model.dart';
import '../../data/models/payment_model.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(
    PaymentRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final paymentStatusFilterProvider = StateProvider<String>((ref) => 'all');

final paymentHistoryProvider = FutureProvider<PaymentHistoryResponseModel>((
  ref,
) {
  final status = ref.watch(paymentStatusFilterProvider);
  return ref.watch(paymentRepositoryProvider).history(status: status);
});

final paymentDetailsProvider =
    FutureProvider.family<PaymentModel, String>((ref, id) {
  return ref.watch(paymentRepositoryProvider).details(id);
});

final paymentActionProvider =
    StateNotifierProvider<PaymentActionController, AsyncValue<PaymentModel?>>(
  (ref) => PaymentActionController(ref.watch(paymentRepositoryProvider)),
);

class PaymentActionController extends StateNotifier<AsyncValue<PaymentModel?>> {
  PaymentActionController(this._repository) : super(const AsyncData(null));

  final PaymentRepository _repository;

  Future<PaymentModel?> payCash(String bookingId) async {
    state = const AsyncLoading();
    try {
      final payment = await _repository.cash(bookingId);
      state = AsyncData(payment);
      return payment;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<PaymentModel?> payOnlineMock(String bookingId) async {
    state = const AsyncLoading();
    try {
      final intent = await _repository.createIntent(
        bookingId: bookingId,
        paymentMethod: 'stripe',
      );
      final payment = await _repository.confirm(
        bookingId: bookingId,
        paymentMethod: intent.gateway,
        transactionId: intent.payment.transactionId ??
            'mobile_mock_${DateTime.now().millisecondsSinceEpoch}',
      );
      state = AsyncData(payment);
      return payment;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }
}
