import '../../../categories/data/models/category_model.dart';
import 'provider_application_model.dart';

class ProviderProfileModel {
  const ProviderProfileModel({
    required this.id,
    required this.businessName,
    this.bio,
    this.experienceYears = 0,
    this.priceMin,
    this.priceMax,
    this.address,
    this.latitude,
    this.longitude,
    this.serviceRadius = 10,
    this.ratingAverage = 0,
    this.totalReviews = 0,
    this.completedJobs = 0,
    this.approvalStatus = 'PENDING',
    this.isFeatured = false,
    this.categories = const [],
  });

  final String id;
  final String businessName;
  final String? bio;
  final int experienceYears;
  final double? priceMin;
  final double? priceMax;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int serviceRadius;
  final double ratingAverage;
  final int totalReviews;
  final int completedJobs;
  final String approvalStatus;
  final bool isFeatured;
  final List<CategoryModel> categories;

  factory ProviderProfileModel.fromJson(Map<String, dynamic> json) {
    final categories = json['categories'];
    return ProviderProfileModel(
      id: json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? 'Provider profile',
      bio: json['bio']?.toString(),
      experienceYears: _toInt(json['experienceYears']),
      priceMin: _toDouble(json['priceMin']),
      priceMax: _toDouble(json['priceMax']),
      address: json['address']?.toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      serviceRadius: _toInt(json['serviceRadius'], fallback: 10),
      ratingAverage: _toDouble(json['ratingAverage']) ?? 0,
      totalReviews: _toInt(json['totalReviews']),
      completedJobs: _toInt(json['completedJobs']),
      approvalStatus: json['approvalStatus']?.toString() ??
          json['status']?.toString() ??
          'PENDING',
      isFeatured: json['isFeatured'] as bool? ?? false,
      categories: categories is List
          ? categories
              .whereType<Map>()
              .map((category) => CategoryModel.fromJson(
                    Map<String, dynamic>.from(category),
                  ))
              .toList()
          : const [],
    );
  }

  ProviderApplicationModel toApplicationModel() {
    return ProviderApplicationModel(
      businessName: businessName,
      bio: bio ?? '',
      experienceYears: experienceYears,
      priceMin: priceMin ?? 0,
      priceMax: priceMax ?? 0,
      address: address ?? '',
      latitude: latitude ?? 6.9271,
      longitude: longitude ?? 79.8612,
      serviceRadius: serviceRadius,
      categoryIds: categories.map((category) => category.id).toList(),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static double? _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
