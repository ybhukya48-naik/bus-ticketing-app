import 'dart:async';

import 'package:flutter/material.dart';

import '../core/services/tracking_socket_service.dart';
import '../services/api_service.dart';

class TrackingProvider extends ChangeNotifier {
  final ApiService _api;
  final TrackingSocketService _socket = TrackingSocketService();

  TrackingProvider(this._api);

  bool loading = false;
  List<dynamic> live = const [];
  Map<String, dynamic>? selectedBusTracking;
  Timer? _poller;

  Future<void> loadLive(String city) async {
    loading = true;
    notifyListeners();
    try {
      live = await _api.tracking.liveByCity(city);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> watchBus(String busId) async {
    selectedBusTracking = await _api.tracking.busTracking(busId);
    notifyListeners();

    _socket.connect(
      busId: busId,
      onUpdate: (data) {
        selectedBusTracking = data;
        notifyListeners();
      },
    );

    _poller?.cancel();
    _poller = Timer.periodic(const Duration(seconds: 20), (_) async {
      selectedBusTracking = await _api.tracking.busTracking(busId);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _socket.disconnect();
    _poller?.cancel();
    super.dispose();
  }
}
