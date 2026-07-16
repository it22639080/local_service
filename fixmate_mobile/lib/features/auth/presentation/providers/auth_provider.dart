import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/auth/session_state.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../notifications/data/datasources/firebase_notification_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    AuthRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<UserModel?>>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

class AuthController extends StateNotifier<AsyncValue<UserModel?>> {
  AuthController(this._repository) : super(const AsyncData(null));

  final AuthRepository _repository;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final auth = await _repository.login(email: email, password: password);
      await _persistSession(auth.user, auth.accessToken, auth.refreshToken);
      await FirebaseNotificationService.syncToken();
      SessionState.markActive();
      state = AsyncData(auth.user);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String role = 'CUSTOMER',
  }) async {
    state = const AsyncLoading();
    try {
      final auth = await _repository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
      await _persistSession(auth.user, auth.accessToken, auth.refreshToken);
      await FirebaseNotificationService.syncToken();
      SessionState.markActive();
      state = AsyncData(auth.user);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<void> loadMe() async {
    final token = await SecureStorageService.getAccessToken();
    if (token == null) {
      state = const AsyncData(null);
      return;
    }

    state = const AsyncLoading();
    try {
      final user = await _repository.me();
      state = AsyncData(user);
    } catch (error, stackTrace) {
      await SecureStorageService.clearTokens();
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // Local session cleanup still happens if the backend call fails.
    }
    await SecureStorageService.clearAll();
    await LocalStorageService.clearSessionState();
    SessionState.markExpired();
    state = const AsyncData(null);
  }

  Future<void> _persistSession(
    UserModel user,
    String accessToken,
    String refreshToken,
  ) async {
    await SecureStorageService.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await SecureStorageService.saveUserId(user.id);
    await SecureStorageService.saveUserRole(user.role);
    await LocalStorageService.setSelectedRole(user.role);
  }
}
