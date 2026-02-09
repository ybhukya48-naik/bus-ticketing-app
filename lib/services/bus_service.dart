import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/bus.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class BusService {
  static final String baseUrl = '${ApiConfig.baseUrl}/buses';

  Future<List<Bus>> fetchBuses({String? city, String? origin, String? destination}) async {
    // Check for specific state queries and provide mock data if needed
    if ((origin?.toLowerCase() == 'telangana' || destination?.toLowerCase() == 'telangana') ||
        (origin?.toLowerCase() == 'andhra pradesh' || destination?.toLowerCase() == 'andhra pradesh')) {
      return _getMockStateBuses(origin, destination);
    }

    var queryParams = <String, String>{};
    if (city != null) queryParams['city'] = city;
    if (origin != null) queryParams['origin'] = origin;
    if (destination != null) queryParams['destination'] = destination;

    final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
    debugPrint('Fetching buses from: $uri');
    
    int retryCount = 0;
    const int maxRetries = 3;

    while (retryCount < maxRetries) {
      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          debugPrint('Successfully fetched ${jsonResponse.length} buses');
          return jsonResponse.map((bus) => Bus.fromJson(bus)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          debugPrint('Failed to load buses. Status: ${response.statusCode}');
          throw Exception('Failed to load buses');
        }
      } catch (e) {
        retryCount++;
        debugPrint('Fetch buses attempt $retryCount failed: $e');
        
        if (retryCount >= maxRetries) {
          rethrow;
        }
        // Wait exponentially before retrying
        await Future.delayed(Duration(seconds: 5 * retryCount));
      }
    }
    return [];
  }

  List<Bus> _getMockStateBuses(String? origin, String? destination) {
    final List<Bus> mockBuses = [
      // Telangana Buses
      Bus(
        id: 'ts-001',
        busNumber: 'TS 09 UA 1234',
        route: 'Hyderabad to Warangal',
        capacity: 40,
        availableSeats: 15,
        currentLocation: 'Uppal, Hyderabad',
        rating: 4.5,
        price: '450',
        busType: 'TSRTC Super Luxury',
        routeStopsOrder: '101,102,103',
        amenities: ['AC', 'Charging'],
      ),
      Bus(
        id: 'ts-002',
        busNumber: 'TS 11 UB 5678',
        route: 'Hyderabad to Nizamabad',
        capacity: 36,
        availableSeats: 8,
        currentLocation: 'JBS, Secunderabad',
        rating: 4.2,
        price: '380',
        busType: 'TSRTC Rajadhani AC',
        routeStopsOrder: '104,105,106',
        amenities: ['AC', 'WiFi', 'Water'],
      ),
      Bus(
        id: 'ts-003',
        busNumber: 'TS 07 UC 9012',
        route: 'Hyderabad to Khammam',
        capacity: 45,
        availableSeats: 22,
        currentLocation: 'MGBS, Hyderabad',
        rating: 4.0,
        price: '420',
        busType: 'TSRTC Garuda',
        routeStopsOrder: '107,108,109',
        amenities: ['AC', 'Charging', 'Blankets'],
      ),
      // Andhra Pradesh Buses
      Bus(
        id: 'ap-001',
        busNumber: 'AP 16 TZ 4321',
        route: 'Vijayawada to Visakhapatnam',
        capacity: 40,
        availableSeats: 12,
        currentLocation: 'Benz Circle, Vijayawada',
        rating: 4.7,
        price: '750',
        busType: 'APSRTC Amaravati AC',
        routeStopsOrder: '201,202,203',
        amenities: ['AC', 'WiFi', 'Charging', 'Water'],
      ),
      Bus(
        id: 'ap-002',
        busNumber: 'AP 26 TY 8765',
        route: 'Tirupati to Bangalore',
        capacity: 36,
        availableSeats: 5,
        currentLocation: 'Alipiri, Tirupati',
        rating: 4.4,
        price: '650',
        busType: 'APSRTC Garuda Plus',
        routeStopsOrder: '204,205,206',
        amenities: ['AC', 'Charging', 'Reading Light'],
      ),
      Bus(
        id: 'ap-003',
        busNumber: 'AP 05 TX 1098',
        route: 'Kakinada to Hyderabad',
        capacity: 42,
        availableSeats: 18,
        currentLocation: 'Kakinada Main',
        rating: 4.1,
        price: '850',
        busType: 'APSRTC Indra AC',
        routeStopsOrder: '207,208,209',
        amenities: ['AC', 'Charging', 'Water'],
      ),
    ];

    if (origin?.toLowerCase() == 'telangana' || destination?.toLowerCase() == 'telangana') {
      return mockBuses.where((b) => b.id.startsWith('ts-')).toList();
    }
    if (origin?.toLowerCase() == 'andhra pradesh' || destination?.toLowerCase() == 'andhra pradesh') {
      return mockBuses.where((b) => b.id.startsWith('ap-')).toList();
    }
    return mockBuses;
  }

  Future<Bus> fetchBusById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Bus.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load bus with ID: $id');
    }
  }
}
