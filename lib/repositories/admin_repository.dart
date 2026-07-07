import '../core/api/api_client.dart';

class AdminRepository {
  Future<List<dynamic>> getUsers() async {
    final response = await ApiClient.instance.get('/admin/users');
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> updateUserStatus({
    required String userId,
    required bool isActive,
  }) async {
    final response = await ApiClient.instance.patch(
      '/admin/users/$userId/status',
      data: {'isActive': isActive},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateUser({
    required String userId,
    String? name,
    String? email,
    String? role,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (role != null) data['role'] = role;
    final response = await ApiClient.instance.patch(
      '/admin/users/$userId',
      data: data,
    );
    return response.data as Map<String, dynamic>;
  }
}
