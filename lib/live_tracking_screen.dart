import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/services/bus_service.dart';
import 'package:bus_ticketing_app/services/driver_location_service.dart';
import 'package:bus_ticketing_app/jio_locator_screen.dart';
import 'package:bus_ticketing_app/models/bus_stop.dart';
import 'package:bus_ticketing_app/services/stop_service.dart';

class LiveTrackingScreen extends StatefulWidget {
  final Bus bus;
  const LiveTrackingScreen({super.key, required this.bus});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  Timer? _timer;
  final BusService _busService = BusService();
  late DriverLocationService _driverService;
  late Bus _currentBus;
  List<Bus> _otherBuses = [];
  List<BusStop> _stops = [];
  bool _isDriverMode = false;
  bool _hasNotifiedArrival = false;
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // Initial position
  late LatLng _busPosition;
  double _rotation = 0;
  
  // Animation controller for smooth marker movement
  late AnimationController _animationController;
  Animation<double>? _animation;

  List<LatLng> _routePoints = [];
  String _eta = '';
  String _distance = '...';

  @override
  void initState() {
    super.initState();
    _currentBus = widget.bus;
    _driverService = DriverLocationService(_currentBus.id);
    _busPosition = LatLng(
      _currentBus.latitude ?? 17.3850, 
      _currentBus.longitude ?? 78.4867
    );
    
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _initNotifications();
    _fetchStops();
    _startLiveTracking();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_eta.isEmpty) {
      _eta = AppLocalizations.of(context)!.calculating;
    }
  }

  Future<void> _fetchStops() async {
    if (_currentBus.routeStopsOrder == null || _currentBus.routeStopsOrder!.isEmpty) return;
    
    try {
      final stops = await StopService().fetchStopsByIds(_currentBus.routeStopsOrder!);
      setState(() {
        _stops = stops;
      });
      // After fetching stops, update the route with the actual destination
      _fetchRoute();
    } catch (e) {
      debugPrint('Error fetching stops: $e');
    }
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );

    // Request notification permissions for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> _showArrivalNotification(String busNumber) async {
    final l10n = AppLocalizations.of(context)!;
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'bus_arrival_channel',
      'Bus Arrival',
      channelDescription: 'Notifications for bus arrival',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _notificationsPlugin.show(
      id: math.Random().nextInt(100000),
      title: l10n.busArrivingSoon,
      body: l10n.busArrivingDesc(busNumber),
      notificationDetails: platformChannelSpecifics,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _driverService.stopTracking();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleDriverMode() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isDriverMode = !_isDriverMode;
    });

    if (_isDriverMode) {
      await _driverService.startTracking();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.driverModeEnabled)),
      );
    } else {
      _driverService.stopTracking();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.driverModeDisabled)),
      );
    }
  }

  Future<void> _fetchRoute() async {
    if (_stops.isEmpty) return;
    
    final destination = LatLng(_stops.last.latitude, _stops.last.longitude);
    
    try {
      // For web, we prioritize showing the direct connection if OSRM is blocked or slow
      if (kIsWeb) {
        setState(() {
          _routePoints = [_busPosition, destination];
        });
      }

      final url = 'https://router.project-osrm.org/route/v1/driving/'
          '${_busPosition.longitude},${_busPosition.latitude};'
          '${destination.longitude},${destination.latitude}'
          '?overview=full&geometries=polyline';

      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final encodedPolyline = data['routes'][0]['geometry'];
          final duration = data['routes'][0]['duration']; // in seconds
          final distance = data['routes'][0]['distance']; // in meters
          
          if (mounted) {
            setState(() {
              _routePoints = _decodePolyline(encodedPolyline);
              _eta = '${(duration / 60).toStringAsFixed(0)} mins';
              _distance = '${(distance / 1000).toStringAsFixed(1)} km';
            });
          }
          return;
        }
      }
      
      // Fallback if OSRM fails
      _setFallbackRoute(destination);
      
    } catch (e) {
      debugPrint('Error fetching route: $e');
      _setFallbackRoute(destination);
    }
  }

  void _setFallbackRoute(LatLng destination) {
    if (mounted) {
      setState(() {
        _routePoints = [_busPosition, destination];
        // Rough estimate for ETA: 1 min per km + 5 mins base
        final dist = const Distance().as(LengthUnit.Meter, _busPosition, destination);
        _distance = '${(dist / 1000).toStringAsFixed(1)} km';
        _eta = '${((dist / 1000) * 2 + 5).toStringAsFixed(0)} mins';
      });
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  double _calculateRotation(LatLng start, LatLng end) {
    double lat1 = start.latitude * math.pi / 180;
    double lon1 = start.longitude * math.pi / 180;
    double lat2 = end.latitude * math.pi / 180;
    double lon2 = end.longitude * math.pi / 180;

    double dLon = lon2 - lon1;
    double y = math.sin(dLon) * math.cos(lat2);
    double x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    
    double radians = math.atan2(y, x);
    return (radians * 180 / math.pi + 360) % 360;
  }

  void _animateMarker(LatLng targetPosition) {
    final startPosition = _busPosition;
    _rotation = _calculateRotation(startPosition, targetPosition);
    
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut)
    )..addListener(() {
      if (_animation != null) {
        final t = _animation!.value;
        final lat = startPosition.latitude + (targetPosition.latitude - startPosition.latitude) * t;
        final lng = startPosition.longitude + (targetPosition.longitude - startPosition.longitude) * t;
        
        setState(() {
          _busPosition = LatLng(lat, lng);
        });
        
        _mapController.move(_busPosition, _mapController.camera.zoom);
      }
    });

    _animationController.forward(from: 0);
  }

  void _startLiveTracking() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        // Fetch current bus details
        final updatedBus = await _busService.fetchBusById(int.parse(_currentBus.id));
        if (updatedBus.latitude != null && updatedBus.longitude != null) {
          final newPosition = LatLng(updatedBus.latitude!, updatedBus.longitude!);
          
          if (newPosition.latitude != _busPosition.latitude || newPosition.longitude != _busPosition.longitude) {
            _animateMarker(newPosition);
            setState(() {
              _currentBus = updatedBus;
            });

            // Geo-fencing check (e.g., if within 500m of destination stop)
            if (_stops.isNotEmpty && !_hasNotifiedArrival) {
              final destination = LatLng(_stops.last.latitude, _stops.last.longitude);
              final double distanceToDest = const Distance().as(
                LengthUnit.Meter,
                newPosition,
                destination,
              );
              
              if (distanceToDest < 500) {
                _showArrivalNotification(_currentBus.busNumber);
                _hasNotifiedArrival = true;
              }
            }
          }
        }

        // Fetch other buses on the same route
        final allBuses = await _busService.fetchBuses();
        setState(() {
          _otherBuses = allBuses
              .where((b) => b.id != _currentBus.id && 
                           b.route == _currentBus.route && // Same route filter
                           b.latitude != null && 
                           b.longitude != null)
              .toList();
        });
      } catch (e) {
        debugPrint('Error fetching bus locations: $e');
      }
    });
  }

  int _getNextStopIndex() {
    if (_stops.isEmpty) return -1;
    
    int closestIndex = 0;
    double minDistance = double.infinity;
    
    for (int i = 0; i < _stops.length; i++) {
      final stopPos = LatLng(_stops[i].latitude, _stops[i].longitude);
      final distance = const Distance().as(LengthUnit.Meter, _busPosition, stopPos);
      
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    
    // If the closest stop is very close (e.g. < 100m), we might be AT it or just passed it.
    // For simplicity, we'll say the "next" stop is the closest one, 
    // but if we are moving towards the end, we can be more precise.
    return closestIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.liveTrackingTitle(_currentBus.busNumber)),
        backgroundColor: const Color(0xFF6200EE),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const JioLocatorScreen()),
              );
            },
            tooltip: 'Jio Locator',
          ),
          IconButton(
            icon: Icon(_isDriverMode ? Icons.stop_circle : Icons.play_circle_fill),
            onPressed: _toggleDriverMode,
            tooltip: _isDriverMode ? l10n.stopDriverMode : l10n.startDriverMode,
            color: _isDriverMode ? Colors.red : Colors.greenAccent,
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _shareLocation,
            tooltip: 'Share Live Location',
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _busPosition,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.bus.tracker',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      color: const Color(0xFF6200EE).withValues(alpha: 0.7),
                      strokeWidth: 5.0,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  // Stops Markers
                  ..._stops.asMap().entries.map((entry) {
                    final index = entry.key;
                    final stop = entry.value;
                    final nextStopIndex = _getNextStopIndex();
                    final isPassed = index < nextStopIndex;
                    final isNext = index == nextStopIndex;

                    return Marker(
                      point: LatLng(stop.latitude, stop.longitude),
                      width: 100,
                      height: 60,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isPassed ? Colors.grey.shade200 : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: isPassed ? Colors.transparent : Colors.black12, 
                                  blurRadius: 4
                                )
                              ],
                              border: isNext ? Border.all(color: const Color(0xFF6200EE), width: 1.5) : null,
                            ),
                            child: Text(
                              stop.stopName,
                              style: TextStyle(
                                fontSize: 8, 
                                fontWeight: FontWeight.bold,
                                color: isPassed ? Colors.grey : Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Icon(
                            isPassed ? Icons.check_circle_outline_rounded : Icons.location_on, 
                            color: isPassed ? Colors.grey : (isNext ? const Color(0xFF6200EE) : Colors.blue), 
                            size: isNext ? 28 : 24,
                          ),
                        ],
                      ),
                    );
                  }),
                  // Current Bus Marker
                  Marker(
                    point: _busPosition,
                    width: 80,
                    height: 80,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6200EE),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                          ),
                          child: Text(
                            _currentBus.busNumber,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Transform.rotate(
                          angle: _rotation * math.pi / 180,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(
                              Icons.directions_bus_rounded,
                              color: Color(0xFF6200EE),
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Other Buses Markers
                  ..._otherBuses.map((bus) => Marker(
                    point: LatLng(bus.latitude!, bus.longitude!),
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.directions_bus,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          // Modern ETA Card
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _buildInfoCard(context),
          ),
          // Recenter Button
          Positioned(
            right: 20,
            bottom: 180,
            child: FloatingActionButton.small(
              heroTag: 'recenter',
              backgroundColor: Colors.white,
              onPressed: () => _mapController.move(_busPosition, 14.0),
              child: const Icon(Icons.my_location, color: Color(0xFF6200EE)),
            ),
          ),
          // SOS Button
          Positioned(
            left: 20,
            bottom: 180,
            child: FloatingActionButton.extended(
              heroTag: 'sos',
              backgroundColor: Colors.red,
              onPressed: _triggerSOS,
              icon: const Icon(Icons.sos, color: Colors.white),
              label: Text(
                AppLocalizations.of(context)!.sos,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nextStopIndex = _getNextStopIndex();
    final nextStop = nextStopIndex != -1 ? _stops[nextStopIndex] : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6200EE).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.timer_outlined, color: Color(0xFF6200EE)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.estimatedArrival,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      _eta,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.distanceLabel,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    _distance,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          if (nextStop != null) ...[
            const Divider(height: 32),
            Row(
              children: [
                const Icon(Icons.next_plan_outlined, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Text(
                  l10n.nextStopLabel,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                Expanded(
                  child: Text(
                    nextStop.stopName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _stops.isEmpty ? 0 : (nextStopIndex + 1) / _stops.length,
              backgroundColor: Colors.grey.shade100,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6200EE)),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  void _shareLocation() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.liveLocationCopied),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _triggerSOS() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red),
            const SizedBox(width: 10),
            Text(AppLocalizations.of(context)!.emergencySos),
          ],
        ),
        content: Text(AppLocalizations.of(context)!.sosConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processSOS();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(AppLocalizations.of(context)!.triggerSos),
          ),
        ],
      ),
    );
  }

  void _processSOS() {
    // Simulate SOS signal sending
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emergency_share, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.sosAlertActive,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.sosHelpOnWay,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(AppLocalizations.of(context)!.dismiss),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
