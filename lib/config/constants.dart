import 'dart:io' show Platform;

class AppConstants {
  AppConstants._();

  static const String appName = 'Helpdesk';
  static String get apiBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static const String tokenKey = 'access_token';
  static const String userKey = 'cached_user';
}
