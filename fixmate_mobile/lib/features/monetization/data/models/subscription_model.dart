class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.planName,
    required this.amount,
    required this.status,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final String planName;
  final double amount;
  final String status;
  final DateTime startsAt;
  final DateTime endsAt;

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id']?.toString() ?? '',
      planName: json['planName']?.toString() ?? 'basic',
      amount: _toDouble(json['amount']),
      status: json['status']?.toString() ?? 'pending',
      startsAt: DateTime.tryParse(json['startsAt']?.toString() ?? '') ??
          DateTime.now(),
      endsAt:
          DateTime.tryParse(json['endsAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  static double _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
