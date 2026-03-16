import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../core/services/app_session.dart';
import '../core/services/secure_storage_service.dart';
import '../services/api_service.dart';

class WalletProvider extends ChangeNotifier {
  final ApiService _api;
  WalletProvider(this._api);

  bool loading = false;
  Map<String, dynamic>? wallet;
  List<dynamic> history = const [];

  void _syncSessionBalance() {
    final b = wallet?['balance'];
    AppSession.userWalletBalance =
        b is num ? b.toDouble() : double.tryParse(b?.toString() ?? '');
  }

  void clear() {
    wallet = null;
    history = const [];
    loading = false;
    notifyListeners();
  }

  Future<void> load() async {
    final token = AppSession.userToken;
    if (token == null) {
      wallet = null;
      history = const [];
      loading = false;
      notifyListeners();
      return;
    }

    loading = true;
    notifyListeners();
    try {
      wallet = await _api.wallet.balance(token);
      history = await _api.wallet.history(token);
      _syncSessionBalance();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearSessionToken();
      }
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addMoney(double amount) async {
    final token = AppSession.userToken;
    if (token == null) {
      return;
    }
    loading = true;
    notifyListeners();
    try {
      await _api.wallet.addMoney(token: token, amount: amount);
      wallet = await _api.wallet.balance(token);
      history = await _api.wallet.history(token);
      _syncSessionBalance();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearSessionToken();
        throw Exception('Session expired. Please login again.');
      }
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _clearSessionToken() async {
    AppSession.userToken = null;
    AppSession.userId = null;
    AppSession.userName = null;
    AppSession.userEmail = null;
    AppSession.userPhone = null;
    AppSession.userPhotoUrl = null;
    AppSession.username = null;
    AppSession.userCity = null;
    AppSession.userWalletBalance = null;
    await SecureStorageService.clearUserToken();
    clear();
  }
}
