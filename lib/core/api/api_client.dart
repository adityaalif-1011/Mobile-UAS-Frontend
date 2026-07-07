import 'package:dio/dio.dart';

import '../../config/constants.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient._();

  static late final Dio instance;

  static void init() {
    instance = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    instance.interceptors.add(AuthInterceptor());
  }
}
