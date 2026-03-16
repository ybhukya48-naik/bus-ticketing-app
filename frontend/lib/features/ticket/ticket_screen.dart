import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';
import '../../core/services/booking_api_service.dart';

class TicketScreen extends StatefulWidget {
  final String bookingId;

  const TicketScreen({super.key, required this.bookingId});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final _service = BookingApiService();
  Map<String, dynamic>? _ticket;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(appBar: AppBar(title: const Text('Ticket')), body: Center(child: Text(_error!)));
    }

    if (_ticket == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('E-Ticket')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booking ID: ${_ticket!['booking_id']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Bus: ${_ticket!['bus_number'] ?? '--'} • ${_ticket!['bus_type'] ?? '--'}'),
                  Text('Operator: ${_ticket!['operator_name'] ?? '--'}'),
                  const SizedBox(height: 6),
                  Text('${_ticket!['source_city']} -> ${_ticket!['destination_city']}'),
                  Text('Seats: ${(_ticket!['seat_numbers'] as List<dynamic>).join(', ')}'),
                  Text('Departure: ${_ticket!['departure_time'] ?? '--'}'),
                  Text('Arrival: ${_ticket!['arrival_time'] ?? '--'}'),
                  const SizedBox(height: 6),
                  Text('Boarding: ${_ticket!['boarding_stop'] ?? '--'} (${_ticket!['boarding_address'] ?? '--'})'),
                  Text('Dropping: ${_ticket!['dropping_stop'] ?? '--'} (${_ticket!['dropping_address'] ?? '--'})'),
                  const Divider(height: 12),
                  Text('Fare: INR ${_ticket!['base_fare'] ?? _ticket!['total_fare'] ?? '--'}'),
                  Text('Platform Fee: INR ${_ticket!['platform_fee'] ?? 0}'),
                  Text('GST: INR ${_ticket!['gst_amount'] ?? 0}'),
                  Text('TAC: INR ${_ticket!['tac_amount'] ?? 0}'),
                  Text('Discount: INR ${_ticket!['discount_amount'] ?? 0}'),
                  Text('Total Paid: INR ${_ticket!['total_fare'] ?? '--'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Status: ${_ticket!['status']}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Passengers', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  ...(((_ticket!['passengers'] as List<dynamic>? ?? const [])).map((p) {
                    final passenger = Map<String, dynamic>.from(p as Map);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${passenger['name'] ?? '-'} • ${passenger['age'] ?? '-'} • ${passenger['gender'] ?? '-'}'),
                    );
                  })),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if ((_ticket!['ticket_qr_data'] ?? '').toString().isNotEmpty)
            _TicketQrWidget(dataUrl: _ticket!['ticket_qr_data'].toString()),
          const SizedBox(height: 7),
          ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Back to Home')),
        ],
      ),
    );
  }

  Future<void> _load() async {
    try {
      final token = AppSession.userToken;
      if (token != null && AppSession.bookingId == widget.bookingId) {
        _ticket = await _service.ticket(token: token, bookingId: widget.bookingId);
      } else {
        _ticket = await _service.scanTicket(widget.bookingId);
      }
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      setState(() {
        _error = 'Ticket not found';
      });
    }
  }
}

class _TicketQrWidget extends StatelessWidget {
  final String dataUrl;

  const _TicketQrWidget({required this.dataUrl});

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeDataUrl(dataUrl);
    if (bytes == null) {
      return SelectableText(dataUrl, maxLines: 4);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text('Boarding QR', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(bytes, width: 220, height: 220, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }

  Uint8List? _decodeDataUrl(String value) {
    final index = value.indexOf(',');
    if (!value.startsWith('data:image') || index <= 0 || index >= value.length - 1) {
      return null;
    }
    try {
      return base64Decode(value.substring(index + 1));
    } catch (_) {
      return null;
    }
  }
}
