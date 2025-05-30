import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/auth_controller.dart';
import 'package:hello_store/notification_service.dart';
import 'package:hello_store/screens/login_screen2.dart';
import 'package:hello_store/screens/home_menu.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  await Firebase.initializeApp();
  await _checkNotificationPermission(); // Check permission on app start
  runApp(const App());
}

Future<void> _checkNotificationPermission() async {
  // Check if this is the first time the user is opening the app
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool? isFirstLaunch = prefs.getBool('isFirstLaunch');
  
  // If it's the first launch and notification permission hasn't been granted, ask for it
  if (isFirstLaunch == null || isFirstLaunch) {
    // Ask for notification permission
    bool permissionGranted = await _requestNotificationPermission();

    if (permissionGranted) {
      // Mark that the user has opened the app for the first time
      prefs.setBool('isFirstLaunch', false);
    }
  }
}

Future<bool> _requestNotificationPermission() async {
  // Request permission for notifications
  PermissionStatus status = await Permission.notification.request();
  
  if (status.isGranted) {
    // You can show test notifications now
    NotificationService.showNotification(
      id: 0,
      title: 'Notification Permission Granted',
      body: 'You will now receive notifications.',
    );
    return true;
  } else {
    // Optionally show a message that permission is required
    NotificationService.showNotification(
      id: 1,
      title: 'Notification Permission Denied',
      body: 'You have denied notification permission. You won\'t receive notifications.',
    );
    return false;
  }
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AuthController());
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






