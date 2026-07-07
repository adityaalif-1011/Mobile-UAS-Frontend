import '../core/api/api_client.dart';

class DashboardRepository {
  Future<Map<String, dynamic>> getStats() async {
    final response = await ApiClient.instance.get('/dashboard');
    return response.data as Map<String, dynamic>;
  }
}
