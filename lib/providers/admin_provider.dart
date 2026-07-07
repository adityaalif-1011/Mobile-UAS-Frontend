import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../repositories/admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepository _repository;

  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  AdminProvider(this._repository);

  List<User> get users => _users;
  List<User> get helpdeskUsers => _users.where((u) => u.role == 'HELPDESK').toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.getUsers();
      _users = data
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to load users';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> toggleActive(String userId, bool isActive) async {
    try {
      final data = await _repository.updateUserStatus(
        userId: userId,
        isActive: isActive,
      );
      final updated = User.fromJson(data);
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        _users[index] = updated;
        notifyListeners();
      }
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ?? 'Failed to update user';
      return false;
    } catch (_) {
      _error = 'An unexpected error occurred';
      return false;
    }
  }

  Future<bool> updateRole(String userId, String role) async {
    try {
      final data = await _repository.updateUser(
        userId: userId,
        role: role,
      );
      final updated = User.fromJson(data);
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        _users[index] = updated;
        notifyListeners();
      }
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ?? 'Failed to update user';
      return false;
    } catch (_) {
      _error = 'An unexpected error occurred';
      return false;
    }
  }
}
