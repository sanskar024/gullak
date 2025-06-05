// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hello_store/screens/splash_login_screen.dart';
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
              Colors.teal.withOpacity(0.1),   // Light greenish-blue top
              Colors.white,                   // White middle
              Colors.orange.withOpacity(0.1), // Light orangish-yellow bottom
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
        child: Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Hello',
                  style: TextStyle(
                    fontSize: getResponsiveFont(46),
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                TextSpan(
                  text: ' Stores',
                  style: TextStyle(
                    fontSize: getResponsiveFont(46),
                    fontWeight: FontWeight.normal,
                    color: Colors.orange,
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
