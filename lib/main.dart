import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/auth_controller.dart';

import 'package:hello_store/controllers/cart_controller.dart';
import 'package:hello_store/controllers/homepage_controller.dart';
import 'package:hello_store/controllers/myorders_controller.dart';
import 'package:hello_store/controllers/payment_controller.dart';
import 'package:hello_store/screens/CheckOutScreen.dart';
import 'package:hello_store/screens/address_screen.dart';
import 'package:hello_store/screens/category_product.dart';
import 'package:hello_store/screens/coupon_screen.dart';

//import 'package:hello_store/screens/login_screen2.dart';
import 'package:hello_store/screens/home_menu.dart';
import 'package:hello_store/screens/login_screen.dart';
import 'package:hello_store/screens/login_screen2.dart';
import 'package:hello_store/screens/my_orders_screen.dart';

//import 'package:hello_store/notification_service.dart';
import 'package:hello_store/screens/home_menu.dart';
import 'package:hello_store/screens/otp_screen.dart';
import 'package:hello_store/screens/signup_screen2.dart';
import 'package:hello_store/screens/splash_screen.dart';
import 'package:hello_store/screens/verify_email_screen.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await NotificationService.initialize();
  await Firebase.initializeApp();
  //await _checkNotificationPermission(); // Check permission on app start
  runApp(const App());
}




class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AuthController());
    Get.put(HomePageController());
    Get.put(MyOrdersController());
   // Get.put(CartController());
    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Hello Stores',
      theme: ThemeData(primarySwatch: Colors.deepPurple),

      home:
          (isLoggedIn)
             ? //CheckoutScreen()
             HomeMenu()
         // VerifyEmailScreen()
           :
        SignUpScreen2() // Set your desired starting screen

      //SplashScreen(),

    );
  }
}






