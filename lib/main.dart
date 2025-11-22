import 'dart:io';

import 'package:cluckandegg/screens/invoice.dart';
import 'package:cluckandegg/screens/invoice_screen.dart';
import 'package:cluckandegg/screens/signup_screen_email.dart';
import 'package:cluckandegg/screens/wallet_screen.dart';
import 'package:cluckandegg/services/notification_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:cluckandegg/controllers/auth_controller.dart';
import 'package:cluckandegg/controllers/cart_controller.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/controllers/myorders_controller.dart';
import 'package:cluckandegg/screens/home_menu.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'controllers/payment_controller.dart';


final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
<<<<<<< HEAD
=======
void setupFirebaseMessagingListeners() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📩 Foreground message received:');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('🚀 Notification opened: ${message.notification?.title}');
  });
}

Future<void> _getFCMToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Ask for permission (important on Android 13+ and iOS)
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {

     if (Platform.isIOS) {
    String? apnsToken = await messaging.getAPNSToken();

    // APNs token may take a moment — wait until available
    while (apnsToken == null) {
      print("⏳ Waiting for APNs token...");
      await Future.delayed(const Duration(milliseconds: 300));
      apnsToken = await messaging.getAPNSToken();
    }

    print("📲 APNs Token: $apnsToken");
  }
    // ✅ Get the FCM registration token
    String? token = await messaging.getToken();
    print('✅ FCM Token: $token');
  // Optional: If you want to auto-update FCM tokens
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    print("♻️ Token refreshed: $newToken");
  });

    // Optionally send this token to your backend or Supabase
  } else {
    print('⚠️ Notification permission not granted');
  }
}
>>>>>>> c9960376f305995b9828e23b27431676837c7eb4
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
   await dotenv.load(fileName: ".env.dev");

  // Hide status & navigation bars (immersive mode)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.white, // white background
    statusBarIconBrightness: Brightness.dark, // dark icons for visibility
    statusBarBrightness: Brightness.light, // for iOS compatibility
  ));
  //await NotificationService.initialize();
  await Firebase.initializeApp();
<<<<<<< HEAD
  await NotificationService.initializeNotification();
=======
  // await _getFCMToken();
  setupFirebaseMessagingListeners();
>>>>>>> c9960376f305995b9828e23b27431676837c7eb4
  await Supabase.initialize(
    url: 'https://fteuqpjrypixwlmwkixb.supabase.co',
    anonKey:'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ0ZXVxcGpyeXBpeHdsbXdraXhiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQxMjE3ODIsImV4cCI6MjA2OTY5Nzc4Mn0.zbERBZ7SCO-3v1uIDVdYb4P1MfOsJuoEjV-i6l-ipIQ'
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
    final paymentController=Get.put<PaymentController>(PaymentController());

    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Cluck and Egg',
      theme: ThemeData(primarySwatch: Colors.deepPurple),

      home:
          (isLoggedIn)
             ?
             HomeMenu()


           :
          SignUpScreen3Email() // Set your desired starting screen


      //SplashScreen(),

    );
  }
}






