import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/bus_api_service.dart';

class BusDetailsScreen extends StatefulWidget {
  const BusDetailsScreen({super.key});

  @override
  State<BusDetailsScreen> createState() => _BusDetailsScreenState();
}

class _BusDetailsScreenState extends State<BusDetailsScreen> {
  final _busApi = BusApiService();
  Map<String, dynamic>? _details;
  int _boardingCount = 0;
  int _droppingCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final amenities = List<String>.from(
        _details?['amenities'] ?? const ['Charging', 'Comfort Seats']);
    final routeStops = List<String>.from(_details?['stops'] ?? const []);
    final fare = _details?['fare_inr']?.toString() ??
        _details?['base_fare']?.toString() ??
        '-';
    final distance = _distanceKmLabel(_details?['distance_km']);
    final seatsLeft = _details?['seats_available']?.toString() ?? '-';
    final busNumber =
        (_details?['bus_number'] ?? _details?['bus_id'] ?? 'N/A').toString();
    final serviceType = (_details?['service_type'] ?? 'standard')
        .toString()
        .replaceAll('_', ' ');

    return Scaffold(
      appBar: AppBar(title: const Text('Bus Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF071A52), Color(0xFF0A4BAF)],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1E0F172A),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Premium Trip Overview',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                (_details?['operator_name'] ?? 'Operator')
                                    .toString(),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Chip(
                              label: Text(
                                  '${_details?['operator_rating'] ?? 4.0}'),
                              avatar: const Icon(Icons.star,
                                  color: Colors.amber, size: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _MetaChip(
                                icon: Icons.directions_bus_filled_outlined,
                                label: '${_details?['bus_type'] ?? 'Bus'}'),
                            _MetaChip(
                                icon: Icons.confirmation_number_outlined,
                                label: busNumber),
                            _MetaChip(
                                icon: Icons.route_outlined, label: serviceType),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${AppSession.source} -> ${AppSession.destination}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(
                            '${_timeOnly(_details?['departure_time']?.toString())} - ${_timeOnly(_details?['arrival_time']?.toString())} • ${AppSession.journeyDate}'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                                child: _FactTile(
                                    label: 'Fare', value: 'INR $fare')),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _FactTile(
                                label: 'Distance', value: distance)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _FactTile(
                                    label: 'Seats Left', value: seatsLeft)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Amenities',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          children: amenities
                              .map((amenity) => Chip(label: Text(amenity)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                if (routeStops.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Route Stops',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          ...routeStops.asMap().entries.map((entry) {
                            final isLast = entry.key == routeStops.length - 1;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    const Icon(Icons.radio_button_checked,
                                        size: 12, color: AppColors.primaryRed),
                                    if (!isLast)
                                      Container(
                                        width: 2,
                                        height: 16,
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 2),
                                        color: const Color(0xFFD9E1EE),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 0),
                                    child: Text(entry.value),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 7),
                Card(
                  child: ListTile(
                    title: const Text('Boarding points'),
                    subtitle: Text('$_boardingCount available stops'),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: const Text('Dropping points'),
                    subtitle: Text('$_droppingCount available stops'),
                  ),
                ),
                const Card(
                  child: ListTile(
                    title: Text('Cancellation policy'),
                    subtitle: Text(
                        'Free cancellation up to 12 hours before departure'),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [Color(0xFF071A52), Color(0xFF0A4BAF)],
            ),
          ),
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: () => context.push('/seat-selection'),
              child: const Text('Select Seats')),
        ),
      ),
    );
  }

  Future<void> _load() async {
    final scheduleId = AppSession.selectedScheduleId;
    if (scheduleId == null) {
      setState(() {
        _loading = false;
      });
      return;
    }

    try {
      final details = await _busApi.busDetails(scheduleId);
      final points = await _busApi.boardingPoints(scheduleId);
      final boarding = List<dynamic>.from(points['boarding'] ?? const []);
      final dropping = List<dynamic>.from(points['dropping'] ?? const []);
      setState(() {
        _details = details;
        _boardingCount = boarding.length;
        _droppingCount = dropping.length;
      });
      AppSession.selectedBusId = details['bus_id']?.toString();
      AppSession.selectedBusType = details['bus_type']?.toString();
      AppSession.selectedBusNumber = details['bus_number']?.toString();
      AppSession.selectedOperatorName = details['operator_name']?.toString();
      AppSession.selectedDepartureTime = details['departure_time']?.toString();
      AppSession.selectedArrivalTime = details['arrival_time']?.toString();
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  String _timeOnly(String? iso) {
    if (iso == null || iso.length < 16) {
      return '--:--';
    }
    return iso.substring(11, 16);
  }

  String _distanceKmLabel(dynamic value) {
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null || parsed <= 0) {
      return '0 km';
    }
    if (parsed == parsed.roundToDouble()) {
      return '${parsed.toInt()} km';
    }
    return '${parsed.toStringAsFixed(1)} km';
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE4F1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  final String label;
  final String value;

  const _FactTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDDE6F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
