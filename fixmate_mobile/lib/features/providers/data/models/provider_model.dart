import '../../../categories/data/models/category_model.dart';

class ProviderUserModel {
  const ProviderUserModel({
    this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.profileImage,
  });

  final String? id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? profileImage;

  factory ProviderUserModel.fromJson(Map<String, dynamic> json) {
    return ProviderUserModel(
      id: json['id']?.toString(),
      fullName: json['fullName']?.toString() ?? 'Service Provider',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      profileImage: json['profileImage']?.toString(),
    );
  }
}

class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.businessName,
    this.bio,
    this.experienceYears = 0,
    this.priceMin,
    this.priceMax,
    this.address,
    this.latitude,
    this.longitude,
    this.serviceRadius,
    this.ratingAverage = 0,
    this.totalReviews = 0,
    this.completedJobs = 0,
    this.distanceKm,
    this.approvalStatus,
    this.isFeatured = false,
    this.categories = const [],
    this.user,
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
  final int? serviceRadius;
  final double ratingAverage;
  final int totalReviews;
  final int completedJobs;
  final double? distanceKm;
  final String? approvalStatus;
  final bool isFeatured;
  final List<CategoryModel> categories;
  final ProviderUserModel? user;

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    final categories = json['categories'];
    return ProviderModel(
      id: json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? 'Provider',
      bio: json['bio']?.toString(),
      experienceYears: _toInt(json['experienceYears']),
      priceMin: _toDouble(json['priceMin']),
      priceMax: _toDouble(json['priceMax']),
      address: json['address']?.toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      serviceRadius: _toIntOrNull(json['serviceRadius']),
      ratingAverage: _toDouble(json['ratingAverage']) ?? 0,
      totalReviews: _toInt(json['totalReviews']),
      completedJobs: _toInt(json['completedJobs']),
      distanceKm: _toDouble(json['distanceKm']),
      approvalStatus: json['approvalStatus']?.toString(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      categories: categories is List
          ? categories
              .whereType<Map>()
              .map((category) => CategoryModel.fromJson(
                    Map<String, dynamic>.from(category),
                  ))
              .toList()
          : const [],
      user: json['user'] is Map<String, dynamic>
          ? ProviderUserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  String get categoryNames {
    if (categories.isEmpty) return 'General service';
    return categories.map((category) => category.name).join(', ');
  }

  String get priceRangeText {
    if (priceMin == null && priceMax == null) return 'Price on request';
    if (priceMin != null && priceMax != null) {
      return 'LKR ${priceMin!.round()} - ${priceMax!.round()}';
    }
    if (priceMin != null) return 'From LKR ${priceMin!.round()}';
    return 'Up to LKR ${priceMax!.round()}';
  }

  static int _toInt(Object? value) => _toIntOrNull(value) ?? 0;

  static int? _toIntOrNull(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static double? _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
