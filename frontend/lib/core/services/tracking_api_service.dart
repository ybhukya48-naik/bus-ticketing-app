import '../network/api_client.dart';

class TrackingApiService {
  Future<List<dynamic>> liveByCity(String city) async {
    final response = await ApiClient.dio.get('/tracking/live', queryParameters: {'city': city});
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['live'] ?? []);
  }

  Future<Map<String, dynamic>> busTracking(String busId) async {
    final response = await ApiClient.dio.get('/tracking/$busId');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> stops(String busId) async {
    final response = await ApiClient.dio.get('/tracking/$busId/stops');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['stops'] ?? []);
  }

  Future<Map<String, dynamic>> route(String busId) async {
    final response = await ApiClient.dio.get('/tracking/bus/$busId/route');
    return Map<String, dynamic>.from(response.data as Map);
  }
}
