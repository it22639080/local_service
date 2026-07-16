import 'payment_model.dart';

class PaymentIntentModel {
  const PaymentIntentModel({
    required this.payment,
    required this.gateway,
    required this.mode,
    this.clientSecret,
    this.message,
  });

  final PaymentModel payment;
  final String gateway;
  final String mode;
  final String? clientSecret;
  final String? message;

  bool get isMockMode => mode == 'mock';

  factory PaymentIntentModel.fromJson(Map<String, dynamic> json) {
    return PaymentIntentModel(
      payment: PaymentModel.fromJson(
        json['payment'] is Map<String, dynamic>
            ? json['payment'] as Map<String, dynamic>
            : {},
      ),
      gateway: json['gateway']?.toString() ?? 'stripe',
      mode: json['mode']?.toString() ?? 'mock',
      clientSecret: json['clientSecret']?.toString(),
      message: json['message']?.toString(),
    );
  }
}
