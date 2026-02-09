import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/booking.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class BookingService {
  final String baseUrl = '${ApiConfig.baseUrl}/bookings';

  Future<List<Booking>> fetchBookingHistory(String token) async {
    debugPrint('!!! Fetching Booking History from: $baseUrl !!!');
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(
          Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ).timeout(const Duration(seconds: 45));

        debugPrint('!!! Booking History Response Status: ${response.statusCode} !!!');
        debugPrint('!!! Booking History Response Body: ${response.body} !!!');

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          return jsonResponse.map((booking) => Booking.fromJson(booking)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          debugPrint('!!! Failed to load booking history. Status: ${response.statusCode} !!!');
          throw Exception('Failed to load booking history');
        }
      } catch (e) {
        retryCount++;
        debugPrint('Fetch booking history attempt $retryCount failed: $e');
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return [];
  }

  Future<bool> cancelBooking(int bookingId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$bookingId/cancel'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error cancelling booking: $e');
      return false;
    }
  }
}