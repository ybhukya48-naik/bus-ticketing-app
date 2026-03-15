import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Bus Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text((_details?['operator_name'] ?? 'Operator').toString()),
              subtitle: Text('${_details?['operator_rating'] ?? 4.0} rating • ${_details?['bus_type'] ?? 'Bus'}'),
              trailing: Chip(label: Text('${_details?['operator_rating'] ?? 4.0}'), avatar: const Icon(Icons.star, color: Colors.amber, size: 16)),
            ),
          ),
          Card(
            child: ListTile(
              title: Text('${AppSession.source} -> ${AppSession.destination}'),
              subtitle: Text('${_timeOnly(_details?['departure_time']?.toString())} - ${_timeOnly(_details?['arrival_time']?.toString())} • ${AppSession.journeyDate}'),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amenities', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: (_details?['amenities'] as List<dynamic>? ?? ['Wi-Fi', 'Charging'])
                        .map((amenity) => Chip(label: Text(amenity.toString())))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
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
              title: Text('Seat availability preview'),
              subtitle: Text('12 seats left'),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('Cancellation policy'),
              subtitle: Text('Free cancellation up to 12 hours before departure'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(onPressed: () => context.push('/seat-selection'), child: const Text('Select Seats')),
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
}
