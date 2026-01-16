import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storage = FlutterSecureStorage();

Future<int?> loadUserId() async {
  final idString = await storage.read(key: "userId");
  return int.tryParse(idString ?? "");
}
