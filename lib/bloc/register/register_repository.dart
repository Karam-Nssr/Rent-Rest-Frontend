import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/base_url.dart';

class RegisterRepository {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  Future<void> register({
    required String email,
    required String password,
    required String role,
    required String firstName,
    required String lastName,
    required String phone,
    required DateTime birthday,
    required File userPhoto,
    required File idPhoto,
  }) async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("${BaseUrl.base_url}api/register"),
    );

    request.headers.addAll({
      "Accept": "application/json",
    });

    request.fields.addAll({
      'email': email,
      'password': password,
      'password_confirmation': password,
      'role': role,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'BirthDate': birthday.toIso8601String().substring(0, 10),
    });

    request.files.add(
      await http.MultipartFile.fromPath(
        "personal_image",
        userPhoto.path,
      ),
    );
    request.files.add(
      await http.MultipartFile.fromPath(
        "id_image",
        idPhoto.path,
      ),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    print("REGISTER STATUS: ${response.statusCode}");
    print("REGISTER BODY: $body");

    if (response.statusCode != 201) {
      throw Exception(body);
    }

    final decoded = jsonDecode(body);

    final token = decoded["Token"];
    if (token == null || token.toString().isEmpty) {
      throw Exception("Register succeeded but token was not returned");
    }

    await storage.write(
      key: "Token",
      value: token,
    );
  }
}
