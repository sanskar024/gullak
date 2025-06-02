import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/auth_controller.dart';
import 'package:hello_store/controllers/cart_controller.dart';

import 'package:hello_store/screens/login_screen2.dart';
import 'package:hello_store/screens/home_menu.dart';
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
   // Get.put(CartController());
    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Hello Stores',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home:
          (isLoggedIn)
              ? HomeMenu()
              : LoginScreen(), // Set your desired starting screen
    );
  }
}






