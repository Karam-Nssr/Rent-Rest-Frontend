import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rent_rest/services/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print("Title: ${message.notification?.title}");
  print("Body: ${message.notification?.body}");
  print("Payload: ${message.data}");
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();

    final FCMToken = await _firebaseMessaging.getToken();
    print('===============FCTToken=================: $FCMToken');

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      print("Foreground message: ${message.notification?.title}");
      LocalNotificationService.showNotification(message);
    });

    // When user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Notification clicked: ${message.data}");
      // Navigate to booking details page if needed
    });
  }
}