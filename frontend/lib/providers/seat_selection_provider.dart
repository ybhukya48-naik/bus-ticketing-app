import 'package:flutter/material.dart';

import '../core/services/app_session.dart';
import '../services/api_service.dart';

class SeatSelectionProvider extends ChangeNotifier {
  final ApiService _api;
  SeatSelectionProvider(this._api);

  bool loading = false;
  String? error;
  Map<String, dynamic> layout = const {'decks': {'lower': [], 'upper': []}};
  final Set<String> selectedSeats = {};

  List<dynamic> get lowerDeck => List<dynamic>.from((layout['decks']?['lower'] ?? []) as List);
  List<dynamic> get upperDeck => List<dynamic>.from((layout['decks']?['upper'] ?? []) as List);

  double get totalFare {
    double sum = 0;
    for (final deck in [lowerDeck, upperDeck]) {
      for (final seat in deck) {
        final map = Map<String, dynamic>.from(seat as Map);
        if (selectedSeats.contains(map['seat_id']?.toString())) {
          sum += (map['price'] as num?)?.toDouble() ?? 0;
        }
      }
    }
    return sum;
  }

  Future<void> loadLayout(String scheduleId) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      layout = await _api.bus.seats(scheduleId);
    } catch (_) {
      error = 'Unable to load seats';
      layout = const {'decks': {'lower': [], 'upper': []}};
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void toggleSeat(String seatId, String status) {
    if (status != 'available' && status != 'female_reserved') {
      return;
    }

    if (selectedSeats.contains(seatId)) {
      selectedSeats.remove(seatId);
    } else {
      selectedSeats.add(seatId);
    }
    notifyListeners();
  }

  Future<bool> lockSelectedSeats() async {
    final token = AppSession.userToken;
    final scheduleId = AppSession.selectedScheduleId;
    if (token == null || scheduleId == null || selectedSeats.isEmpty) {
      return false;
    }

    try {
      final response = await _api.booking.lockSeats(
        token: token,
        scheduleId: scheduleId,
        seats: selectedSeats.toList(),
      );
      final locked = response['locked'] == true;
      if (locked) {
        AppSession.selectedSeats = selectedSeats.toList();
        AppSession.totalFare = totalFare;
      }
      return locked;
    } catch (_) {
      error = 'Selected seats are no longer available';
      notifyListeners();
      return false;
    }
  }
}
