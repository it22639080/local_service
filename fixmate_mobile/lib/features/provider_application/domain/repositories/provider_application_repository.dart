import '../../data/models/provider_application_model.dart';
import '../../data/models/provider_profile_model.dart';

abstract class ProviderApplicationRepository {
  Future<ProviderProfileModel> apply(ProviderApplicationModel request);

  Future<ProviderProfileModel> fetchProfile();

  Future<ProviderProfileModel> updateProfile(ProviderApplicationModel request);
}
