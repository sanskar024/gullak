import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/login/signup_screen.dart';

import '../../utils/app_colors.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    // Helper to scale any "base" radius value
    double scaledRadius(double base) => base * (w / 375);
    final largeRadius = scaledRadius(24); // originally 24
    final smallRadius = scaledRadius(10); // originally 10

    return Scaffold(
      body: Stack(
        children: [
          // 1) Full-screen white background
          Container(color: Colors.white),
          // 2) Gradient Header on top (still rectangular)
          Container(
  height: h * 0.13,
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.fromRGBO(207,244, 252,1),
        //Colors.white,                   // White middle
        Color.fromRGBO(250,227,209,1),
      ],
    ),
  ),
  child: SafeArea(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: w * 0.06),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: h * 0.01),   // same lift as before
          Row(
            children: [
              const Icon(Icons.close, color: Colors.black),
              Expanded(
                child: Center(
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'HELLO',
                          style: TextStyle(
                            fontFamily: 'bold2',
                            fontSize: 23,
                            //   fontWeight: FontWeight.bold,
                            color: AppColors.hellocolor,

                          ),
                        ),
                        TextSpan(
                          text: ' STORES',
                          style: TextStyle(
                            fontSize: 24,
                            fontFamily: 'regular2',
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
            ],
          ),
        ],
      ),
    ),
  ),
),


          // 3) The white "card" containing all the form elements, with rounded top corners
          Positioned(
            top: h * 0.1,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(

              // <-- move decoration here
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(largeRadius),
                  topRight: Radius.circular(largeRadius),
                ),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: w * 0.06, vertical: h * 0.02),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // remove inner Container; content flows directly
                    SizedBox(height: h * 0.023),
                    Text(
                      "Sign in for the best experience",
                      style: GoogleFonts.sourceSans3(
                        fontSize: w * 0.05,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    // SizedBox(height: h * 0.002),
                    Text(
                      "Enter your phone number to continue",
                      style: GoogleFonts.inter(
                        fontSize: w * 0.04,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: h * 0.03),
                    Text(
                      "Phone number",
                      style: GoogleFonts.inter(
                        fontSize: w * 0.042,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: h * 0.005),
                    Container(
                      height: h * 0.058,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(smallRadius),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          const Text("+91", style: TextStyle(fontSize: 16)),
                          const Icon(Icons.arrow_drop_down_outlined,size: 25,),
                         // const VerticalDivider(),
                          const Expanded(
                            child: TextField(
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: h * 0.03),

                    // OR Separator
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade400)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text("OR", style: TextStyle(  color: Color.fromRGBO(105, 137, 150, 1),
                          fontSize: 16)),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade400)),
                      ],
                    ),
                    SizedBox(height: h * 0.03),

                    // Google Sign-In Button
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: h * 0.06,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(smallRadius),
                          color: Colors.white,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/images/google-icon.png', height: 20),
                            const SizedBox(width: 10),
                            const Text(
                              "Continue with Google",
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.025),

                    // Sign Up Prompt
                    Center(
                      child: Wrap(
                        children: [
                          const Text("Don't have an account? ", style: TextStyle(  color: Color.fromRGBO(97, 97, 97, 1),)),
                          GestureDetector(
                            onTap: () => Get.off(() => const SignupScreen()),
                            child: const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Color.fromRGBO(62, 180, 137, 1),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: h * 0.3),

                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: h * 0.06,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(smallRadius),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.02),

                    // Legal Disclaimer
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            "By continuing you agree to the Cluck and Egg ",
                            style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              "Terms of Services",
                              style: GoogleFonts.inter(
                                color: Color.fromRGBO(62, 180, 137, 1),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const Text(" and ", style: TextStyle(fontSize: 11, color: Colors.grey)),
                          GestureDetector(
                            onTap: () {},
                            child:  Text(
                              "Privacy Policy",
                              style: GoogleFonts.inter(
                                color: Color.fromRGBO(62, 180, 137, 1),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: h * 0.04),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
