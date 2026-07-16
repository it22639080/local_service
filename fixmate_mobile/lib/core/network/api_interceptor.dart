import 'package:dio/dio.dart';

import '../auth/session_state.dart';
import '../constants/api_constants.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';

class ApiInterceptor extends Interceptor {
  const ApiInterceptor();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final refreshed = await _refreshAccessToken(err.requestOptions);
      if (refreshed != null) {
        try {
          final retryOptions = err.requestOptions;
          retryOptions.headers['Authorization'] = 'Bearer $refreshed';
          final response = await Dio().fetch<dynamic>(retryOptions);
          handler.resolve(response);
          return;
        } catch (_) {
          await _clearExpiredSession();
        }
      } else {
        await _clearExpiredSession();
      }
    }
    handler.next(err);
  }

  Future<String?> _refreshAccessToken(RequestOptions failedRequest) async {
    if (_isAuthRequest(failedRequest.path)) return null;

    final refreshToken = await SecureStorageService.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: failedRequest.baseUrl.isNotEmpty
              ? failedRequest.baseUrl
              : ApiConstants.baseUrl,
          connectTimeout: failedRequest.connectTimeout,
          receiveTimeout: failedRequest.receiveTimeout,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.authRefreshToken,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data?['data'];
      final tokens = data is Map<String, dynamic>
          ? data['tokens'] as Map<String, dynamic>?
          : null;
      final accessToken = tokens?['accessToken']?.toString();
      final nextRefreshToken = tokens?['refreshToken']?.toString();

      if (accessToken == null || accessToken.isEmpty) return null;

      await SecureStorageService.saveAccessToken(accessToken);
      if (nextRefreshToken != null && nextRefreshToken.isNotEmpty) {
        await SecureStorageService.saveRefreshToken(nextRefreshToken);
      }
      return accessToken;
    } catch (_) {
      return null;
    }
  }

  bool _isAuthRequest(String path) {
    return path.contains(ApiConstants.authLogin) ||
        path.contains(ApiConstants.authRegister) ||
        path.contains(ApiConstants.authRefreshToken);
  }

  Future<void> _clearExpiredSession() async {
    await SecureStorageService.clearAll();
    await LocalStorageService.clearSessionState();
    SessionState.markExpired();
  }
}
