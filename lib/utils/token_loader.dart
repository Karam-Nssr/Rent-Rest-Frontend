import 'package:flutter_secure_storage/flutter_secure_storage.dart';

Future<String?> loadToken() async {
  final storage = const FlutterSecureStorage();
  return await storage.read(key: "Token");
}