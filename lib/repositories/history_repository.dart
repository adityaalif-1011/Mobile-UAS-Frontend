import '../core/api/api_client.dart';

class HistoryRepository {
  Future<List<dynamic>> getHistory(String ticketId) async {
    final response = await ApiClient.instance.get('/tickets/$ticketId/history');
    return response.data as List<dynamic>;
  }
}
