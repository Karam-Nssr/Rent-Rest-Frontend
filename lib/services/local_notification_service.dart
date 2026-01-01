import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static void init() {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    _notificationsPlugin.initialize(initSettings);
  }

  static void showNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _notificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'booking_channel',
          'Booking Updates',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}