import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/screens/signup_screen.dart';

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
        Color(0xFFFFE0B2),
        Colors.white,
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
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        TextSpan(
                          text: ' STORES',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.normal,
                            color: Colors.orange,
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
                padding: EdgeInsets.symmetric(horizontal: w * 0.06, vertical: h * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // remove inner Container; content flows directly
                    SizedBox(height: h * 0.02),
                    Text(
                      "Login for the best experience",
                      style: TextStyle(
                        fontSize: w * 0.05,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: h * 0.01),
                    Text(
                      "Enter your phone number to continue",
                      style: TextStyle(
                        fontSize: w * 0.04,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: h * 0.03),
                    Text(
                      "Phone number",
                      style: TextStyle(
                        fontSize: w * 0.042,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: h * 0.005),
                    Container(
                      height: h * 0.065,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(smallRadius),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          const Text("+91", style: TextStyle(fontSize: 16)),
                          const Icon(Icons.keyboard_arrow_down),
                          const VerticalDivider(),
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
                          child: Text("OR", style: TextStyle(color: Colors.grey)),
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
                          const Text("Don't have an account? ", style: TextStyle(color: Colors.black87)),
                          GestureDetector(
                            onTap: () => Get.off(() => const SignupScreen()),
                            child: const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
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
                          const Text(
                            "By continuing you agree to the Hello Store’s ",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              "Terms of Services",
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const Text(" and ", style: TextStyle(fontSize: 12, color: Colors.grey)),
                          GestureDetector(
                            onTap: () {},
                            child: const Text(
                              "Privacy Policy",
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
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
