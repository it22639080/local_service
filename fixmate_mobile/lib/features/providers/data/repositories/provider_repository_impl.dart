import '../../domain/repositories/provider_repository.dart';
import '../datasources/provider_remote_datasource.dart';
import '../models/nearby_provider_response_model.dart';
import '../models/provider_model.dart';

class ProviderRepositoryImpl implements ProviderRepository {
  ProviderRepositoryImpl(this._datasource);

  final ProviderRemoteDatasource _datasource;

  @override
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
  }) =>
      _datasource.fetchNearbyProviders(
        latitude: latitude,
        longitude: longitude,
        radius: radius,
        categoryId: categoryId,
        minRating: minRating,
        priceMin: priceMin,
        priceMax: priceMax,
        page: page,
        limit: limit,
      );

  @override
  Future<ProviderModel> fetchProviderDetails(String id) =>
      _datasource.fetchProviderDetails(id);
}
