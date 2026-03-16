import 'package:dio/dio.dart';

import '../network/api_client.dart';

class ParcelApiService {
  Future<Response<dynamic>> _postWithFallback(
    List<String> paths, {
    required Map<String, dynamic> data,
    Options? options,
  }) async {
    DioException? lastError;
    for (final path in paths) {
      try {
        return await ApiClient.dio.post(path, data: data, options: options);
      } on DioException catch (error) {
        lastError = error;
        if (error.response?.statusCode != 404) {
          rethrow;
        }
      }
    }
    throw lastError ?? Exception('Request failed for all parcel endpoints');
  }

  Future<Response<dynamic>> _getWithFallback(
    List<String> paths, {
    Options? options,
  }) async {
    DioException? lastError;
    for (final path in paths) {
      try {
        return await ApiClient.dio.get(path, options: options);
      } on DioException catch (error) {
        lastError = error;
        if (error.response?.statusCode != 404) {
          rethrow;
        }
      }
    }
    throw lastError ?? Exception('Request failed for all parcel endpoints');
  }

  Future<Map<String, dynamic>> estimatePricing({
    required double weightKg,
    required String pickupLocation,
    required String destinationLocation,
  }) async {
    final response = await _postWithFallback(
      const ['/parcel/pricing', '/parcels/pricing'],
      data: {
        'weightKg': weightKg,
        'pickupLocation': pickupLocation,
        'destinationLocation': destinationLocation,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> bookParcel({
    String? token,
    required String senderName,
    required String receiverName,
    required String pickupLocation,
    required String destinationLocation,
    required double weightKg,
    String? busRoute,
    double? price,
  }) async {
    final response = await _postWithFallback(
      const ['/parcel/book', '/parcels/book'],
      data: {
        'senderName': senderName,
        'receiverName': receiverName,
        'pickupLocation': pickupLocation,
        'destinationLocation': destinationLocation,
        'weightKg': weightKg,
        'busRoute': busRoute,
        'price': price,
      },
      options: token != null && token.trim().isNotEmpty
          ? Options(headers: {'Authorization': 'Bearer $token'})
          : null,
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> trackParcel(String parcelId) async {
    final response = await _getWithFallback(
      [
        '/parcel/track/$parcelId',
        '/parcels/track/$parcelId',
        '/parcel/$parcelId',
      ],
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> userParcels(String token) async {
    final response = await _getWithFallback(
      const ['/parcel/user', '/parcels/user'],
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['parcels'] ?? const []);
  }
}
