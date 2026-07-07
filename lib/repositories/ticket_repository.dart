import 'package:dio/dio.dart';

import '../core/api/api_client.dart';

class TicketRepository {
  Future<List<dynamic>> getTickets({String? assignedToId}) async {
    final queryParams = <String, dynamic>{};
    if (assignedToId != null) {
      queryParams['assignedToId'] = assignedToId;
    }
    final response = await ApiClient.instance.get(
      '/tickets',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getTicketById(String id) async {
    final response = await ApiClient.instance.get('/tickets/$id');
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    required String priority,
    required String category,
  }) async {
    final response = await ApiClient.instance.post(
      '/tickets',
      data: {
        'title': title,
        'description': description,
        'priority': priority,
        'category': category,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateStatus({
    required String ticketId,
    required String status,
  }) async {
    final response = await ApiClient.instance.patch(
      '/tickets/$ticketId/status',
      data: {'status': status},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> assignTicket({
    required String ticketId,
    required String assignedToId,
  }) async {
    final response = await ApiClient.instance.patch(
      '/tickets/$ticketId/assign',
      data: {'assignedToId': assignedToId},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> addComment({
    required String ticketId,
    required String message,
  }) async {
    final response = await ApiClient.instance.post(
      '/tickets/$ticketId/comments',
      data: {'message': message},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> uploadAttachment({
    required String ticketId,
    required String filePath,
    String? fileName,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      ),
    });
    final response = await ApiClient.instance.post(
      '/tickets/$ticketId/attachments',
      data: formData,
    );
    return response.data as Map<String, dynamic>;
  }
}
