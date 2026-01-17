import 'dart:convert';
import '../../data/base_url.dart';
import 'package:http/http.dart' as http;

import 'package:rent_rest/data/apartment_details_data.dart';

Future<ApartmentDetailsData> fetchApartmentDetails(int id, String token) async {
  final response = await http.get(
    Uri.parse("${BaseUrl.base_url}api/apartment/$id"),
    headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = json.decode(response.body);
    return ApartmentDetailsData.fromJson(jsonData['data']);
  } else {
    throw Exception("Failed to load apartment details");
  }
}
