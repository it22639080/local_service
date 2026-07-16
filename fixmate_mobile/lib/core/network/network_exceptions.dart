import 'package:dio/dio.dart';

enum NetworkExceptionType {
  timeout,
  noInternet,
  unauthorized,
  server,
  badRequest,
  cancelled,
  unknown,
}

class NetworkException implements Exception {
  const NetworkException({
    required this.type,
    required this.message,
    this.statusCode,
    this.details,
  });

  final NetworkExceptionType type;
  final String message;
  final int? statusCode;
  final Object? details;

  factory NetworkException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          type: NetworkExceptionType.timeout,
          message: 'Connection timed out. Please try again.',
        );
      case DioExceptionType.badResponse:
        return NetworkException.fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );
      case DioExceptionType.cancel:
        return const NetworkException(
          type: NetworkExceptionType.cancelled,
          message: 'Request was cancelled.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          type: NetworkExceptionType.noInternet,
          message:
              'Cannot reach FixMate server. Check backend URL and network.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException(
          type: NetworkExceptionType.unknown,
          message: 'Something went wrong.',
        );
    }
  }

  factory NetworkException.fromStatusCode(int? statusCode, Object? data) {
    if (statusCode == 400) {
      return NetworkException(
        type: NetworkExceptionType.badRequest,
        message: _messageFromResponse(data, fallback: 'Bad request.'),
        statusCode: statusCode,
        details: data,
      );
    }
    if (statusCode == 401) {
      return NetworkException(
        type: NetworkExceptionType.unauthorized,
        message: _messageFromResponse(data, fallback: 'Please sign in again.'),
        statusCode: statusCode,
        details: data,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return NetworkException(
        type: NetworkExceptionType.server,
        message: _messageFromResponse(data, fallback: 'Server error.'),
        statusCode: statusCode,
        details: data,
      );
    }
    return NetworkException(
      type: NetworkExceptionType.unknown,
      message: _messageFromResponse(data, fallback: 'Something went wrong.'),
      statusCode: statusCode,
      details: data,
    );
  }

  static String _messageFromResponse(
    Object? data, {
    required String fallback,
  }) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is List && message.isNotEmpty) {
        return message.first.toString();
      }
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return fallback;
  }

  @override
  String toString() => message;
}
