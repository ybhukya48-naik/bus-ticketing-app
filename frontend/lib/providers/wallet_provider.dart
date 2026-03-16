import 'package:flutter/material.dart';

import '../core/services/app_session.dart';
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
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
