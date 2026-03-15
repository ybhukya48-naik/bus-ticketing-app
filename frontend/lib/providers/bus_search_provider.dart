import 'package:flutter/material.dart';

import '../core/services/app_session.dart';
import '../services/api_service.dart';

class BusSearchProvider extends ChangeNotifier {
  final ApiService _api;
  BusSearchProvider(this._api);

  bool loading = false;
  String? error;
  List<dynamic> results = const [];

  Future<void> searchBuses({required String source, required String destination, required String journeyDate}) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      AppSession.source = source;
      AppSession.destination = destination;
      AppSession.journeyDate = journeyDate;
      results = await _api.bus.search(source: source, destination: destination, journeyDate: journeyDate);
    } catch (_) {
      error = 'Could not load buses';
      results = const [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
