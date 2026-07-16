import '../constants/api_constants.dart';
import 'environment.dart';

class AppConfig {
  AppConfig._();

  static const Environment environment = Environment.development;

  static const String appName = 'FixMate';
  static const String apiBaseUrl = ApiConstants.baseUrl;

  static const int connectTimeoutSeconds = 20;
  static const int receiveTimeoutSeconds = 20;

  static bool get isProduction => environment == Environment.production;
}
