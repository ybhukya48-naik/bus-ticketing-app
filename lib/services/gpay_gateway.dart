import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class GPayGateway implements PaymentGateway {
  @override
  void initialize() {
    debugPrint('GPay Gateway Initialized');
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    try {
      debugPrint('Initiating GPay payment for $amount with booking ID $bookingId');
      
      // 1. Fetch GPay payment configuration from backend
      final url = Uri.parse('${ApiConfig.baseUrl}/gpay/config');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final config = json.decode(response.body);
        debugPrint('GPay Config Loaded: ${config['merchantName']}');
        
        // In a real implementation, we would use the 'pay' package or Google Pay API
        await Future.delayed(const Duration(seconds: 2)); // Simulate GPay sheet
        
        debugPrint('GPay payment successful');
      } else {
        throw Exception('Failed to load GPay configuration');
      }
    } catch (e) {
      debugPrint('GPay Payment Error: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    debugPrint('GPay Gateway Disposed');
  }
}
