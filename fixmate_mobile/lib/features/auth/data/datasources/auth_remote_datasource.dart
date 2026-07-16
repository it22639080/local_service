import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/validators.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource(this._client);

  final DioClient _client;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      ApiConstants.authLogin,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthResponseModel.fromJson(_unwrap(response.data));
  }

  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      ApiConstants.authRegister,
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': Validators.normalizePhoneForApi(phone),
        'password': password,
        'role': role,
      },
    );
    return AuthResponseModel.fromJson(_unwrap(response.data));
  }

  Future<UserModel> me() async {
    final response = await _client.get<Map<String, dynamic>>(
      ApiConstants.authMe,
    );
    return UserModel.fromJson(_unwrap(response.data));
  }

  Future<void> logout() async {
    await _client.post<Map<String, dynamic>>(ApiConstants.authLogout);
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
