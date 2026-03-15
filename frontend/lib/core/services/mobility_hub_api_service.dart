import 'package:dio/dio.dart';

import '../network/api_client.dart';

class MobilityHubApiService {
  Future<List<dynamic>> offers() async {
    final response = await ApiClient.dio.get('/promotions');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['offers'] ?? map['promotions'] ?? const []);
  }

  Future<List<dynamic>> ads() async {
    final response = await ApiClient.dio.get('/hub/ads');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['ads'] ?? const []);
  }

  Future<List<dynamic>> partners() async {
    final response = await ApiClient.dio.get('/hub/partners');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['partners'] ?? const []);
  }

  Future<List<dynamic>> hotels() async {
    final response = await ApiClient.dio.get('/hotels');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['hotels'] ?? const []);
  }

  Future<Map<String, dynamic>> profileStats(String token) async {
    final response = await ApiClient.dio.get(
      '/hub/profile/stats',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}
