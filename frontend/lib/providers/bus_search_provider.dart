import 'package:flutter/material.dart';

import '../core/services/app_session.dart';
import '../services/api_service.dart';

class BusSearchProvider extends ChangeNotifier {
  final ApiService _api;
  BusSearchProvider(this._api);

  bool loading = false;
  String? error;
  List<dynamic> results = const [];
  List<Map<String, String>> suggestions = const [];

  Future<void> searchBuses(
      {required String source,
      required String destination,
      required String journeyDate}) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      AppSession.source = source;
      AppSession.destination = destination;
      AppSession.journeyDate = journeyDate;
      results = await _api.bus.search(
          source: source, destination: destination, journeyDate: journeyDate);
      if (results.isEmpty) {
        suggestions = await _api.bus.routeSuggestions();
      } else {
        suggestions = const [];
      }
    } catch (_) {
      error = 'Could not load buses';
      results = const [];
      suggestions = const [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
