import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cluckandegg/controllers/auth_controller.dart';

import 'package:cluckandegg/controllers/cart_controller.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/controllers/myorders_controller.dart';
import 'package:cluckandegg/controllers/payment_controller.dart';
import 'package:cluckandegg/screens/CheckOutScreen.dart';
import 'package:cluckandegg/screens/address_screen.dart';
import 'package:cluckandegg/screens/category_product.dart';
import 'package:cluckandegg/screens/coupon_screen.dart';
import 'package:cluckandegg/screens/daily_subscription.dart';

//import 'package:cluckandegg/screens/login_screen2.dart';
import 'package:cluckandegg/screens/home_menu.dart';
import 'package:cluckandegg/screens/homepage.dart';
import 'package:cluckandegg/screens/login_screen.dart';
import 'package:cluckandegg/screens/login_screen2.dart';
import 'package:cluckandegg/screens/login_screen3.dart';
import 'package:cluckandegg/screens/my_orders_screen.dart';

//import 'package:cluckandegg/notification_service.dart';
import 'package:cluckandegg/screens/home_menu.dart';
import 'package:cluckandegg/screens/otp_screen.dart';
import 'package:cluckandegg/screens/otp_screen_signup.dart';
import 'package:cluckandegg/screens/payment_subcription.dart';
import 'package:cluckandegg/screens/product_details.dart';
import 'package:cluckandegg/screens/search_screen.dart';
import 'package:cluckandegg/screens/signup_screen2.dart';
import 'package:cluckandegg/screens/signup_screen3.dart';
import 'package:cluckandegg/screens/signup_screen_email.dart';
import 'package:cluckandegg/screens/splash_screen.dart';
import 'package:cluckandegg/screens/verify_email_screen.dart';
import 'package:cluckandegg/screens/weekly_twice_subsrciption.dart';


import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await NotificationService.initialize();
  await Firebase.initializeApp();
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
       SignUpScreen3Email()   // Set your desired starting screen

      //SplashScreen(),

    );
  }
}






