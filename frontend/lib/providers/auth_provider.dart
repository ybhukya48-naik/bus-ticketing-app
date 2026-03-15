import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:dio/dio.dart';

import '../core/services/app_session.dart';
import '../core/services/secure_storage_service.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  AuthProvider(this._api);

  bool loading = false;
  String? error;

  String _mapError(Object e, String fallback) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return e.message ?? fallback;
    }
    return fallback;
  }

  void _applyUserProfile(Map<String, dynamic> data) {
    final user = Map<String, dynamic>.from((data['user'] ?? {}) as Map);
    AppSession.userId = user['id']?.toString();
    AppSession.userName = user['name']?.toString();
    AppSession.userEmail = user['email']?.toString();
    AppSession.userPhone = user['phoneNumber']?.toString();
    AppSession.userPhotoUrl = user['photoUrl']?.toString() ??
        user['avatar']?.toString() ??
        user['profilePicture']?.toString();
    AppSession.username = user['username']?.toString();
    AppSession.userCity = user['city']?.toString();
    final wb = user['walletBalance'];
    AppSession.userWalletBalance =
        wb is num ? wb.toDouble() : double.tryParse(wb?.toString() ?? '');
    final saved = user['savedPassengers'];
    if (saved is List) {
      AppSession.savedPassengers = saved
          .map((item) {
            if (item is Map) {
              return Map<String, dynamic>.from(item);
            }
            return <String, dynamic>{};
          })
          .where((item) => item.isNotEmpty)
          .toList();
    } else {
      AppSession.savedPassengers = [];
    }
  }

  void _applyUserPayloadFromAuth(Map<String, dynamic> authResponse) {
    final rawUser = authResponse['user'];
    if (rawUser is! Map) {
      return;
    }
    final user = Map<String, dynamic>.from(rawUser);
    AppSession.userId = user['id']?.toString();
    AppSession.userName =
        user['name']?.toString() ?? user['full_name']?.toString();
    AppSession.userEmail = user['email']?.toString();
    AppSession.userPhone =
        user['phoneNumber']?.toString() ?? user['phone']?.toString();
    AppSession.userPhotoUrl = user['photoUrl']?.toString() ??
        user['avatar']?.toString() ??
        user['picture']?.toString();
    AppSession.username = user['username']?.toString();
  }

  Future<void> hydrateSession() async {
    final token = AppSession.userToken;
    if (token == null || token.isEmpty) {
      return;
    }

    try {
      final me = await _api.auth.me(token);
      _applyUserProfile(me);
      notifyListeners();
    } catch (_) {
      // Keep token fallback behavior; profile can be refreshed on next auth success.
    }
  }

  Future<bool> loginWithPassword(
      {required String identifier, required String password}) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data =
          await _api.auth.login(identifier: identifier, password: password);
      AppSession.userToken = data['token']?.toString();
      _applyUserPayloadFromAuth(data);
      if (AppSession.userToken != null) {
        await SecureStorageService.saveUserToken(AppSession.userToken!);
        try {
          final me = await _api.auth.me(AppSession.userToken!);
          _applyUserProfile(me);
        } catch (_) {
          // Token is still valid for session; profile refresh can happen later.
        }
      }
      return AppSession.userToken != null;
    } catch (e) {
      error = _mapError(e, 'Invalid username/mobile or password');
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> registerWithPassword({
    required String username,
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.auth.register(
        username: username,
        name: name,
        email: email,
        password: password,
        phoneNumber: phone,
      );
      AppSession.userToken = data['token']?.toString();
      _applyUserPayloadFromAuth(data);
      if (AppSession.userToken != null) {
        await SecureStorageService.saveUserToken(AppSession.userToken!);
        try {
          final me = await _api.auth.me(AppSession.userToken!);
          _applyUserProfile(me);
        } catch (_) {
          // Token is still valid for session; profile refresh can happen later.
        }
      }
      return AppSession.userToken != null;
    } catch (e) {
      error = _mapError(e, 'Unable to create account');
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final account = await googleSignIn.signIn();
      if (account == null) {
        error = 'Google sign-in cancelled';
        return false;
      }
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        error = 'Google token not available';
        return false;
      }

      final data = await _api.auth.loginGoogle(idToken: idToken);
      AppSession.userToken = data['token']?.toString();
      _applyUserPayloadFromAuth(data);
      if (AppSession.userToken != null) {
        await SecureStorageService.saveUserToken(AppSession.userToken!);
        try {
          final me = await _api.auth.me(AppSession.userToken!);
          _applyUserProfile(me);
        } catch (_) {
          // Token is still valid for session; profile refresh can happen later.
        }
      }
      return AppSession.userToken != null;
    } catch (e) {
      error = _mapError(e, 'Google sign-in failed');
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> sendOtp(String phone) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await _api.auth.sendOtp(phone);
    } catch (e) {
      error = _mapError(e, 'Unable to send OTP');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.auth.verifyOtp(phone: phone, otp: otp);
      AppSession.userToken = data['token']?.toString();
      _applyUserPayloadFromAuth(data);
      if (AppSession.userToken != null) {
        await SecureStorageService.saveUserToken(AppSession.userToken!);
        try {
          final me = await _api.auth.me(AppSession.userToken!);
          _applyUserProfile(me);
        } catch (_) {
          // Token is still valid for session; profile refresh can happen later.
        }
      }
      return AppSession.userToken != null;
    } catch (e) {
      error = _mapError(e, 'OTP verification failed');
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    AppSession.userToken = null;
    AppSession.userId = null;
    AppSession.userName = null;
    AppSession.userEmail = null;
    AppSession.userPhone = null;
    AppSession.userPhotoUrl = null;
    AppSession.username = null;
    AppSession.userCity = null;
    AppSession.userWalletBalance = null;
    AppSession.savedPassengers = [];
    await SecureStorageService.clearUserToken();
    notifyListeners();
  }
}
