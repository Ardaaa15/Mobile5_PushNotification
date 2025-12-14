import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// CONTROLLERS
import 'controllers/auth_controller.dart';
import 'controllers/address_controllers.dart';
import 'controllers/theme_controller.dart';
import 'controllers/network_location_controller.dart';
import 'controllers/gps_location_controller.dart';
import 'controllers/location_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/notification_local_controller.dart';

// MODELS
import 'models/address.dart';
import 'models/app_user.dart';
import 'models/pending_operation.dart';

// PAGES
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/address_list_page.dart';
import 'pages/cart_page.dart';
import 'pages/product_list_page.dart';
import 'pages/promo_page.dart';
import 'pages/test_notification_page.dart';

// VIEWS
import 'views/product_view.dart';
import 'views/network_location_view.dart';
import 'views/gps_location_view.dart';
import 'views/live_location_view.dart';

// FIREBASE
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// LOCAL NOTIF SERVICE
import 'services/notification_service.dart';
import 'services/notification_local_service.dart';


// ================= BACKGROUND HANDLER =================
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final title = message.data['title'] ?? 'Notifikasi';
  final body = message.data['body'] ?? '';

  await NotificationLocalService.showNotification(
    title: title,
    body: body,
  );
}


// ======================= MAIN =========================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. BACKGROUND HANDLER
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 2. FIREBASE INIT
  await Firebase.initializeApp();

  // 3. AMBIL TOKEN FCM
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM TOKEN: $token");

  // 4. INIT NOTIFICATION
  await NotificationService.initializeLocalNotifications();
  await NotificationLocalService.initialize();

  // 5. HIVE INIT
  await Hive.initFlutter();
  Hive.registerAdapter(AddressAdapter());
  Hive.registerAdapter(AppUserAdapter());
  Hive.registerAdapter(PendingOperationAdapter());

  await Hive.openBox<Address>('addresses');
  await Hive.openBox<AppUser>('users');
  await Hive.openBox<PendingOperation>('pending_address_ops');
  await Hive.openBox('session');

  // 6. SUPABASE INIT
  await Supabase.initialize(
    url: 'https://njmiimhbcvypjxmrxaft.supabase.co',
    anonKey: 'eyJh......W1UXhY',
  );

  // 7. CONTROLLERS
  Get.put(AuthController());
  Get.put(AddressController());
  Get.put(NetworkLocationController());
  Get.put(GpsLocationController());
  Get.put(LocationController());
  Get.put(NotificationLocalController());
  Get.put(NotificationController());

  final themeController = ThemeController();
  await themeController.loadTheme();
  Get.put(themeController);

  runApp(const MyApp());
}


// ======================= APP ==========================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Toko Rian Farah',

          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFFEAF4FF),
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFF121212),
          ),

          themeMode:
              themeController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,

          initialRoute: '/login',

          getPages: [
            GetPage(name: '/login', page: () => LoginPage()),
            GetPage(name: '/register', page: () => RegisterPage()),
            GetPage(name: '/', page: () => const HomePage()),
            GetPage(name: '/addresses', page: () => const AddressListPage()),
            GetPage(name: '/cart', page: () => const CartPage()),
            GetPage(
              name: '/material',
              page: () => ProductListPage(category: 'material'),
            ),
            GetPage(
              name: '/sembako',
              page: () => ProductListPage(category: 'sembako'),
            ),
            GetPage(name: '/experiment', page: () => ProductView()),

            // LOCATION
            GetPage(name: '/network-location', page: () => NetworkLocationView()),
            GetPage(name: '/gps-location', page: () => GpsLocationView()),
            GetPage(name: '/live-location', page: () => LiveLocationView()),

            // PROMO PAGE
            GetPage(name: '/test-notification', page: () => TestNotificationPage()),
            GetPage(name: '/promo', page: () => PromoPage()),
          ],
        ));
  }
}
