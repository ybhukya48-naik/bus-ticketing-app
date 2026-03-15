import 'package:dio/dio.dart';

import '../network/api_client.dart';

class WalletApiService {
  Future<Map<String, dynamic>> balance(String token) async {
    final response = await ApiClient.dio.get('/wallet/balance',
        options: Options(headers: {'Authorization': 'Bearer $token'}));
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> history(String token) async {
    final response = await ApiClient.dio.get('/wallet/transactions',
        options: Options(headers: {'Authorization': 'Bearer $token'}));
    final map = Map<String, dynamic>.from(response.data as Map);
    return List<dynamic>.from(map['history'] ?? []);
  }

  Future<Map<String, dynamic>> addMoney({
    required String token,
    required double amount,
  }) async {
    final response = await ApiClient.dio.post(
      '/wallet/add-money',
      data: {'amount': amount},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}
