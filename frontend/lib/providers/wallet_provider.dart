import 'package:flutter/material.dart';

import '../core/services/app_session.dart';
import '../services/api_service.dart';

class WalletProvider extends ChangeNotifier {
  final ApiService _api;
  WalletProvider(this._api);

  bool loading = false;
  Map<String, dynamic>? wallet;

  void clear() {
    wallet = null;
    loading = false;
    notifyListeners();
  }

  Future<void> load() async {
    final token = AppSession.userToken;
    if (token == null) {
      wallet = null;
      loading = false;
      notifyListeners();
      return;
    }

    loading = true;
    notifyListeners();
    try {
      wallet = await _api.wallet.balance(token);
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
