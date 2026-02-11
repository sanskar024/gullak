import 'package:HSCustomerDemo/kalki/home_screen.dart';
import 'package:HSCustomerDemo/screens/home/home_page2.dart';
import 'package:HSCustomerDemo/screens/home/new_home_screen.dart';
import 'package:HSCustomerDemo/screens/login/signup_screen_email.dart';
import 'package:HSCustomerDemo/screens/payment/checkoutscreen.dart';
import 'package:HSCustomerDemo/services/notification_services.dart';
import 'package:HSCustomerDemo/utils/app_theme_controller.dart';
import 'package:HSCustomerDemo/widgets/missing_details_entry_popup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/auth_controller.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/controllers/myorders_controller.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'controllers/payment_controller.dart';
import 'controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/constants.dart';
import 'package:get_storage/get_storage.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await dotenv.load(fileName: ".env.dev");

  // Hide status & navigation bars (immersive mode)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
  //   statusBarColor: Colors.white, // white background
  //   statusBarIconBrightness: Brightness.dark, // dark icons for visibility
  //   statusBarBrightness: Brightness.light, // for iOS compatibility
  // ));
  //await NotificationService.initialize();
  await Firebase.initializeApp();
  // await NotificationService.initializeNotification();
  await Supabase.initialize(
      url: 'https://fteuqpjrypixwlmwkixb.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ0ZXVxcGpyeXBpeHdsbXdraXhiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQxMjE3ODIsImV4cCI6MjA2OTY5Nzc4Mn0.zbERBZ7SCO-3v1uIDVdYb4P1MfOsJuoEjV-i6l-ipIQ'
      //'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd3dnhncXlmd2ZtZGZ3enZoeHJ1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM3ODEyOTAsImV4cCI6MjA2OTM1NzI5MH0.-FoQb0mF_6x8zUzlkAj4a9ha4ecl-CKBLU_wxyruCII',
      );
  //await _checkNotificationPermission(); // Check permission on app start

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CartController());
    Get.put(AppScreenController());
    Get.put(AuthController());
    Get.put(HomePageController());
    Get.put(MyOrdersController());
    Get.put<PaymentController>(PaymentController());
    Get.put(StoreNameController()); // Store name controller for editable store name

    // NEW: theme controller
    final themeController = Get.put<AppThemeController>(AppThemeController());
    // Apply Gullak theme by default on app startup
    themeController.applyGullak();

    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    return Obx(
      () => GetMaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Cluck And Egg',
        theme: themeController.currentTheme.value, // 🔥 use active theme
        home: isLoggedIn ? HomeMenu() : SignUpScreen3Email(),
      ),
    );
  }
}
