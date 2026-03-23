import '../network/api_client.dart';
import 'package:dio/dio.dart';

class AuthApiService {
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? username,
    String? phoneNumber,
  }) async {
    final response = await ApiClient.dio.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'username': username,
        'phoneNumber': phoneNumber,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> login({required String identifier, required String password}) async {
    final response = await ApiClient.dio.post('/auth/login-password', data: {'identifier': identifier, 'password': password});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> sendOtp(String phoneNumber) async {
    final response = await ApiClient.dio.post('/auth/send-otp', data: {'phoneNumber': phoneNumber});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> verifyOtp({required String phone, required String otp}) async {
    final response = await ApiClient.dio.post('/auth/verify-otp', data: {'phoneNumber': phone, 'otp': otp});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> registerPassword({
    required String username,
    required String password,
    String? phone,
    String? email,
    String? name,
  }) async {
    final response = await ApiClient.dio.post(
      '/auth/register-password',
      data: {
        'username': username,
        'password': password,
        'phone': phone,
        'email': email,
        'name': name,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> loginPassword({required String identifier, required String password}) async {
    final response = await ApiClient.dio.post('/auth/login-password', data: {'identifier': identifier, 'password': password});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> loginGoogle({required String idToken}) async {
    final response = await ApiClient.dio.post('/auth/google', data: {'idToken': idToken});
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> me(String token) async {
    final response = await ApiClient.dio.get(
      '/auth/me',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}
