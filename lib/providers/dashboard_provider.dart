import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/dashboard_stats.dart';
import '../repositories/dashboard_repository.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository;

  DashboardStats? _stats;
  bool _isLoading = false;
  String? _error;

  DashboardProvider(this._repository);

  DashboardStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.getStats();
      _stats = DashboardStats.fromJson(data);
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to load dashboard';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }
}
