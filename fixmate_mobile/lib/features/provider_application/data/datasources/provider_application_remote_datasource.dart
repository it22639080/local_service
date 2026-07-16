import '../../../../core/network/dio_client.dart';
import '../models/provider_application_model.dart';
import '../models/provider_profile_model.dart';

class ProviderApplicationRemoteDatasource {
  ProviderApplicationRemoteDatasource(this._client);

  final DioClient _client;

  Future<ProviderProfileModel> apply(ProviderApplicationModel request) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/providers/apply',
      data: request.toJson(),
    );
    return ProviderProfileModel.fromJson(_unwrap(response.data));
  }

  Future<ProviderProfileModel> fetchProfile() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/providers/profile',
    );
    return ProviderProfileModel.fromJson(_unwrap(response.data));
  }

  Future<ProviderProfileModel> updateProfile(
    ProviderApplicationModel request,
  ) async {
    final response = await _client.put<Map<String, dynamic>>(
      '/providers/profile',
      data: request.toJson(),
    );
    return ProviderProfileModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
