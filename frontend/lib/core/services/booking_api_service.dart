import 'package:dio/dio.dart';

import '../network/api_client.dart';

class BookingApiService {
  Future<Map<String, dynamic>> createBooking({
    required String token,
    required String scheduleId,
    required List<String> seats,
    required List<Map<String, dynamic>> passengers,
    required String boardingPointId,
    required String droppingPointId,
    required num totalFare,
  }) async {
    final response = await ApiClient.dio.post(
      '/bookings/create',
      data: {
        'scheduleId': scheduleId,
        'boardingPointId': boardingPointId,
        'droppingPointId': droppingPointId,
        'seats': seats,
        'passengers': passengers,
        'totalFare': totalFare,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> lockSeats({
    required String token,
    required String scheduleId,
    required List<String> seats,
  }) async {
    final response = await ApiClient.dio.post(
      '/seats/lock',
      data: {
        'scheduleId': scheduleId,
        'seats': seats,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> userBookings(String token) async {
    final response = await ApiClient.dio.get(
      '/bookings/user',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['bookings'] ?? []);
  }

  Future<Map<String, dynamic>> ticket({required String token, required String bookingId}) async {
    final response = await ApiClient.dio.get(
      '/bookings/$bookingId/ticket',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> scanTicket(String bookingId) async {
    final response = await ApiClient.dio.get('/bookings/scan/$bookingId');
    return Map<String, dynamic>.from(response.data as Map);
  }
}
