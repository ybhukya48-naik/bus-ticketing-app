import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/user.dart'; // Assuming you have a User model

import 'package:bus_ticketing_app/services/api_config.dart';

class UserService {
  final String baseUrl = '${ApiConfig.baseUrl}/users';

  Future<User> fetchUserProfile(String token) async {
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/profile'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          return User.fromJson(json.decode(response.body));
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          throw Exception('Failed to load user profile');
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    throw Exception('Failed to fetch user profile after retries');
  }

  Future<User> updateUserProfile(String token, User user) async {
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.put(
          Uri.parse('$baseUrl/profile'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: json.encode(user.toJson()),
        ).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          return User.fromJson(json.decode(response.body));
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          throw Exception('Failed to update user profile');
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    throw Exception('Failed to update user profile after retries');
  }
}