import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../core/services/app_session.dart';
import '../services/api_service.dart';

class BookingProvider extends ChangeNotifier {
  final ApiService _api;
  BookingProvider(this._api);

  bool loading = false;
  String? error;

  Future<bool> createBooking({
    required String passengerName,
    required int age,
    required String gender,
    required String email,
    required String phone,
  }) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final token = AppSession.userToken;
      final scheduleId = AppSession.selectedScheduleId;
      if (token == null || scheduleId == null) {
        throw Exception('Auth/session missing');
      }

      final booking = await _api.booking.createBooking(
        token: token,
        scheduleId: scheduleId,
        seats: AppSession.selectedSeats,
        passengers: [
          {
            'fullName': passengerName,
            'age': age,
            'gender': gender,
            'email': email,
            'phone': phone,
          }
        ],
        boardingPointId: AppSession.boardingPointId ?? '',
        droppingPointId: AppSession.droppingPointId ?? '',
        totalFare: AppSession.totalFare,
      );

      AppSession.bookingId = booking['booking_id']?.toString();
      return AppSession.bookingId != null;
    } catch (_) {
      error = 'Failed to create booking';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> payAndConfirm(String upiId) async {
    final token = AppSession.userToken;
    final bookingId = AppSession.bookingId;
    if (token == null || bookingId == null) {
      error = 'Please login and complete booking before payment';
      notifyListeners();
      return false;
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      final init = await _api.payment.initiatePayment(
        token: token,
        bookingId: bookingId,
        amount: AppSession.totalFare,
        upiId: upiId,
      );
      AppSession.paymentOrderId = init['paymentOrderId']?.toString();

      await _api.payment.verifyPayment(
        token: token,
        bookingId: bookingId,
        paymentStatus: 'success',
        providerOrderId: AppSession.paymentOrderId,
        providerPaymentId: 'pay_demo_${DateTime.now().millisecondsSinceEpoch}',
      );
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        error = data['message'].toString();
      } else {
        error = e.message ?? 'Payment failed';
      }
      return false;
    } catch (_) {
      error = 'Payment failed. Please retry';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
