import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final AuthRemoteDatasource _datasource;

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) =>
      _datasource.login(email: email, password: password);

  @override
  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) =>
      _datasource.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

  @override
  Future<UserModel> me() => _datasource.me();

  @override
  Future<void> logout() => _datasource.logout();
}
