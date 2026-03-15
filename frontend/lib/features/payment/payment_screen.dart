import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/booking_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _upiController = TextEditingController(text: 'demo@upi');

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final amount = AppSession.totalFare.toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Trip Summary'),
              subtitle: Text(
                  '${AppSession.selectedSeats.length} seats\nBooking: ${AppSession.bookingId ?? '--'}\nTotal: INR $amount'),
            ),
          ),
          const SizedBox(height: 10),
          Text('Payment Options',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const ListTile(
              leading: Icon(Icons.qr_code_2),
              title: Text('UPI'),
              subtitle: Text('UPI ID / QR / Intent')),
          const ListTile(
              leading: Icon(Icons.credit_card), title: Text('Cards')),
          const ListTile(
              leading: Icon(Icons.account_balance), title: Text('Net Banking')),
          const ListTile(
              leading: Icon(Icons.account_balance_wallet),
              title: Text('TripCash Wallet')),
          const SizedBox(height: 10),
          TextField(
              controller: _upiController,
              decoration: const InputDecoration(
                  labelText: 'Enter UPI ID', hintText: 'name@upi')),
          const SizedBox(height: 10),
          Container(
            height: 140,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black12)),
            child: const Text('Sandbox UPI QR / Intent'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
              onPressed: bookingProvider.loading ? null : _payNow,
              child: const Text('Verify Payment')),
          if (bookingProvider.error != null) ...[
            const SizedBox(height: 8),
            Text(bookingProvider.error!,
                style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
              onPressed: bookingProvider.loading ? null : _payNow,
              child: Text(bookingProvider.loading
                  ? 'Processing...'
                  : 'Pay INR $amount')),
        ),
      ),
    );
  }

  Future<void> _payNow() async {
    final bookingProvider = context.read<BookingProvider>();
    final canContinue = await ensureLoggedIn(context, actionLabel: 'payment');
    if (!mounted) {
      return;
    }
    if (!canContinue) {
      return;
    }

    final bookingId = AppSession.bookingId;
    if (bookingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Booking missing. Please complete passenger details first.')),
      );
      return;
    }

    final upi = _upiController.text.trim();
    if (upi.isEmpty || !upi.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enter a valid UPI ID (example: name@upi).')),
      );
      return;
    }

    final ok = await bookingProvider.payAndConfirm(upi);
    if (!mounted) {
      return;
    }
    if (ok) {
      context.push('/booking-confirmation');
    } else {
      final errorText =
          bookingProvider.error ?? 'Payment failed. Please retry.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText)),
      );
    }
  }
}
