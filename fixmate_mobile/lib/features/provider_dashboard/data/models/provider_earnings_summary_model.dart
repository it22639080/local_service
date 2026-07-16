import '../../../payments/data/models/payment_model.dart';

class ProviderEarningsSummaryModel {
  const ProviderEarningsSummaryModel({
    required this.totalEarnings,
    required this.thisMonthEarnings,
    required this.pendingPayout,
    required this.platformCommissionTotal,
    required this.completedJobs,
    required this.paidJobs,
    required this.cashJobs,
    required this.onlineJobs,
    required this.recentPayments,
  });

  final double totalEarnings;
  final double thisMonthEarnings;
  final double pendingPayout;
  final double platformCommissionTotal;
  final int completedJobs;
  final int paidJobs;
  final int cashJobs;
  final int onlineJobs;
  final List<PaymentModel> recentPayments;

  factory ProviderEarningsSummaryModel.fromJson(Map<String, dynamic> json) {
    final recentPayments = json['recentPayments'];
    return ProviderEarningsSummaryModel(
      totalEarnings: _toDouble(json['totalEarnings']),
      thisMonthEarnings: _toDouble(json['thisMonthEarnings']),
      pendingPayout: _toDouble(json['pendingPayout']),
      platformCommissionTotal: _toDouble(json['platformCommissionTotal']),
      completedJobs: _toInt(json['completedJobs']),
      paidJobs: _toInt(json['paidJobs']),
      cashJobs: _toInt(json['cashJobs']),
      onlineJobs: _toInt(json['onlineJobs']),
      recentPayments: recentPayments is List
          ? recentPayments
              .whereType<Map<String, dynamic>>()
              .map(PaymentModel.fromJson)
              .toList()
          : const [],
    );
  }

  static double _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
