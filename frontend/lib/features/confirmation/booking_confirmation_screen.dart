import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.check_circle, color: Colors.green, size: 88),
            const SizedBox(height: 10),
            Text('Booking Confirmed', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Booking ID: ${AppSession.bookingId ?? '--'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('Route: ${AppSession.source} -> ${AppSession.destination}\nSeats: ${AppSession.selectedSeats.join(', ')}\nAmount: INR ${AppSession.totalFare.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              height: 160,
              alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black12)),
              child: const Text('QR Ticket'),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: AppSession.bookingId == null ? null : () => context.push('/ticket/${AppSession.bookingId}'),
              child: const Text('Download Ticket'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => context.push('/tracking'), child: const Text('Track Bus')),
          ],
        ),
      ),
    );
  }
}
