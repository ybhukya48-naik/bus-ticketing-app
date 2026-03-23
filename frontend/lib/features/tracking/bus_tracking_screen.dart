import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/tracking_api_service.dart';

class BusTrackingScreen extends StatefulWidget {
  const BusTrackingScreen({super.key});

  @override
  State<BusTrackingScreen> createState() => _BusTrackingScreenState();
}

class _BusTrackingScreenState extends State<BusTrackingScreen> {
  final _trackingApi = TrackingApiService();
  String _city = 'Hyderabad';
  List<dynamic> _live = const [];
  List<dynamic> _stops = const [];
  Map<String, dynamic>? _route;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{};
    for (final item in _live) {
      final bus = Map<String, dynamic>.from(item as Map);
      final busId = bus['bus_id']?.toString() ?? '';
      final lat = double.tryParse('${bus['latitude']}') ?? 17.3850;
      final lng = double.tryParse('${bus['longitude']}') ?? 78.4867;
      markers.add(
        Marker(
          markerId: MarkerId(busId),
          position: LatLng(lat, lng),
          infoWindow: InfoWindow(
            title: bus['bus_number']?.toString() ?? 'Bus',
            snippet: '${bus['source_city']} -> ${bus['destination_city']}',
          ),
        ),
      );
    }

    final center = markers.isNotEmpty ? markers.first.position : const LatLng(17.3850, 78.4867);

    return Scaffold(
      appBar: AppBar(title: const Text('Live Bus Tracking')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: center, zoom: 9),
            markers: markers,
            polylines: {
              const Polyline(
                polylineId: PolylineId('route'),
                points: [LatLng(17.3850, 78.4867), LatLng(17.5505, 78.5772), LatLng(17.9689, 79.5941), LatLng(18.0047, 79.5748)],
                width: 5,
              ),
            },
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xEFFFFFFF), Color(0xEAF2FFFF)],
                ),
                border: Border.all(color: const Color(0xCEDCE7FA)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x180F172A),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Wrap(
                  spacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Hyderabad'),
                      selected: _city == 'Hyderabad',
                      onSelected: (_) {
                        setState(() => _city = 'Hyderabad');
                        _load();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Warangal'),
                      selected: _city == 'Warangal',
                      onSelected: (_) {
                        setState(() => _city = 'Warangal');
                        _load();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xF8FFFFFF), Color(0xEAF3FFFF)],
                ),
                border: Border.all(color: const Color(0xCEDCE7FA)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A0F172A),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.radar, color: AppColors.primaryNavy, size: 16),
                        const SizedBox(width: 6),
                        Text(_route == null ? 'Bus No: ${_live.isNotEmpty ? Map<String, dynamic>.from(_live.first as Map)['bus_number'] : '--'}' : 'Bus No: ${_route!['bus_number'] ?? '--'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _route == null
                          ? (_live.isNotEmpty ? 'Route: ${Map<String, dynamic>.from(_live.first as Map)['source_city']} -> ${Map<String, dynamic>.from(_live.first as Map)['destination_city']}' : 'Route: --')
                          : 'Route: ${_route!['source_city']} -> ${_route!['destination_city']}',
                    ),
                    if (_stops.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Stops: ${_stops.length}'),
                    ],
                    Text(_loading ? 'Fetching live data...' : 'Active buses in $_city: ${_live.length}'),
                    if (_live.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      const Text('Live Buses', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      ..._live.take(3).map((entry) {
                        final bus = Map<String, dynamic>.from(entry as Map);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('${bus['bus_number']} • ${bus['source_city']} -> ${bus['destination_city']} • ${bus['speed'] ?? '--'} km/h'),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });
    try {
      final live = await _trackingApi.liveByCity(_city);
      Map<String, dynamic>? route;
      List<dynamic> stops = const [];
      final busId = AppSession.selectedBusId;
      if (busId != null && busId.isNotEmpty) {
        try {
          route = await _trackingApi.route(busId);
          stops = await _trackingApi.stops(busId);
        } catch (_) {
          // Keep map/live list as primary output even if route metadata fails.
        }
      }
      setState(() {
        _live = live;
        _route = route;
        _stops = stops;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }
}
