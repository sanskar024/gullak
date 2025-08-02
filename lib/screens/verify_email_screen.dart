import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:hello_store/screens/home_menu.dart';
import 'package:hello_store/screens/homepage.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({Key? key}) : super(key: key);

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;
  bool isEmailVerified = false;

  @override
  void initState() {
    super.initState();

    // ✅ Start polling to check email verification status
    _startEmailCheckTimer();
  }

  void _startEmailCheckTimer() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      User? user = FirebaseAuth.instance.currentUser;
      await user?.reload(); // Refresh user data
      if (user != null && user.emailVerified) {
        timer.cancel(); // Stop checking
        setState(() => isEmailVerified = true);

        // ✅ Navigate to home screen automatically
        if (mounted) {
         Get.offAll(()=>HomeMenu());
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cleanup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Your Email")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "We've sent a verification link to your email.\nPlease verify to continue.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: InkWell(
                onTap: ()
                async {
                  User? user = FirebaseAuth.instance.currentUser;
                  if (user != null && !user.emailVerified) {
                    print("Clicked");
                    await user.sendEmailVerification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Verification email resent")),
                    );
                  }
                },
                child: Text("Resend Verification Email",style: TextStyle(
                  color: Colors.blue,
                  fontSize: 14 ,

                ),),
              ),
            ),


          ],
        ),
      ),
    );
  }
}

