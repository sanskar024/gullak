import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../controllers/auth_controller.dart';
import '../utils/app_colors.dart';
class OtpScreenSignUp extends StatelessWidget {
  final String verificationId;
  final bool isLogin;
  final UserCredential? emailUser;

  OtpScreenSignUp({
    required this.verificationId,
    required this.isLogin,
    this.emailUser,
    Key? key,
  }) : super(key: key);

  final AuthController authController = Get.find<AuthController>();
  final List<TextEditingController> otpBoxes =
  List.generate(6, (_) => TextEditingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Verify OTP", style: TextStyle(fontSize: 20))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Enter the 6-digit OTP sent to your phone number",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 30),

              // OTP Boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: TextField(
                      controller: otpBoxes[index],
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          FocusScope.of(context).nextFocus();
                        } else if (value.isEmpty && index > 0) {
                          FocusScope.of(context).previousFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              SizedBox(height: 40),

              Obx(() => authController.isLoading.value
                  ? CircularProgressIndicator()
                  : InkWell(
                onTap: () {
                  final otp = otpBoxes.map((e) => e.text).join();
                  authController.verifyOTP(
                    verificationId,
                    otp,
                    isLogin,
                    emailUser,
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    isLogin ? "Verify & Login" : "Verify & Sign Up",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}


