import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/provider_application_remote_datasource.dart';
import '../../data/models/provider_application_model.dart';
import '../../data/models/provider_profile_model.dart';
import '../../data/repositories/provider_application_repository_impl.dart';
import '../../domain/repositories/provider_application_repository.dart';

final providerApplicationRepositoryProvider =
    Provider<ProviderApplicationRepository>((ref) {
  return ProviderApplicationRepositoryImpl(
    ProviderApplicationRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final providerProfileProvider = FutureProvider<ProviderProfileModel>((ref) {
  return ref.watch(providerApplicationRepositoryProvider).fetchProfile();
});

final providerApplicationActionProvider = StateNotifierProvider<
    ProviderApplicationActionController, AsyncValue<ProviderProfileModel?>>(
  (ref) => ProviderApplicationActionController(
    ref.watch(providerApplicationRepositoryProvider),
  ),
);

class ProviderApplicationActionController
    extends StateNotifier<AsyncValue<ProviderProfileModel?>> {
  ProviderApplicationActionController(this._repository)
      : super(const AsyncData(null));

  final ProviderApplicationRepository _repository;

  Future<ProviderProfileModel?> apply(ProviderApplicationModel request) async {
    state = const AsyncLoading();
    try {
      final profile = await _repository.apply(request);
      state = AsyncData(profile);
      return profile;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<ProviderProfileModel?> update(
    ProviderApplicationModel request,
  ) async {
    state = const AsyncLoading();
    try {
      final profile = await _repository.updateProfile(request);
      state = AsyncData(profile);
      return profile;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }
}
