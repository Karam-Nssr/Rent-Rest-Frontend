import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rent_rest/data/base_url.dart';
import 'package:rent_rest/models/profile_model.dart';

Future<ProfileModel?> fetchUserProfile(int userId, String token) async {
  final url = "${BaseUrl.base_url}api/getUserInfo/$userId";
  print("DEBUG: Fetching profile from $url");

  final res = await http.get(
    Uri.parse(url),
    headers: {"Authorization": "Bearer $token"},
  );

  print("DEBUG: status = ${res.statusCode}");
  print("DEBUG: body = ${res.body}");

  if (res.statusCode == 200) {
    final data = jsonDecode(res.body);
    return ProfileModel.fromJson(data);
  }

  return null;
}
