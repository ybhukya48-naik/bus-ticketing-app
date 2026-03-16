import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../core/widgets/app_notification.dart';
import '../../providers/booking_provider.dart';

class PassengerDetailsScreen extends StatefulWidget {
  const PassengerDetailsScreen({super.key});

  @override
  State<PassengerDetailsScreen> createState() => _PassengerDetailsScreenState();
}

class _PassengerDetailsScreenState extends State<PassengerDetailsScreen> {
  final _emailController = TextEditingController(text: AppSession.userEmail ?? '');
  final _phoneController = TextEditingController(text: AppSession.userPhone ?? '');
  final _nameController = TextEditingController(text: AppSession.userName ?? '');
  final _ageController = TextEditingController(text: '28');
  String _gender = 'Male';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          Card(
            child: ListTile(
              title: Text('${AppSession.source} -> ${AppSession.destination}'),
              subtitle: Text(
                '${AppSession.selectedOperatorName ?? 'Operator'} • ${AppSession.selectedBusType ?? 'Bus'}\n'
                'Bus: ${AppSession.selectedBusNumber ?? '--'} • ${AppSession.selectedSeats.join(', ')}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          Text('Contact Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 7),
          TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
          const SizedBox(height: 10),
          Text('Passenger', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (AppSession.savedPassengers.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppSession.savedPassengers.map((saved) {
                final name = saved['name']?.toString() ?? saved['fullName']?.toString() ?? 'Passenger';
                final age = saved['age']?.toString() ?? '25';
                final gender = saved['gender']?.toString() ?? 'Male';
                return ActionChip(
                  label: Text('$name • $age • $gender'),
                  onPressed: () {
                    setState(() {
                      _nameController.text = name;
                      _ageController.text = age;
                      _gender = gender;
                    });
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 7),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(child: TextField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age'))),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _gender,
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setState(() => _gender = value);
                  },
                  decoration: const InputDecoration(labelText: 'Gender'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add-ons', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  CheckboxListTile(value: true, onChanged: null, title: Text('Travel insurance')),
                  CheckboxListTile(value: true, onChanged: null, title: Text('Trip Assured')),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
        child: Row(
          children: [
            Expanded(child: Text('Total Amount\nINR ${AppSession.totalFare.toStringAsFixed(0)}')),
            ElevatedButton(onPressed: _loading ? null : _proceed, child: Text(_loading ? 'Processing...' : 'Proceed')),
          ],
        ),
      ),
    );
  }

  Future<void> _proceed() async {
    final canContinue = await ensureLoggedIn(context, actionLabel: 'saving passenger details');
    if (!canContinue) {
      return;
    }

    if (AppSession.selectedScheduleId == null) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() => _loading = true);
      final bookingProvider = context.read<BookingProvider>();
      final passengerName = _nameController.text.trim();
      final age = int.tryParse(_ageController.text.trim()) ?? 25;
      final gender = _gender;
      final email = _emailController.text.trim();
      final phone = _phoneController.text.trim();
      try {
        final ok = await bookingProvider.createBooking(
          passengerName: passengerName,
          age: age,
          gender: gender,
          email: email,
          phone: phone,
        );

        if (!mounted) {
          return;
        }
        if (!ok) {
          AppNotification.show(context, message: 'Unable to create booking. Try again.', type: NotificationType.error);
      }
      context.push('/payment');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}
