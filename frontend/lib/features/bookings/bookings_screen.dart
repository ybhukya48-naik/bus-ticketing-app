import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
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
  bool _loading = false;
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
        appBar: AppBar(title: const Text('My Bookings')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.primaryNavy.withAlpha(25), AppColors.skyBlue.withAlpha(25)],
                    ),
                  ),
                  child: Icon(Icons.confirmation_num_outlined, size: 36, color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 14),
                const Text('Sign in to view bookings',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Your trip history and active bookings will appear here',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ElevatedButton(
                      onPressed: () => ensureLoggedIn(context, actionLabel: 'booking history'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: const Text('Login / Sign Up'),
                    ),
                  ),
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
          title: const Text('My Bookings'),
          actions: [
            IconButton(
              onPressed: _loading ? null : _load,
              icon: _loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            labelColor: AppColors.primaryNavy,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.accentGold,
            indicatorWeight: 2.5,
            tabs: const [Tab(text: 'Upcoming'), Tab(text: 'Completed'), Tab(text: 'Cancelled')],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingList(status: 'upcoming', bookings: _bookings, loading: _loading),
            _BookingList(status: 'completed', bookings: _bookings, loading: _loading),
            _BookingList(status: 'cancelled', bookings: _bookings, loading: _loading),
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
    setState(() => _loading = true);
    try {
      final data = await _service.userBookings(token);
      if (!mounted) return;
      setState(() {
        _bookings = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }
}

class _BookingList extends StatelessWidget {
  final String status;
  final List<dynamic> bookings;
  final bool loading;

  const _BookingList({required this.status, required this.bookings, required this.loading});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final filtered = bookings.where((b) {
      final map = Map<String, dynamic>.from(b as Map);
      final current = (map['status']?.toString() ?? '').toLowerCase();
      final departureRaw = map['departure_time']?.toString();
      final departure = departureRaw == null ? null : DateTime.tryParse(departureRaw);
      final isPastDeparture = departure != null && departure.isBefore(now);

      if (status == 'upcoming') {
        if (current == 'cancelled' || current == 'payment_failed' || current == 'completed') {
          return false;
        }
        // If backend does not clearly classify completion, keep it in upcoming.
        if (current == 'confirmed' && isPastDeparture) {
          return false;
        }
        return true;
      }
      if (status == 'completed') {
        if (current == 'completed') {
          return true;
        }
        return current == 'confirmed' && isPastDeparture;
      }
      return current == status;
    }).toList();

    if (loading && bookings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filtered.isEmpty) {
      final emptyLabel = status == 'upcoming'
          ? 'No upcoming trips'
          : status == 'completed'
              ? 'No completed trips'
              : 'No cancelled trips';
      final emptySubtitle = status == 'upcoming'
          ? 'Search and book your next journey now'
          : status == 'completed'
              ? 'Your completed trip history will appear here'
              : 'No cancellations yet';
      final emptyIcon = status == 'cancelled'
          ? Icons.cancel_outlined
          : status == 'completed'
              ? Icons.check_circle_outline
              : Icons.directions_bus_outlined;
      final iconGradient = status == 'cancelled'
          ? [AppColors.error.withAlpha(20), AppColors.error.withAlpha(10)]
          : status == 'completed'
              ? [AppColors.success.withAlpha(20), AppColors.success.withAlpha(10)]
              : [AppColors.primaryNavy.withAlpha(20), AppColors.skyBlue.withAlpha(15)];
      final iconColor = status == 'cancelled'
          ? AppColors.error
          : status == 'completed'
              ? AppColors.success
              : AppColors.primaryNavy;

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: iconGradient),
                ),
                child: Icon(emptyIcon, size: 36, color: iconColor),
              ),
              const SizedBox(height: 16),
              Text(emptyLabel, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(emptySubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: AppColors.primaryNavy.withAlpha(40), blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      AppSession.requestHomeTab(0);
                      context.go('/home');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Find Buses'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      itemCount: filtered.length,
      itemBuilder: (_, index) {
        final map = Map<String, dynamic>.from(filtered[index] as Map);
        return _BookingCard(map: map, status: status);
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> map;
  final String status;

  const _BookingCard({required this.map, required this.status});

  @override
  Widget build(BuildContext context) {
    final source = map['source_city']?.toString() ?? '--';
    final dest = map['destination_city']?.toString() ?? '--';
    final seats = (map['seat_numbers'] is List) ? (map['seat_numbers'] as List).join(', ') : '-';
    final operator = map['operator_name']?.toString() ?? '--';
    final busNumber = map['bus_number']?.toString() ?? '';
    final busType = map['bus_type']?.toString() ?? '';
    final bookingStatus = map['status']?.toString() ?? '';
    final fare = map['total_fare']?.toString() ?? map['fare']?.toString() ?? '';
    final bookingId = map['booking_id']?.toString() ?? '';
    final ticketQrData = map['ticket_qr_data']?.toString() ?? '';

    final departureRaw = map['departure_time']?.toString();
    final departure = departureRaw == null ? null : DateTime.tryParse(departureRaw);
    final dateStr = departure != null ? DateFormat('dd MMM yyyy').format(departure) : departureRaw ?? '--';
    final timeStr = departure != null ? DateFormat('hh:mm a').format(departure) : '';

    final isActive = status == 'upcoming' && bookingStatus.toLowerCase() == 'confirmed';
    final isCancelled = bookingStatus.toLowerCase() == 'cancelled';

    final statusColor = isCancelled
        ? AppColors.error
        : isActive
            ? AppColors.success
            : AppColors.accentGold;
    final statusLabel = isCancelled
        ? 'Cancelled'
        : isActive
            ? 'Confirmed'
            : bookingStatus.isNotEmpty
                ? bookingStatus[0].toUpperCase() + bookingStatus.substring(1).toLowerCase()
                : 'Pending';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Route header
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.directions_bus, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$source  →  $dest',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      if (operator != '--')
                        Text('$operator ${busNumber.isNotEmpty ? '• $busNumber' : ''} ${busType.isNotEmpty ? '• $busType' : ''}',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withAlpha(80), width: 0.5),
                  ),
                  child: Text(statusLabel,
                      style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Info row
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _InfoChip(icon: Icons.calendar_today, label: dateStr),
                  if (timeStr.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    _InfoChip(icon: Icons.access_time, label: timeStr),
                  ],
                  const SizedBox(width: 12),
                  _InfoChip(icon: Icons.event_seat, label: 'Seat $seats'),
                  if (fare.isNotEmpty) ...[
                    const Spacer(),
                    Text('₹$fare',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.primaryNavy)),
                  ],
                ],
              ),
            ),
            // Active trip tracker
            if (isActive) ...[
              const SizedBox(height: 8),
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [AppColors.primaryNavy.withAlpha(15), AppColors.skyBlue.withAlpha(15)],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.my_location, color: AppColors.primaryNavy, size: 18),
                    const SizedBox(width: 8),
                    Text('Live trip tracker available',
                        style: TextStyle(color: AppColors.primaryNavy, fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
              ),
            ],
            if (ticketQrData.isNotEmpty) ...[
              const SizedBox(height: 8),
              _QrPreview(dataUrl: ticketQrData),
            ],
            const SizedBox(height: 8),
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isActive)
                  TextButton.icon(
                    onPressed: () => context.push('/tracking'),
                    icon: Icon(Icons.location_on_outlined, size: 16, color: AppColors.primaryNavy),
                    label: Text('Track', style: TextStyle(color: AppColors.primaryNavy, fontSize: 12)),
                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                  ),
                TextButton.icon(
                  onPressed: () => context.push('/ticket/$bookingId'),
                  icon: Icon(Icons.qr_code, size: 16, color: AppColors.primaryNavy),
                  label: Text('Ticket', style: TextStyle(color: AppColors.primaryNavy, fontSize: 12)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _QrPreview extends StatelessWidget {
  final String dataUrl;

  const _QrPreview({required this.dataUrl});

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeDataUrl(dataUrl);
    if (bytes == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(bytes, width: 62, height: 62, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'QR ticket ready',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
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
