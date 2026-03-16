import 'package:flutter/foundation.dart';

class AppSession {
  static String? userToken;
  static String? userId;
  static String? userName;
  static String? userEmail;
  static String? userPhone;
  static String? userPhotoUrl;
  static String? username;
  static String? userCity;
  static double? userWalletBalance;
  static List<Map<String, dynamic>> savedPassengers = [];
  static String? adminToken;
  static bool loginSuggestionShown = false;
  static String source = 'Hyderabad';
  static String destination = 'Warangal';
  static String journeyDate = _today();
  static String? selectedScheduleId;
  static String? selectedBusId;
  static List<String> selectedSeats = [];
  static double totalFare = 0;
  static String? boardingPointId;
  static String? droppingPointId;
  static String? bookingId;
  static String? paymentOrderId;
  static String? pendingRouteAfterLogin;
  static String? selectedOperatorName;
  static String? selectedBusType;
  static String? selectedBusNumber;
  static String? selectedDepartureTime;
  static String? selectedArrivalTime;
  static List<Map<String, String>> recentIssues = [];
  static List<Map<String, String>> recentRoutes = [
    {'source': 'Warangal', 'destination': 'Hyderabad'},
    {'source': 'Hyderabad', 'destination': 'Warangal'},
  ];
  static final ValueNotifier<int?> homeTabRequest = ValueNotifier<int?>(null);

  static void requestHomeTab(int index) {
    homeTabRequest.value = index;
  }

  static void addRecentRoute(String sourceCity, String destinationCity) {
    final src = sourceCity.trim();
    final dst = destinationCity.trim();
    if (src.isEmpty || dst.isEmpty) {
      return;
    }

    recentRoutes.removeWhere(
      (item) =>
          (item['source'] ?? '').toLowerCase() == src.toLowerCase() &&
          (item['destination'] ?? '').toLowerCase() == dst.toLowerCase(),
    );
    recentRoutes.insert(0, {'source': src, 'destination': dst});
    if (recentRoutes.length > 3) {
      recentRoutes = recentRoutes.take(3).toList();
    }
  }

  static void addRecentIssue(String title, String detail) {
    final cleanTitle = title.trim();
    final cleanDetail = detail.trim();
    if (cleanTitle.isEmpty) {
      return;
    }
    recentIssues.insert(0, {
      'title': cleanTitle,
      'detail': cleanDetail,
      'time': DateTime.now().toIso8601String(),
    });
    if (recentIssues.length > 10) {
      recentIssues = recentIssues.take(10).toList();
    }
  }

  static String _today() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }
}
