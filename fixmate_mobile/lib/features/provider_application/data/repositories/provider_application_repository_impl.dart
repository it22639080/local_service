import '../../domain/repositories/provider_application_repository.dart';
import '../datasources/provider_application_remote_datasource.dart';
import '../models/provider_application_model.dart';
import '../models/provider_profile_model.dart';

class ProviderApplicationRepositoryImpl
    implements ProviderApplicationRepository {
  ProviderApplicationRepositoryImpl(this._datasource);

  final ProviderApplicationRemoteDatasource _datasource;

  @override
  Future<ProviderProfileModel> apply(ProviderApplicationModel request) =>
      _datasource.apply(request);

  @override
  Future<ProviderProfileModel> fetchProfile() => _datasource.fetchProfile();

  @override
  Future<ProviderProfileModel> updateProfile(
          ProviderApplicationModel request) =>
      _datasource.updateProfile(request);
}
