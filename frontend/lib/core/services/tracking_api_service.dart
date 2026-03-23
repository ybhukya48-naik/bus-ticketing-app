import '../network/api_client.dart';
import 'package:dio/dio.dart';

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

  Future<Map<String, dynamic>> triggerSos({
    required String token,
    String? scheduleId,
    String? busId,
    double? latitude,
    double? longitude,
    String? message,
    String severity = 'high',
  }) async {
    final response = await ApiClient.dio.post(
      '/emergency/sos',
      data: {
        if (scheduleId != null) 'scheduleId': scheduleId,
        if (busId != null) 'busId': busId,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (message != null && message.isNotEmpty) 'message': message,
        'severity': severity,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}
