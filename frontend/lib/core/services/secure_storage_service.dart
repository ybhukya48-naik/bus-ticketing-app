import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const _userTokenKey = 'user_token';

  static Future<void> saveUserToken(String token) async {
    await _storage.write(key: _userTokenKey, value: token);
  }

  static Future<String?> readUserToken() async {
    return _storage.read(key: _userTokenKey);
  }

  static Future<void> clearUserToken() async {
    await _storage.delete(key: _userTokenKey);
  }
}
