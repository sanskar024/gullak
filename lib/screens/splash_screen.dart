// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/splash_login_screen.dart';
import 'package:cluckandegg/utils/app_colors.dart';
import 'login_screen.dart';
import 'home_menu.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate after delay
    Timer(const Duration(seconds: 2), () {
      final isLoggedIn = FirebaseAuth.instance.currentUser != null;
      if (isLoggedIn) {
       Get.off(() => const HomeMenu());
      } else {
        Get.off(() => SplashLoginScreen());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive font size
    double getResponsiveFont(double base) {
      return base * (screenWidth / 375); // 375 is iPhone 11 base width
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
             Color.fromRGBO(207,244, 252,1),
              //Colors.white,                   // White middle
              Color.fromRGBO(250,227,209,1),
            ],
            stops: const [0.1,1],
          ),
        ),
        child: Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'HELLO',
                  style: TextStyle(
                     fontFamily: 'bold',
                    fontSize: getResponsiveFont(30),
                 //   fontWeight: FontWeight.bold,

                    color: AppColors.hellocolor
                  ),
                ),
                TextSpan(
                  text: ' STORES',
                  style: TextStyle(
                    fontSize: getResponsiveFont(30),
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w800,
                    color: AppColors.storescolor,
                    //fontFamily: GoogleFonts.gilr
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
