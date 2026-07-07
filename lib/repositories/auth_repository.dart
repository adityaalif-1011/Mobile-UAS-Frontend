import 'package:dio/dio.dart';

import '../core/api/api_client.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.instance.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.instance.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> logout() async {
    try {
      await ApiClient.instance.post('/auth/logout');
    } on DioException {
      // Ignore logout errors
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await ApiClient.instance.get('/auth/me');
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await ApiClient.instance.post(
      '/auth/forgot-password',
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }
}
