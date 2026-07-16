class CreateBookingRequestModel {
  const CreateBookingRequestModel({
    required this.providerId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.scheduledDate,
    required this.scheduledTime,
    this.estimatedPrice,
    this.paymentMethod = 'cash',
  });

  final String providerId;
  final String categoryId;
  final String title;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime scheduledDate;
  final String scheduledTime;
  final double? estimatedPrice;
  final String paymentMethod;

  Map<String, dynamic> toJson() {
    return {
      'providerId': providerId,
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'scheduledDate': scheduledDate.toIso8601String(),
      'scheduledTime': scheduledTime,
      if (estimatedPrice != null) 'estimatedPrice': estimatedPrice,
      'paymentMethod': paymentMethod,
    };
  }
}
