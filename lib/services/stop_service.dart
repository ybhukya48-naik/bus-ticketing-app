import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/bus_stop.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class StopService {
  static final String baseUrl = '${ApiConfig.baseUrl}/stops';

  Future<List<BusStop>> fetchStops() async {
    debugPrint('Fetching all stops from: $baseUrl');
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          debugPrint('Successfully fetched ${jsonResponse.length} stops');
          return jsonResponse.map((stop) => BusStop.fromJson(stop)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          debugPrint('Failed to load stops. Status: ${response.statusCode}');
          throw Exception('Failed to load stops');
        }
      } catch (e) {
        retryCount++;
        debugPrint('Fetch stops attempt $retryCount failed: $e');
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return [];
  }

  Future<List<BusStop>> fetchStopsByIds(String ids) async {
    if (ids.isEmpty) return [];
    
    // Check for mock IDs
    final mockIds = ids.split(',');
    if (mockIds.any((id) => int.tryParse(id) != null && int.parse(id) >= 100)) {
      return _getMockStops(ids);
    }

    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(Uri.parse('$baseUrl/batch?ids=$ids')).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          return jsonResponse.map((stop) => BusStop.fromJson(stop)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          throw Exception('Failed to load stops by IDs');
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return [];
  }

  List<BusStop> _getMockStops(String ids) {
    final List<BusStop> mockStops = [
      // Telangana Stops
      BusStop(id: 101, stopName: 'Hyderabad MGBS', latitude: 17.3730, longitude: 78.4870),
      BusStop(id: 102, stopName: 'Jangaon', latitude: 17.7200, longitude: 79.1600),
      BusStop(id: 103, stopName: 'Warangal Hanamkonda', latitude: 18.0000, longitude: 79.5800),
      BusStop(id: 104, stopName: 'Secunderabad JBS', latitude: 17.4500, longitude: 78.5000),
      BusStop(id: 105, stopName: 'Kamareddy', latitude: 18.3200, longitude: 78.3400),
      BusStop(id: 106, stopName: 'Nizamabad Main', latitude: 18.6700, longitude: 78.1000),
      BusStop(id: 107, stopName: 'Suryapet', latitude: 17.1400, longitude: 79.6200),
      BusStop(id: 108, stopName: 'Wyra', latitude: 17.2000, longitude: 80.3500),
      BusStop(id: 109, stopName: 'Khammam New Stand', latitude: 17.2400, longitude: 80.1400),
      // Andhra Pradesh Stops
      BusStop(id: 201, stopName: 'Vijayawada PNBS', latitude: 16.5000, longitude: 80.6400),
      BusStop(id: 202, stopName: 'Rajahmundry', latitude: 17.0000, longitude: 81.7800),
      BusStop(id: 203, stopName: 'Visakhapatnam RTC Complex', latitude: 17.7200, longitude: 83.3000),
      BusStop(id: 204, stopName: 'Tirupati Central', latitude: 13.6200, longitude: 79.4100),
      BusStop(id: 205, stopName: 'Chittoor', latitude: 13.2100, longitude: 79.1000),
      BusStop(id: 206, stopName: 'Bangalore Majestic', latitude: 12.9700, longitude: 77.5700),
      BusStop(id: 207, stopName: 'Kakinada Main', latitude: 16.9800, longitude: 82.2400),
      BusStop(id: 208, stopName: 'Eluru', latitude: 16.7100, longitude: 81.1000),
      BusStop(id: 209, stopName: 'Hyderabad LB Nagar', latitude: 17.3400, longitude: 78.5400),
    ];

    final idList = ids.split(',').map((id) => int.tryParse(id)).where((id) => id != null).toList();
    return mockStops.where((stop) => idList.contains(stop.id)).toList();
  }

  Future<List<BusStop>> searchStops(String query) async {
    if (query.trim().length < 2) return [];
    
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(Uri.parse('$baseUrl/search?query=$query')).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          return jsonResponse.map((stop) => BusStop.fromJson(stop)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          throw Exception('Failed to search stops');
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return [];
  }
}
