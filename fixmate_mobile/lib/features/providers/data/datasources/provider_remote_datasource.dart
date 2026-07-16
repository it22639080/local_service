import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/nearby_provider_response_model.dart';
import '../models/provider_model.dart';

class ProviderRemoteDatasource {
  ProviderRemoteDatasource(this._client);

  final DioClient _client;

  Future<NearbyProviderResponseModel> fetchNearbyProviders({
    required double latitude,
    required double longitude,
    double radius = 10,
    String? categoryId,
    double? minRating,
    double? priceMin,
    double? priceMax,
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      ApiConstants.nearbyProviders,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
        'page': page,
        'limit': limit,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (minRating != null) 'minRating': minRating,
        if (priceMin != null) 'priceMin': priceMin,
        if (priceMax != null) 'priceMax': priceMax,
      },
    );
    return NearbyProviderResponseModel.fromJson(_unwrap(response.data));
  }

  Future<ProviderModel> fetchProviderDetails(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/providers/$id');
    return ProviderModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
