import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:bus_ticketing_app/services/payment_gateway.dart';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/services/auth_service.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

import 'package:bus_ticketing_app/services/api_config.dart';

class StripeGateway implements PaymentGateway {
  final BuildContext context;

  StripeGateway(this.context);

  @override
  void initialize() {
    // Stripe.publishableKey will be set globally in main.dart
  }

  @override
  Future<void> startPayment(double amount, String bookingId) async {
    final themeMode = Theme.of(context).brightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;

    try {
      final authService = AuthService();
      final token = await authService.getToken();

      final url = Uri.parse('${ApiConfig.baseUrl}/stripe/create-payment-intent');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'amount': (amount * 100).toInt(), // amount in paise/cents
          'currency': 'inr',
          'bookingId': bookingId,
        }),
      );

      final responseData = json.decode(response.body);
      final clientSecret = responseData['clientSecret'];

      if (clientSecret != null) {

        // Initialize the payment sheet
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: clientSecret,
            merchantDisplayName: 'Bus Ticketing App',
            style: themeMode,
          ),
        );

        // Present the payment sheet
        await Stripe.instance.presentPaymentSheet();

        if (context.mounted) {
          final localL10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localL10n.paymentSuccess)),
          );
        }
      } else {
        if (context.mounted) {
          throw Exception(AppLocalizations.of(context)!.paymentFailed);
        } else {
          throw Exception('Payment failed');
        }
      }
    } catch (e) {
      debugPrint('Error initiating Stripe payment: $e');
      if (e is StripeException) {
        if (context.mounted) {
          final localL10n = AppLocalizations.of(context)!;
          if (e.error.code == FailureCode.Canceled) {
            throw Exception(localL10n.paymentCanceled);
          }
          throw Exception(localL10n.paymentFailed);
        } else {
          if (e.error.code == FailureCode.Canceled) {
            throw Exception('Payment canceled');
          }
          throw Exception('Payment failed');
        }
      }
      rethrow;
    }
  }

  @override
  void dispose() {
    // Dispose Stripe resources if any
  }
}
