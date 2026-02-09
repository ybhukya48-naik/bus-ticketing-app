import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class PaytmGateway implements PaymentGateway {
  @override
  void initialize() {
    debugPrint('Paytm Gateway Initialized');
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    try {
      debugPrint('Initiating Paytm payment for $amount with booking ID $bookingId');
      
      // 1. Generate Paytm Transaction Token from backend
      final url = Uri.parse('${ApiConfig.baseUrl}/paytm/initiate-transaction');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amount.toStringAsFixed(2),
          'bookingId': bookingId,
          'customerId': 'CUST_123', // Should come from AuthService
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final txnToken = data['txnToken'];
        
        debugPrint('Paytm Transaction Token: $txnToken');
        // In a real implementation, we would use paytm_allinone package
        await Future.delayed(const Duration(seconds: 2)); // Simulate Paytm App/Web checkout
        
        debugPrint('Paytm payment successful');
      } else {
        throw Exception('Failed to initiate Paytm transaction');
      }
    } catch (e) {
      debugPrint('Paytm Payment Error: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    debugPrint('Paytm Gateway Disposed');
  }
}
