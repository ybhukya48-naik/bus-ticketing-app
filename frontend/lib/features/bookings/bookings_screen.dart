import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../core/services/booking_api_service.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final _service = BookingApiService();
  List<dynamic> _bookings = const [];
  bool _requestedAfterLogin = false;
  String? _lastSeenToken;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final token = AppSession.userToken;

    if (token != _lastSeenToken) {
      _lastSeenToken = token;
      _requestedAfterLogin = false;
      _bookings = const [];
      if (token != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _load());
      }
    }

    if (token == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My bookings')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Login required to view your bookings'),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => ensureLoggedIn(context, actionLabel: 'booking history'),
                  child: const Text('Login / Sign Up'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_requestedAfterLogin && _bookings.isEmpty) {
      _requestedAfterLogin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          actions: [
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Upcoming'), Tab(text: 'Completed'), Tab(text: 'Cancelled')]),
        ),
        body: TabBarView(
          children: [
            _BookingList(status: 'upcoming', bookings: _bookings),
            _BookingList(status: 'confirmed', bookings: _bookings),
            _BookingList(status: 'cancelled', bookings: _bookings),
          ],
        ),
      ),
    );
  }

  Future<void> _load() async {
    final token = AppSession.userToken;
    if (token == null) {
      return;
    }

    try {
      final data = await _service.userBookings(token);
      setState(() {
        _bookings = data;
      });
    } catch (_) {
      // Keep empty state for unauthenticated/failed requests.
    }
  }
}

class _BookingList extends StatelessWidget {
  final String status;
  final List<dynamic> bookings;

  const _BookingList({required this.status, required this.bookings});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final filtered = bookings.where((b) {
      final map = Map<String, dynamic>.from(b as Map);
      final current = (map['status']?.toString() ?? '').toLowerCase();
      final departureRaw = map['departure_time']?.toString();
      final departure = departureRaw == null ? null : DateTime.tryParse(departureRaw);

      if (status == 'upcoming') {
        if (current == 'cancelled' || current == 'payment_failed') {
          return false;
        }
        if (departure == null) {
          return current == 'confirmed' || current == 'payment_pending';
        }
        return departure.isAfter(now);
      }
      if (status == 'confirmed') {
        if (current != 'confirmed') {
          return false;
        }
        if (departure == null) {
          return true;
        }
        return departure.isBefore(now);
      }
      return current == status;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.luggage_outlined, size: 88, color: Color(0xFFD16E6E)),
              const SizedBox(height: 14),
              const Text('No trips yet', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('You have not booked any trips yet. Plan your next journey today!', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Book now'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, index) {
        final map = Map<String, dynamic>.from(filtered[index] as Map);
        final seat = (map['seat_numbers'] is List && (map['seat_numbers'] as List).isNotEmpty)
            ? (map['seat_numbers'] as List).first.toString()
            : '-';
        final isActiveTrip = status == 'upcoming' && (map['status']?.toString().toLowerCase() == 'confirmed');
        if (isActiveTrip) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${map['source_city']} -> ${map['destination_city']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Seat: $seat • ${map['departure_time']}'),
                  const SizedBox(height: 10),
                  Container(
                    height: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: const Color(0xFFE8F2FF),
                    ),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined),
                        SizedBox(width: 8),
                        Text('Live trip tracker preview'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => context.push('/tracking'),
                        icon: const Icon(Icons.location_on_outlined),
                        label: const Text('Track Bus'),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/ticket/${map['booking_id']}'),
                        icon: const Icon(Icons.qr_code),
                        label: const Text('View Ticket'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: ListTile(
            title: Text('${map['source_city']} -> ${map['destination_city']}'),
            subtitle: Text(
              'Date: ${map['departure_time']}\n'
              'Bus: ${map['operator_name'] ?? '--'} • ${map['bus_number'] ?? '--'} • ${map['bus_type'] ?? '--'}\n'
              'Seats: ${(map['seat_numbers'] is List) ? (map['seat_numbers'] as List).join(', ') : seat}\n'
              'Status: ${map['status']}',
            ),
            trailing: Wrap(
              spacing: 6,
              children: [
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  onPressed: () => context.push('/ticket/${map['booking_id']}'),
                ),
                IconButton(
                  icon: const Icon(Icons.location_on_outlined),
                  onPressed: () => context.push('/tracking'),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
