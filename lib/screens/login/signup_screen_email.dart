import 'dart:developer';

import 'package:cluckandegg/screens/home/home_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/login/login_screen3.dart';

import '../../controllers/auth_controller.dart';

import '../../utils/app_colors.dart';

class SignUpScreen3Email extends StatefulWidget {
  @override
  State<SignUpScreen3Email> createState() => _SignUpScreen3EmailState();
}

class _SignUpScreen3EmailState extends State<SignUpScreen3Email> {
  final authController = Get.find<AuthController>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController confirmpasswordController =
      TextEditingController();

  bool _obscurePassword = true;

  OutlineInputBorder _getBorder(Color color) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>?;
    final redirect = args?["redirect"];
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final inputPadding = EdgeInsets.symmetric(
      horizontal: width * 0.03,
      vertical: height * 0.02,
    );

    final Color inputColor =
        const Color(0xFF2D2D2D); // Consistent with login screen

    return Stack(
      children: [
        Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: height * 0.08),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Spacer(),
                      InkWell(
                        onTap: () {
                          Get.offAll(() => HomeMenu());
                        },
                        child: Row(
                          children: [
                            Text(
                              "Skip ",
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.black),
                            ),
                            Icon(Icons.chevron_right)
                          ],
                        ),
                      ),
                    ],
                  ),
                  WelcomeHeader(
                    str: 'SignUp with your credentials',
                  ), // Use your custom header widget
                  SizedBox(height: height * 0.05),

                  // Shop Name
                  TextField(
                    controller: nameController,
                    cursorColor: inputColor,
                    style: GoogleFonts.plusJakartaSans(
                        color: inputColor, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Name',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      labelStyle: GoogleFonts.plusJakartaSans(
                          color: inputColor, fontSize: 13),
                      hintText: 'Enter name',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      contentPadding: inputPadding,
                      isDense: true,
                      enabledBorder: _getBorder(inputColor),
                      focusedBorder: _getBorder(inputColor),
                      border: _getBorder(inputColor),
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Mobile
                  TextField(
                    controller: mobileController,
                    keyboardType: TextInputType.phone,
                    cursorColor: inputColor,
                    style: GoogleFonts.plusJakartaSans(
                        color: inputColor, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Mobile',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      labelStyle: GoogleFonts.plusJakartaSans(
                          color: inputColor, fontSize: 13),
                      hintText: 'Enter mobile number',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      contentPadding: inputPadding,
                      isDense: true,
                      enabledBorder: _getBorder(inputColor),
                      focusedBorder: _getBorder(inputColor),
                      border: _getBorder(inputColor),
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Email
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: inputColor,
                    style: GoogleFonts.plusJakartaSans(
                        color: inputColor, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      labelStyle: GoogleFonts.plusJakartaSans(
                          color: inputColor, fontSize: 13),
                      hintText: 'Enter email',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      contentPadding: inputPadding,
                      isDense: true,
                      enabledBorder: _getBorder(inputColor),
                      focusedBorder: _getBorder(inputColor),
                      border: _getBorder(inputColor),
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Password
                  TextField(
                    controller: passwordController,
                    obscureText: _obscurePassword,
                    cursorColor: inputColor,
                    style: GoogleFonts.plusJakartaSans(
                        color: inputColor, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      labelStyle: GoogleFonts.plusJakartaSans(
                          color: inputColor, fontSize: 13),
                      hintText: 'Enter password',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      contentPadding: inputPadding,
                      isDense: true,
                      enabledBorder: _getBorder(inputColor),
                      focusedBorder: _getBorder(inputColor),
                      border: _getBorder(inputColor),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        child: Padding(
                          padding: EdgeInsets.only(right: width * 0.02),
                          child: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Confirm Password
                  TextField(
                    controller: confirmpasswordController,
                    obscureText: _obscurePassword,
                    cursorColor: inputColor,
                    style: GoogleFonts.plusJakartaSans(
                        color: inputColor, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                      labelStyle: GoogleFonts.plusJakartaSans(
                          color: inputColor, fontSize: 13),
                      hintText: 'Re-enter password',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      contentPadding: inputPadding,
                      isDense: true,
                      enabledBorder: _getBorder(inputColor),
                      focusedBorder: _getBorder(inputColor),
                      border: _getBorder(inputColor),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        child: Padding(
                          padding: EdgeInsets.only(right: width * 0.02),
                          child: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.04),

                  // Submit Button
                  GestureDetector(
                    onTap: () {
                      if (authController.validate(
                        context: context,
                        name: nameController.text,
                        mobile: mobileController.text,
                        email: emailController.text,
                        password: passwordController.text,
                        confirmPassword: confirmpasswordController.text,
                      )) {
                        authController.signUpWithEmailAndPassword(
                            emailController.text.trim(),
                            passwordController.text.trim(),
                            mobileController.text.trim(),
                            nameController.text.trim(),
                            redirect ?? ' ');
                      } else {
                        log("Failure in validation");
                      }
                    },
                    child: Container(
                      height: height * 0.065,
                      width: width,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.primaryOrange,
                      ),
                      child: Obx(() => Center(
                            child: authController.isLoading.value
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    'Sign Up',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      height: 1.5,
                                    ),
                                  ),
                          )),
                    ),
                  ),

                  SizedBox(height: height * 0.02),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already Have An Account ? ',
                        style: GoogleFonts.manrope(
                          fontSize: height * 0.018,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: width * 0.02),
                      InkWell(
                        onTap: () => Get.to(() => LoginScreen3()),
                        child: Text(
                          'Login',
                          style: GoogleFonts.manrope(
                            fontSize: height * 0.018,
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.02),
                  /*  Center(
                    child: InkWell(
                      onTap: ()
                      {
                        Get.to(()=>SignUpScreen3());
                      },
                      child: Text(
                        'SignUp with Mobile Number',
                        style: GoogleFonts.manrope(
                          fontSize: height * 0.018,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ),*/

                  SizedBox(height: height * 0.05),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
