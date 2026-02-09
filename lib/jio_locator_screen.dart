import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bus_ticketing_app/services/bus_service.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class JioLocatorScreen extends StatefulWidget {
  const JioLocatorScreen({super.key});

  @override
  State<JioLocatorScreen> createState() => _JioLocatorScreenState();
}

class _JioLocatorScreenState extends State<JioLocatorScreen> {
  final MapController _mapController = MapController();
  LatLng _currentPosition = const LatLng(17.3850, 78.4867); // Default Hyderabad
  List<Bus> _nearbyBuses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _fetchNearbyBuses();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    final position = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
      _mapController.move(_currentPosition, 14);
    }
  }

  Future<void> _fetchNearbyBuses() async {
    try {
      final buses = await BusService().fetchBuses();
      if (mounted) {
        setState(() {
          _nearbyBuses = buses.where((b) => b.latitude != null && b.longitude != null).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching nearby buses: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.jioLocator, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0054A6), // Jio Blue
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
              ),
              MarkerLayer(
                markers: [
                  // User Marker
                  Marker(
                    point: _currentPosition,
                    width: 60,
                    height: 60,
                    child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
                  ),
                  // Bus Markers
                  ..._nearbyBuses.map((bus) => Marker(
                    point: LatLng(bus.latitude!, bus.longitude!),
                    width: 80,
                    height: 80,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Bus ${bus.busNumber}: ${bus.route}')),
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: const [BoxShadow(blurRadius: 2)],
                            ),
                            child: Text(bus.busNumber, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          const Icon(Icons.directions_bus, color: Color(0xFF0054A6), size: 30),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: _determinePosition,
              backgroundColor: const Color(0xFF0054A6),
              child: const Icon(Icons.gps_fixed, color: Colors.white),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(l10n.searchBusesHint, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
