import '../../../categories/data/models/category_model.dart';
import '../../../providers/data/models/provider_model.dart';

class BookingModel {
  const BookingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
    required this.paymentStatus,
    this.estimatedPrice,
    this.finalPrice,
    this.cancellationReason,
    this.customer,
    this.provider,
    this.category,
  });

  final String id;
  final String title;
  final String description;
  final String address;
  final DateTime scheduledDate;
  final String scheduledTime;
  final String status;
  final String paymentStatus;
  final double? estimatedPrice;
  final double? finalPrice;
  final String? cancellationReason;
  final BookingCustomerSummary? customer;
  final BookingProviderSummary? provider;
  final CategoryModel? category;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Service booking',
      description: json['description']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      scheduledDate:
          DateTime.tryParse(json['scheduledDate']?.toString() ?? '') ??
              DateTime.now(),
      scheduledTime: json['scheduledTime']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      paymentStatus: json['paymentStatus']?.toString() ?? 'pending',
      estimatedPrice: _toDouble(json['estimatedPrice']),
      finalPrice: _toDouble(json['finalPrice']),
      cancellationReason: json['cancellationReason']?.toString(),
      customer: json['customer'] is Map<String, dynamic>
          ? BookingCustomerSummary.fromJson(
              json['customer'] as Map<String, dynamic>,
            )
          : null,
      provider: json['provider'] is Map<String, dynamic>
          ? BookingProviderSummary.fromJson(
              json['provider'] as Map<String, dynamic>,
            )
          : null,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }

  bool get canCancel => status == 'pending' || status == 'accepted';

  static double? _toDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}

class BookingCustomerSummary {
  const BookingCustomerSummary({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.profileImage,
  });

  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? profileImage;

  factory BookingCustomerSummary.fromJson(Map<String, dynamic> json) {
    return BookingCustomerSummary(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? 'Customer',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      profileImage: json['profileImage']?.toString(),
    );
  }
}

class BookingProviderSummary {
  const BookingProviderSummary({
    required this.id,
    required this.businessName,
    this.user,
  });

  final String id;
  final String businessName;
  final ProviderUserModel? user;

  factory BookingProviderSummary.fromJson(Map<String, dynamic> json) {
    return BookingProviderSummary(
      id: json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? 'Provider',
      user: json['user'] is Map<String, dynamic>
          ? ProviderUserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}

class BookingListResponse {
  const BookingListResponse({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<BookingModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory BookingListResponse.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final pagination = json['pagination'] as Map<String, dynamic>? ?? {};
    return BookingListResponse(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(BookingModel.fromJson)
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
