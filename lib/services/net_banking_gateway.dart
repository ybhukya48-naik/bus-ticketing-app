import 'package:flutter/foundation.dart';
import 'package:bus_ticketing_app/services/payment_gateway.dart';

class NetBankingGateway implements PaymentGateway {
  @override
  void initialize() {
    debugPrint('Net Banking Gateway Initialized');
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    debugPrint('Starting Net Banking payment for $amount with booking ID $bookingId');
    // Simulate redirecting to a bank page
    await Future.delayed(const Duration(seconds: 2));
    debugPrint('Net Banking payment successful');
  }

  @override
  void dispose() {
    debugPrint('Net Banking Gateway Disposed');
  }
}
