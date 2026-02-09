import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class DriverLocationService {
  Timer? _timer;
  bool _isTracking = false;
  final String _busId;

  DriverLocationService(this._busId);

  bool get isTracking => _isTracking;

  Future<void> startTracking() async {
    if (_isTracking) return;

    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permissions are denied');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permissions are permanently denied');
      return;
    }

    _isTracking = true;
    
    // Send location every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
        );

        final url = Uri.parse('${ApiConfig.baseUrl}/buses/$_busId/location')
            .replace(queryParameters: {
          'latitude': position.latitude.toString(),
          'longitude': position.longitude.toString(),
        });

        final response = await http.put(url);

        if (response.statusCode == 200) {
          debugPrint('Location updated successfully: ${position.latitude}, ${position.longitude}');
        } else {
          debugPrint('Failed to update location. Status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('Error in driver tracking: $e');
      }
    });
  }

  void stopTracking() {
    _timer?.cancel();
    _isTracking = false;
    debugPrint('Driver tracking stopped.');
  }
}
