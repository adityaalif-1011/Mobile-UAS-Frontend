import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/storage/local_storage.dart';
import '../models/auth_tokens.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authRepository);

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authRepository.login(
        email: email,
        password: password,
      );
      final tokens = AuthTokens.fromJson(data);
      await LocalStorage.saveToken(tokens.accessToken);
      final userData = data['user'] as Map<String, dynamic>?;
      if (userData != null) {
        _currentUser = User.fromJson(userData);
      }
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ?? 'Login failed';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.register(
        name: name,
        email: email,
        password: password,
      );
    } on DioException catch (e) {
      _error =
          e.response?.data?['message'] as String? ?? 'Registration failed';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepository.logout();
    await LocalStorage.clearAll();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final token = LocalStorage.getToken();
    if (token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final data = await _authRepository.getProfile();
      _currentUser = User.fromJson(data);
    } on DioException {
      await LocalStorage.clearAll();
    } catch (_) {
      await LocalStorage.clearAll();
    }

    _isLoading = false;
    notifyListeners();
  }
}
