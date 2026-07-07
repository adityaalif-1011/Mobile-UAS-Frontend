import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/notification.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository;

  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _error;

  NotificationProvider(this._repository);

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.getNotifications();
      _notifications = data
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to load notifications';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        final n = _notifications[index];
        _notifications[index] = AppNotification(
          id: n.id,
          userId: n.userId,
          type: n.type,
          title: n.title,
          message: n.message,
          read: true,
          createdAt: n.createdAt,
          ticket: n.ticket,
        );
        notifyListeners();
      }
    } on DioException {
      // Silently fail — mark as read is non-critical
    }
  }

  Future<void> markAllRead() async {
    try {
      await _repository.markAllRead();
      for (var i = 0; i < _notifications.length; i++) {
        final n = _notifications[i];
        _notifications[i] = AppNotification(
          id: n.id,
          userId: n.userId,
          type: n.type,
          title: n.title,
          message: n.message,
          read: true,
          createdAt: n.createdAt,
          ticket: n.ticket,
        );
      }
      notifyListeners();
    } on DioException {
      // Silently fail
    }
  }
}
