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

// FIREBASE
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ================= BACKGROUND HANDLER =================
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
}

// ======================= MAIN =========================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // BACKGROUND HANDLER
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // FIREBASE INIT
  await Firebase.initializeApp();

  // FCM TOKEN
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM TOKEN: $token");

  // HIVE INIT
  await Hive.initFlutter();
  Hive.registerAdapter(AddressAdapter());
  Hive.registerAdapter(AppUserAdapter());
  Hive.registerAdapter(PendingOperationAdapter());

  await Hive.openBox<Address>('addresses');
  await Hive.openBox<AppUser>('users');
  await Hive.openBox<PendingOperation>('pending_address_ops');
  await Hive.openBox('session');

  // SUPABASE INIT
  await Supabase.initialize(
    url: 'https://njmiimhbcvypjxmrxaft.supabase.co',
    anonKey: 'eyJh......W1UXhY',
  );

  // CONTROLLERS
  Get.put(AuthController());
  Get.put(AddressController());
  Get.put(NetworkLocationController());
  Get.put(GpsLocationController());
  Get.put(LocationController());
  Get.put(NotificationController());

  final themeController = ThemeController();
  await themeController.loadTheme();
  Get.put(themeController);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Toko Rian Farah',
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

            // PROMO
            GetPage(name: '/promo', page: () => PromoPage()),
          ],
        ));
  }
}
