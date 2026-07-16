import '../../data/models/nearby_provider_response_model.dart';
import '../../data/models/provider_model.dart';

abstract class ProviderRepository {
  Future<NearbyProviderResponseModel> fetchNearbyProviders({
    required double latitude,
    required double longitude,
    double radius,
    String? categoryId,
    double? minRating,
    double? priceMin,
    double? priceMax,
    int page,
    int limit,
  });

  Future<ProviderModel> fetchProviderDetails(String id);
}
