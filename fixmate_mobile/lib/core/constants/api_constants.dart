class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.8.197:3001/api',
  );

  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefreshToken = '/auth/refresh-token';
  static const String authLogout = '/auth/logout';
  static const String authMe = '/auth/me';

  static const String categories = '/categories';
  static const String nearbyProviders = '/providers/nearby';
  static const String providerApply = '/providers/apply';
  static const String bookings = '/bookings';
}
