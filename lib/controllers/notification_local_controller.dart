import 'package:get/get.dart';
import '../services/notification_local_service.dart';

class NotificationLocalController extends GetxController {
  Future<void> sendTestNotification({String payload = "test"}) async {
    await NotificationLocalService.showNotification(
      title: "🎁 Kejutan Spesial Buat Kamu! (Lokal)",
      body: "Promo spesial ini cuma buat kamu!",
      payload: payload, 
    );
  }
}
