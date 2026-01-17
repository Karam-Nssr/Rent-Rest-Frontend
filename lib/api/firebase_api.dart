import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rent_rest/firebase_options.dart';
import 'package:rent_rest/services/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print("🌙 handleBackgroundMessage fired");
  print("🌙 BG message.data = ${message.data}");
  print("🌙 BG message.notification = ${message.notification}");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  LocalNotificationService.showNotification(message);

  print("🌙 after BG showNotification");
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    print("🟡 [FCM] Requesting permission...");
    await _firebaseMessaging.requestPermission();

    final token = await _firebaseMessaging.getToken();
    print("🟢 [FCM] Token: $token");

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    print("🟣 [FCM] Background handler registered");

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      print("🟠 [FCM] Foreground message received");
      print("🟠 Title: ${message.notification?.title}");
      print("🟠 Body: ${message.notification?.body}");
      print("🟠 Data: ${message.data}");
    });

    // When user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("🔵 [FCM] Notification tapped");
      print("🔵 Data: ${message.data}");
    });

    // App opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        print("🟣 [FCM] App opened from terminated by notification");
        print("🟣 Data: ${message.data}");
      }
    });

    // Token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print("🟢 [FCM] Token refreshed: $newToken");
    });
  }
}
