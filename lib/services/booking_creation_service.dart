import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:intl/intl.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class BookingCreationService {
  final String baseUrl = '${ApiConfig.baseUrl}/bookings';

  Future<String> createBooking(Bus bus, List<int> seatNumbers, String username, String token, String travelDate) async {
    final String bookingDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final double busPrice = double.tryParse(bus.price) ?? 0.0;
    final double totalPrice = busPrice * seatNumbers.length;

    // Ensure travel date is in correct format (YYYY-MM-DD)
    String formattedTravelDate = travelDate;
    if (formattedTravelDate.length > 10) {
      formattedTravelDate = formattedTravelDate.substring(0, 10);
    }

    debugPrint('Attempting to create booking for $username on bus ${bus.busNumber} for date $formattedTravelDate');

    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.post(
          Uri.parse(baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: json.encode({
            'busNumber': bus.busNumber,
            'busId': int.parse(bus.id),
            'route': bus.route,
            'bookingDate': bookingDate,
            'travelDate': formattedTravelDate,
            'numberOfSeats': seatNumbers.length,
            'totalPrice': totalPrice,
            'username': username,
            'seats': seatNumbers.join(','),
          }),
        ).timeout(const Duration(seconds: 45));

        debugPrint('Booking Response Status: ${response.statusCode}');

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseBody = json.decode(response.body);
          if (responseBody.containsKey('qrCodeData')) {
            return responseBody['qrCodeData'];
          } else {
            debugPrint('Warning: qrCodeData not found in response, using ID instead');
            return responseBody['id'].toString();
          }
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          debugPrint('Error creating booking: ${response.statusCode} - ${response.body}');
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      } catch (e) {
        retryCount++;
        debugPrint('Create booking attempt $retryCount failed: $e');
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    throw Exception('Failed to create booking after retries');
  }

  // Real-time Seat Lock Mechanism
  Future<bool> lockSeats(String busId, List<int> seatNumbers, String token, String travelDate) async {
    final String lockUrl = '${ApiConfig.baseUrl}/seats/lock';
    try {
      final response = await http.post(
        Uri.parse(lockUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'busId': busId,
          'seats': seatNumbers,
          'date': travelDate,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error locking seats: $e');
      return false;
    }
  }

  Future<bool> unlockSeats(String busId, List<int> seatNumbers, String token) async {
    final String unlockUrl = '${ApiConfig.baseUrl}/seats/unlock';
    try {
      final response = await http.post(
        Uri.parse(unlockUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'busId': busId,
          'seats': seatNumbers,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error unlocking seats: $e');
      return false;
    }
  }

  Future<List<int>> getLockedSeats(String busId, String travelDate) async {
    final String statusUrl = '${ApiConfig.baseUrl}/seats/status/$busId?date=$travelDate';
    try {
      final response = await http.get(Uri.parse(statusUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<int>();
      }
    } catch (e) {
      debugPrint('Error fetching locked seats: $e');
    }
    return [];
  }
}