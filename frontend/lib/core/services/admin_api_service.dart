import 'package:dio/dio.dart';

import '../network/api_client.dart';

class AdminApiService {
  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final response = await ApiClient.dio.post('/admin/login', data: {'email': email, 'password': password});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> dashboard(String token) async {
    final response = await ApiClient.dio.get(
      '/admin/dashboard',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> bookings(String token) async {
    final response = await ApiClient.dio.get(
      '/admin/bookings',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['bookings'] ?? []);
  }
}
