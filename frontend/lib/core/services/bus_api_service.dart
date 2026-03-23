import '../network/api_client.dart';
import 'local_bus_data_service.dart';

class BusApiService {
  final _local = LocalBusDataService();

  Future<List<Map<String, String>>> routeSuggestions() {
    return _local.availableRouteSuggestions();
  }

  Future<List<dynamic>> search(
      {required String source,
      required String destination,
      required String journeyDate,
      String? serviceType}) async {
    try {
      final response = await ApiClient.dio.get(
        '/search-buses',
        queryParameters: {
          'source': source,
          'destination': destination,
          'journeyDate': journeyDate,
          if (serviceType != null && serviceType.isNotEmpty)
            'service_type': serviceType,
        },
      );

      final map = Map<String, dynamic>.from(response.data as Map);
      final buses = List<dynamic>.from(map['buses'] ?? []);
      if (buses.isNotEmpty) {
        return buses;
      }
      return _local.search(
          source: source, destination: destination, journeyDate: journeyDate);
    } catch (_) {
      return _local.search(
          source: source, destination: destination, journeyDate: journeyDate);
    }
  }

  Future<Map<String, dynamic>> busDetails(String id) async {
    try {
      final response = await ApiClient.dio.get('/buses/$id');
      final payload = Map<String, dynamic>.from(response.data as Map);
      if (payload.isNotEmpty) {
        return payload;
      }
      return _local.busDetails(id);
    } catch (_) {
      return _local.busDetails(id);
    }
  }

  Future<Map<String, dynamic>> seats(String id) async {
    try {
      final response = await ApiClient.dio.get('/buses/$id/seats');
      final payload = Map<String, dynamic>.from(response.data as Map);
      final decks = payload['decks'];
      final hasDeckData = decks is Map &&
          ((decks['lower'] as List?)?.isNotEmpty == true ||
              (decks['upper'] as List?)?.isNotEmpty == true);
      final seats = payload['seats'];
      final hasSeatData = seats is List && seats.isNotEmpty;
      if (hasDeckData || hasSeatData) {
        return payload;
      }
      return _local.seats(id);
    } catch (_) {
      return _local.seats(id);
    }
  }

  Future<Map<String, dynamic>> boardingPoints(String id) async {
    try {
      final response = await ApiClient.dio.get('/buses/$id/boarding');
      final payload = Map<String, dynamic>.from(response.data as Map);
      final boarding = payload['boarding'];
      final dropping = payload['dropping'];
      final hasBoarding = boarding is List && boarding.isNotEmpty;
      final hasDropping = dropping is List && dropping.isNotEmpty;
      if (hasBoarding || hasDropping) {
        return payload;
      }
      return _local.boardingPoints(id);
    } catch (_) {
      return _local.boardingPoints(id);
    }
  }

  Future<List<dynamic>> searchableStops() async {
    try {
      final response = await ApiClient.dio.get('/buses/cities');
      final map = Map<String, dynamic>.from(response.data as Map);
      final stops = List<dynamic>.from(map['stops'] ?? []);
      if (stops.isNotEmpty) {
        return stops;
      }
      return _local.searchableStops();
    } catch (_) {
      return _local.searchableStops();
    }
  }

  Future<Map<String, dynamic>> journeyIntelligence(
    String scheduleId, {
    int seatCount = 1,
    double? distanceKm,
    bool isFreeTravel = false,
  }) async {
    final response = await ApiClient.dio.get(
      '/journey-intelligence/$scheduleId',
      queryParameters: {
        'seatCount': seatCount,
        if (distanceKm != null) 'distanceKm': distanceKm,
        'isFreeTravel': isFreeTravel,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}
