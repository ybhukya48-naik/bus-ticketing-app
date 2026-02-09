import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class WalletService {
  final String baseUrl = '${ApiConfig.baseUrl}/wallet';

  Future<Map<String, dynamic>> getWalletDetails(String token) async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Transform the backend model to match the frontend expectations if needed
        // The backend returns a Wallet object with transactions list
        return data;
      }
    } catch (e) {
      debugPrint('Error fetching wallet details: $e');
    }
    // Return mock data if backend fails
    return {
      'balance': 0.0,
      'savings': 0.0,
      'cashback': 0.0,
      'transactions': []
    };
  }

  Future<bool> addMoney(double amount, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'amount': amount}),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error adding money: $e');
      return false;
    }
  }

  // Smart Rewards Logic
  double calculateCashback(double amount) {
    if (amount > 1000) return amount * 0.10; // 10% for large bookings
    if (amount > 500) return amount * 0.05;  // 5% for medium bookings
    return amount * 0.02;                   // 2% base cashback
  }

  Future<void> processCashback(double bookingAmount, String token) async {
    double cashback = calculateCashback(bookingAmount);
    if (cashback > 0) {
      try {
        await http.post(
          Uri.parse('$baseUrl/cashback'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: json.encode({
            'amount': cashback,
            'description': 'Cashback for booking worth ₹$bookingAmount',
          }),
        );
      } catch (e) {
        debugPrint('Error processing cashback: $e');
      }
    }
  }
}
