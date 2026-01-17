import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:rent_rest/data/app_config_.dart';
import 'dart:convert';
import '../data/base_url.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(initSettings);

    // Create notification channel (REQUIRED for Android 8+)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'booking_channel',
      'Booking Updates',
      description: 'Notifications about booking updates',
      importance: Importance.high,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static void showNotification(RemoteMessage message) {
    print("🔔 [LOCAL] showNotification called");
    print("🔔 Title: ${message.notification?.title ?? message.data['title']}");
    print("🔔 Body: ${message.notification?.body ?? message.data['body']}");

    if (!AppConfig.enableFirebaseNotifications) return;

    final notification = message.notification;

    final title = notification?.title ?? message.data['title'];
    final body = notification?.body ?? message.data['body'];

    if (title == null || body == null) return;

    _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'booking_channel',
          'Booking Updates',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
        ),
      ),
    );
  }
}

Future<void> sendTokenToBackend(String fcmToken) async {
  const storage = FlutterSecureStorage();
  final jwt = await storage.read(key: "Token");

  if (jwt == null) return;

  final url = Uri.parse("${BaseUrl.base_url}api/fcm-token");

  await http.post(
    url,
    headers: {
      "Authorization": "Bearer $jwt",
      "Content-Type": "application/json",
    },
    body: jsonEncode({"token": fcmToken}),
  );
}
