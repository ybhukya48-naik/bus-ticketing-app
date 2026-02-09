import 'dart:convert';
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:bus_ticketing_app/services/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class UpiQrGateway implements PaymentGateway {
  String? _upiUrl;
  String? _qrImageUrl;
  
  String? get upiUrl => _upiUrl;
  String? get qrImageUrl => _qrImageUrl;

  @override
  void initialize() {
    debugPrint('UPI QR Gateway Initialized');
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    try {
      debugPrint('Fetching UPI QR for ₹$amount (booking: $bookingId)');
      // Fetch dynamic UPI QR from backend (Razorpay)
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/razorpay/create-qr'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': (amount * 100).toInt(), // Amount in paise
          'bookingId': bookingId,
        }),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _upiUrl = data['upi_url'];
        _qrImageUrl = data['payment_url'];
        debugPrint('Generated Razorpay UPI Link: $_upiUrl');
        
        if (_upiUrl == null) {
          throw Exception('Backend returned empty UPI URL');
        }
      } else {
        debugPrint('Server returned error status: ${response.statusCode}');
        throw Exception('Failed to generate QR (Status: ${response.statusCode})');
      }
    } catch (e) {
      debugPrint('Error generating UPI QR: $e');
      
      if (e.toString().contains('SocketException') || e.toString().contains('TimeoutException')) {
        throw Exception('Connection error. The payment server might be waking up. Please try again.');
      }
      
      // Fallback to static QR if backend fails with a logic error
      debugPrint('Using fallback static QR link');
      _upiUrl = "upi://pay?pa=paytmqr281005050101150897621438@paytm&pn=Bus%20Ticketing&am=${amount.toStringAsFixed(2)}&cu=INR";
    }
  }

  @override
  void dispose() {
    debugPrint('UPI QR Gateway Disposed');
  }
}
