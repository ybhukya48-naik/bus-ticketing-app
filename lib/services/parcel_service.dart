import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bus_ticketing_app/models/parcel.dart';
import 'package:bus_ticketing_app/services/api_config.dart';

class ParcelService {
  Future<Parcel> bookParcel(Parcel parcel, String token) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/parcels/book'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(parcel.toJson()),
    );

    if (response.statusCode == 200) {
      return Parcel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to book parcel: ${response.body}');
    }
  }

  Future<List<Parcel>> fetchParcelHistory(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/parcels/history'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => Parcel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch parcel history');
    }
  }

  Future<Parcel> trackParcel(String trackingNumber) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/parcels/track/$trackingNumber'),
    );

    if (response.statusCode == 200) {
      return Parcel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Parcel not found');
    }
  }
}
