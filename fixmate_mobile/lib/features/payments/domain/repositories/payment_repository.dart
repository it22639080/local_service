import '../../data/models/payment_history_response_model.dart';
import '../../data/models/payment_intent_model.dart';
import '../../data/models/payment_model.dart';

abstract class PaymentRepository {
  Future<PaymentIntentModel> createIntent({
    required String bookingId,
    required String paymentMethod,
  });

  Future<PaymentModel> confirm({
    required String bookingId,
    required String paymentMethod,
    required String transactionId,
  });

  Future<PaymentModel> cash(String bookingId);

  Future<PaymentHistoryResponseModel> history({String status});

  Future<PaymentModel> details(String id);
}
