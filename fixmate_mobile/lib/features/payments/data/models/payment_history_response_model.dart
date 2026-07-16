import 'payment_model.dart';

class PaymentHistoryResponseModel {
  const PaymentHistoryResponseModel({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<PaymentModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory PaymentHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final pagination = json['pagination'] as Map<String, dynamic>? ?? {};
    return PaymentHistoryResponseModel(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(PaymentModel.fromJson)
              .toList()
          : const [],
      page: _toInt(pagination['page'], fallback: 1),
      limit: _toInt(pagination['limit'], fallback: 10),
      total: _toInt(pagination['total']),
      totalPages: _toInt(pagination['totalPages']),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
