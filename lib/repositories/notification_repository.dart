import '../core/api/api_client.dart';

class NotificationRepository {
  Future<List<dynamic>> getNotifications() async {
    final response = await ApiClient.instance.get('/notifications');
    return response.data as List<dynamic>;
  }

  Future<void> markAsRead(String id) async {
    await ApiClient.instance.patch('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await ApiClient.instance.patch('/notifications/read-all');
  }
}
