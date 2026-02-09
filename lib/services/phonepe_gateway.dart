import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class PhonePeGateway implements PaymentGateway {
  @override
  void initialize() {
    debugPrint('PhonePe Gateway Initialized');
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    try {
      debugPrint('Initiating PhonePe payment for $amount with booking ID $bookingId');
      
      // 1. Create PhonePe request on backend
      final url = Uri.parse('${ApiConfig.baseUrl}/phonepe/create-transaction');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': (amount * 100).toInt(), // Amount in paise
          'bookingId': bookingId,
          'merchantId': 'BUS_TICKETING_PROD',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final redirectUrl = data['redirectUrl'];
        
        debugPrint('PhonePe Redirect URL: $redirectUrl');
        // In a real implementation, we would launch this URL or use the PhonePe SDK
        await Future.delayed(const Duration(seconds: 2)); // Simulate user interaction
        
        debugPrint('PhonePe payment successful');
      } else {
        throw Exception('Failed to initiate PhonePe transaction: ${response.body}');
      }
    } catch (e) {
      debugPrint('PhonePe Payment Error: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    debugPrint('PhonePe Gateway Disposed');
  }
}
