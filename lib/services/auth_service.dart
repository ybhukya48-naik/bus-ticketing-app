import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class AuthService {
  final String baseUrl = '${ApiConfig.baseUrl}/auth'; // Updated for central config

  Future<void> warmup() async {
    try {
      // Waking up the server AND database via the new warmup endpoint
      final warmupUrl = '$baseUrl/warmup';
      debugPrint('Sending warmup request to: $warmupUrl');
      await http.get(Uri.parse(warmupUrl)).timeout(const Duration(seconds: 90));
      debugPrint('Warmup successful');
    } catch (e) {
      debugPrint('Warmup trigger sent (it might still be waking up): $e');
    }
  }

  Future<bool> isServerReady() async {
    try {
      final warmupUrl = '$baseUrl/warmup';
      final response = await http.get(Uri.parse(warmupUrl)).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    int retryCount = 0;
    const int maxRetries = 3;

    while (retryCount < maxRetries) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/login'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'username': username, 'password': password}),
        ).timeout(const Duration(seconds: 45)); // Shorter timeout for each attempt

        debugPrint('Login response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseBody = json.decode(response.body);
          final String token = responseBody['token'];
          final String username = responseBody['username'];
          await _saveAuthData(token, username);
          return true;
        } else if (response.statusCode >= 500) {
          // Server error, maybe waking up
          throw Exception('Server error: ${response.statusCode}');
        } else {
          // Client error (401, 400 etc), don't retry
          return false;
        }
      } catch (e) {
        retryCount++;
        debugPrint('Login attempt $retryCount failed: $e');
        
        if (retryCount >= maxRetries) {
          rethrow; // Pass error to UI
        }
        // Wait a bit before retrying, server might be waking up
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return false;
  }

  Future<void> logout() async {
    await _removeAuthData();
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  Future<void> _saveAuthData(String token, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
    await prefs.setString('username', username);
  }

  Future<void> _removeAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('username');
  }

  Future<String?> register(String name, String email, String password) async {
    int retryCount = 0;
    const int maxRetries = 3;
    
    while (retryCount < maxRetries) {
      try {
        debugPrint('Registration attempt ${retryCount + 1} for: $email');
        final response = await http.post(
          Uri.parse('$baseUrl/register'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'username': name, // Using name as username as per current implementation
            'email': email,
            'password': password
          }),
        ).timeout(const Duration(seconds: 45)); // Reduced per-attempt timeout for quicker retries

        debugPrint('Registration response status: ${response.statusCode}');
        debugPrint('Registration response body: ${response.body}');

        if (response.statusCode == 201 || response.statusCode == 200) {
          return null;
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          try {
            final errorData = json.decode(response.body);
            return errorData['message'] ?? 'Registration failed (Status: ${response.statusCode})';
          } catch (e) {
            // If not JSON, return the body itself if it looks like a message
            if (response.body.isNotEmpty && response.body.length < 100) {
              return response.body;
            }
            return 'Registration failed with status: ${response.statusCode}';
          }
        }
      } catch (e) {
        retryCount++;
        debugPrint('Registration attempt $retryCount failed: $e');
        
        if (retryCount >= maxRetries) {
          if (e.toString().contains('TimeoutException')) {
            return 'The server is taking too long to wake up. Please try again in a moment.';
          }
          return 'Connection error: ${e.toString().split(':').last.trim()}';
        }
        // Wait before retrying
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return 'Registration failed after multiple attempts';
  }
}
