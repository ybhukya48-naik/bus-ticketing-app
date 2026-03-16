import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../core/widgets/app_notification.dart';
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
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          Card(
            child: ListTile(
              title: const Text('Trip Summary'),
              subtitle: Text(
                  '${AppSession.selectedSeats.length} seats\nBooking: ${AppSession.bookingId ?? '--'}\nTotal: INR $amount'),
            ),
          ),
          const SizedBox(height: 7),
          Text('Payment Options',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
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
          const SizedBox(height: 7),
          TextField(
              controller: _upiController,
              decoration: const InputDecoration(
                  labelText: 'Enter UPI ID', hintText: 'name@upi')),
          const SizedBox(height: 7),
          Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black12)),
            child: const Text('Sandbox UPI QR / Intent'),
          ),
          const SizedBox(height: 7),
          OutlinedButton(
              onPressed: bookingProvider.loading ? null : _payNow,
              child: const Text('Verify Payment')),
          if (bookingProvider.error != null) ...[
            const SizedBox(height: 6),
            Text(bookingProvider.error!,
                style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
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
    final canContinue = await ensureLoggedIn(context, actionLabel: 'payment');
    if (!mounted) {
      return;
    }
    if (!canContinue) {
      return;
    }

    final bookingId = AppSession.bookingId;
    if (bookingId == null) {
      AppNotification.show(context, message: 'Booking missing. Please complete passenger details first.', type: NotificationType.error);
      return;
    }

    final upi = _upiController.text.trim();
    if (upi.isEmpty || !upi.contains('@')) {
      AppNotification.show(context, message: 'Enter a valid UPI ID (example: name@upi).', type: NotificationType.warning);
      return;
    }

    // Dummy payment - simulate payment processing with a delay for demo
    setState(() {});

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) {
      return;
    }

    // Simulate successful payment
    AppNotification.show(context, message: 'Payment successful!', type: NotificationType.success);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        context.push('/booking-confirmation');
      }
    });
  }
}
