import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future initializeLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        final data = response.payload;
        if (data != null) {
          Get.toNamed('/promo', arguments: data);
        }
      },
    );
  }

  static Future showLocal(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'promo_channel',
      'Promo Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notif'),
    );

    await _plugin.show(
      0,
      message.notification?.title ?? "Promo Baru!",
      message.notification?.body ?? "",
      const NotificationDetails(android: androidDetails),
      payload: message.data['promo_id'],
    );
  }
}
