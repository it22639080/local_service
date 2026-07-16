import '../../../../core/network/dio_client.dart';
import '../models/payment_history_response_model.dart';
import '../models/payment_intent_model.dart';
import '../models/payment_model.dart';

class PaymentRemoteDatasource {
  PaymentRemoteDatasource(this._client);

  final DioClient _client;

  Future<PaymentIntentModel> createIntent({
    required String bookingId,
    required String paymentMethod,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/payments/create-intent',
      data: {
        'bookingId': bookingId,
        'paymentMethod': paymentMethod,
      },
    );
    return PaymentIntentModel.fromJson(_unwrap(response.data));
  }

  Future<PaymentModel> confirm({
    required String bookingId,
    required String paymentMethod,
    required String transactionId,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/payments/confirm',
      data: {
        'bookingId': bookingId,
        'paymentMethod': paymentMethod,
        'transactionId': transactionId,
        'gatewayResponse': {'mode': 'mobile_mock'},
      },
    );
    return PaymentModel.fromJson(_unwrap(response.data));
  }

  Future<PaymentModel> cash(String bookingId) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/payments/cash',
      data: {'bookingId': bookingId},
    );
    return PaymentModel.fromJson(_unwrap(response.data));
  }

  Future<PaymentHistoryResponseModel> history({String status = 'all'}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/payments/history',
      queryParameters: {
        if (status != 'all') 'status': status,
      },
    );
    return PaymentHistoryResponseModel.fromJson(_unwrap(response.data));
  }

  Future<PaymentModel> details(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/payments/$id');
    return PaymentModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
