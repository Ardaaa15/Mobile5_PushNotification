import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController {
  @override
  void onInit() {
    super.onInit();

    // =========== FOREGROUND ===========
    FirebaseMessaging.onMessage.listen((message) {
      NotificationService.showLocal(message);
      print("FOREGROUND DATA: ${message.data}");
    });

    // =========== BACKGROUND (APP MINIMIZED) ===========
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNavigation(message.data);
      print("BACKGROUND CLICK: ${message.data}");
    });

    // =========== TERMINATED ===========
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleNavigation(message.data);
        print("TERMINATED OPEN: ${message.data}");
      }
    });
  }

  void _handleNavigation(Map<String, dynamic> data) {
    if (data['type'] == 'promo') {
      Get.toNamed('/promo', arguments: data['promo_id']);
    }
  }
}
