class ProviderApplicationModel {
  const ProviderApplicationModel({
    required this.businessName,
    required this.bio,
    required this.experienceYears,
    required this.priceMin,
    required this.priceMax,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.serviceRadius,
    required this.categoryIds,
  });

  final String businessName;
  final String bio;
  final int experienceYears;
  final double priceMin;
  final double priceMax;
  final String address;
  final double latitude;
  final double longitude;
  final int serviceRadius;
  final List<String> categoryIds;

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'bio': bio,
      'experienceYears': experienceYears,
      'priceMin': priceMin,
      'priceMax': priceMax,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'serviceRadius': serviceRadius,
      'categoryIds': categoryIds,
    };
  }
}
