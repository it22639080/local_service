import '../../../bookings/data/models/booking_model.dart';

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.bookingId,
    required this.amount,
    required this.platformCommission,
    required this.providerAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    this.transactionId,
    this.paidAt,
    this.booking,
    this.providerName,
  });

  final String id;
  final String bookingId;
  final double amount;
  final double platformCommission;
  final double providerAmount;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime createdAt;
  final String? transactionId;
  final DateTime? paidAt;
  final BookingModel? booking;
  final String? providerName;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final bookingJson = json['booking'];
    final providerJson = json['provider'];
    return PaymentModel(
      id: json['id']?.toString() ?? '',
      bookingId: json['bookingId']?.toString() ?? '',
      amount: _toDouble(json['amount']),
      platformCommission: _toDouble(json['platformCommission']),
      providerAmount: _toDouble(json['providerAmount']),
      paymentMethod: json['paymentMethod']?.toString() ?? 'cash',
      paymentStatus: json['paymentStatus']?.toString() ?? 'pending',
      transactionId: json['transactionId']?.toString(),
      paidAt: DateTime.tryParse(json['paidAt']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      booking: bookingJson is Map<String, dynamic>
          ? BookingModel.fromJson({
              ...bookingJson,
              'description': bookingJson['description'] ?? '',
              'address': bookingJson['address'] ?? '',
            })
          : null,
      providerName: providerJson is Map<String, dynamic>
          ? providerJson['businessName']?.toString()
          : null,
    );
  }

  static double _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
