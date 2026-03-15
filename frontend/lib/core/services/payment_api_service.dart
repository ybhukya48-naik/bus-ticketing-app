import 'package:dio/dio.dart';

import '../network/api_client.dart';

class PaymentApiService {
  Future<Map<String, dynamic>> initiatePayment({
    required String token,
    required String bookingId,
    required num amount,
    required String upiId,
  }) async {
    final response = await ApiClient.dio.post(
      '/payments/initiate',
      data: {'bookingId': bookingId, 'amount': amount, 'upiId': upiId},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> verifyPayment({
    required String token,
    required String bookingId,
    required String paymentStatus,
    String? providerOrderId,
    String? providerPaymentId,
  }) async {
    final response = await ApiClient.dio.post(
      '/payments/verify',
      data: {
        'bookingId': bookingId,
        'paymentStatus': paymentStatus,
        'providerOrderId': providerOrderId,
        'providerPaymentId': providerPaymentId,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}
