import '../network/api_client.dart';

class BusApiService {
  Future<List<dynamic>> search({required String source, required String destination, required String journeyDate}) async {
    final response = await ApiClient.dio.get(
      '/buses/search',
      queryParameters: {'source': source, 'destination': destination, 'journeyDate': journeyDate},
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['buses'] ?? []);
  }

  Future<Map<String, dynamic>> busDetails(String id) async {
    final response = await ApiClient.dio.get('/buses/$id');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> seats(String id) async {
    final response = await ApiClient.dio.get('/buses/$id/seats');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> boardingPoints(String id) async {
    final response = await ApiClient.dio.get('/buses/$id/boarding');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> searchableStops() async {
    final response = await ApiClient.dio.get('/buses/cities');
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['stops'] ?? []);
  }
}
