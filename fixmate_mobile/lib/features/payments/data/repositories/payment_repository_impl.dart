import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_datasource.dart';
import '../models/payment_history_response_model.dart';
import '../models/payment_intent_model.dart';
import '../models/payment_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl(this._datasource);

  final PaymentRemoteDatasource _datasource;

  @override
  Future<PaymentIntentModel> createIntent({
    required String bookingId,
    required String paymentMethod,
  }) =>
      _datasource.createIntent(
        bookingId: bookingId,
        paymentMethod: paymentMethod,
      );

  @override
  Future<PaymentModel> confirm({
    required String bookingId,
    required String paymentMethod,
    required String transactionId,
  }) =>
      _datasource.confirm(
        bookingId: bookingId,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
      );

  @override
  Future<PaymentModel> cash(String bookingId) => _datasource.cash(bookingId);

  @override
  Future<PaymentHistoryResponseModel> history({String status = 'all'}) =>
      _datasource.history(status: status);

  @override
  Future<PaymentModel> details(String id) => _datasource.details(id);
}
