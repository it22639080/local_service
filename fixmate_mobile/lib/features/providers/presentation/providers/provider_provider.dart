import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/provider_remote_datasource.dart';
import '../../data/models/nearby_provider_response_model.dart';
import '../../data/models/provider_model.dart';
import '../../data/repositories/provider_repository_impl.dart';
import '../../domain/repositories/provider_repository.dart';

const double sampleLatitude = 6.9271;
const double sampleLongitude = 79.8612;

class ProviderFilters {
  const ProviderFilters({
    this.radius = 10,
    this.categoryId,
    this.minRating,
    this.priceMin,
    this.priceMax,
  });

  final double radius;
  final String? categoryId;
  final double? minRating;
  final double? priceMin;
  final double? priceMax;

  ProviderFilters copyWith({
    double? radius,
    String? categoryId,
    bool clearCategory = false,
    double? minRating,
    bool clearRating = false,
    double? priceMin,
    double? priceMax,
    bool clearPrice = false,
  }) {
    return ProviderFilters(
      radius: radius ?? this.radius,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      minRating: clearRating ? null : minRating ?? this.minRating,
      priceMin: clearPrice ? null : priceMin ?? this.priceMin,
      priceMax: clearPrice ? null : priceMax ?? this.priceMax,
    );
  }
}

final providerRepositoryProvider = Provider<ProviderRepository>((ref) {
  return ProviderRepositoryImpl(
    ProviderRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final providerFiltersProvider = StateProvider<ProviderFilters>((ref) {
  return const ProviderFilters();
});

final nearbyProvidersProvider =
    FutureProvider.family<NearbyProviderResponseModel, ProviderFilters>(
  (ref, filters) {
    return ref.watch(providerRepositoryProvider).fetchNearbyProviders(
          latitude: sampleLatitude,
          longitude: sampleLongitude,
          radius: filters.radius,
          categoryId: filters.categoryId,
          minRating: filters.minRating,
          priceMin: filters.priceMin,
          priceMax: filters.priceMax,
        );
  },
);

final providerDetailsProvider =
    FutureProvider.family<ProviderModel, String>((ref, id) {
  return ref.watch(providerRepositoryProvider).fetchProviderDetails(id);
});
