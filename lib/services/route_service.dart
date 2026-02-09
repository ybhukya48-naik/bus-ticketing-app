import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/route_model.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class RouteService {
  static final String baseUrl = '${ApiConfig.baseUrl}/routes';

  Future<List<BusRoute>> fetchRoutes() async {
    int retryCount = 0;
    const int maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        final response = await http.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          return jsonResponse.map((route) => BusRoute.fromJson(route)).toList();
        } else if (response.statusCode >= 500) {
          throw Exception('Server error: ${response.statusCode}');
        } else {
          throw Exception('Failed to load routes');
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
