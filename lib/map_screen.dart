import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/models/bus_stop.dart';
import 'package:bus_ticketing_app/services/api_config.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class MapScreen extends StatefulWidget {
  final Bus? bus;

  const MapScreen({super.key, this.bus});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<BusStop> _stops = [];
  bool _isLoading = false;

  final LatLng _center = const LatLng(17.3850, 78.4867); // Hyderabad coordinates

  @override
  void initState() {
    super.initState();
    if (widget.bus != null && widget.bus!.routeStopsOrder != null) {
      _fetchStops(widget.bus!.routeStopsOrder!);
    }
  }

  Future<void> _fetchStops(String stopsOrder) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/stops/batch?ids=$stopsOrder'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        List<BusStop> stops = data.map((json) => BusStop.fromJson(json)).toList();

        // Sort stops based on the original order string
        List<String> orderList = stopsOrder.split(',');
        stops.sort((a, b) {
          int indexA = orderList.indexOf(a.id.toString());
          int indexB = orderList.indexOf(b.id.toString());
          return indexA.compareTo(indexB);
        });

        setState(() {
          _stops = stops;
        });
      }
    } catch (e) {
      debugPrint('Error fetching stops: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    List<Marker> markers = [];
    List<LatLng> polylinePoints = [];

    for (int i = 0; i < _stops.length; i++) {
      final stop = _stops[i];
      final position = LatLng(stop.latitude, stop.longitude);
      polylinePoints.add(position);

      markers.add(
        Marker(
          point: position,
          width: 40,
          height: 40,
          child: Icon(
            Icons.location_on,
            color: i == 0 ? Colors.green : (i == _stops.length - 1 ? Colors.red : Colors.blue),
            size: 30,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.busRouteMap),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _stops.isNotEmpty 
                  ? LatLng(_stops[0].latitude, _stops[0].longitude) 
                  : _center,
              initialZoom: 12,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              if (polylinePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: polylinePoints,
                      color: Colors.blue,
                      strokeWidth: 4,
                    ),
                  ],
                ),
              MarkerLayer(markers: markers),
            ],
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
          if (_stops.isEmpty && !_isLoading)
            Center(child: Text(l10n.noStopsFound)),
        ],
      ),
    );
  }
}