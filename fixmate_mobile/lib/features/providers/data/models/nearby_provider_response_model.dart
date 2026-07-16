import 'provider_model.dart';

class PaginationModel {
  const PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: _toInt(json['page'], fallback: 1),
      limit: _toInt(json['limit'], fallback: 10),
      total: _toInt(json['total']),
      totalPages: _toInt(json['totalPages']),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

class NearbyProviderResponseModel {
  const NearbyProviderResponseModel({
    required this.items,
    required this.pagination,
  });

  final List<ProviderModel> items;
  final PaginationModel pagination;

  factory NearbyProviderResponseModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return NearbyProviderResponseModel(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(ProviderModel.fromJson)
              .toList()
          : const [],
      pagination: PaginationModel.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
