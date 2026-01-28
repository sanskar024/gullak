import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/login/login_screen.dart';

import '../../utils/app_colors.dart';

class SplashLoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          
          // Main content
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.1),
                
                // App logo/name
                _buildAppLogo(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.03),


                _buildThreeImages(screenWidth, screenHeight),
                
                // Central illustration
                _buildCentralIllustration(screenWidth, screenHeight),
                
                
                // Text content
                _buildTextContent(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.06),
                
                // Buttons
                _buildActionButtons(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.05),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildAppLogo(double screenWidth, double screenHeight) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: screenWidth * 0.06,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(
            text: 'HELLO',
            style: TextStyle(
                fontFamily: 'bold2',
                //   fontWeight: FontWeight.bold,
                color: AppColors.hellocolor,

            ),
          ),
          TextSpan(
            text: ' STORES',
            style: TextStyle(

              fontFamily: 'regular2',
              fontWeight: FontWeight.w800,
              color: AppColors.storescolor,
              //fontFamily: GoogleFonts.gilr
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String path, double screenWidth, double screenHeight) {
  return Container(
    width: screenWidth * 0.16,
    height: screenHeight * 0.1,
    child: Image.asset(
      path,
      fit: BoxFit.contain,
    ),
  );
}

Widget _buildThreeImages(double screenWidth, double screenHeight) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _buildImage('assets/images/straw.png', screenWidth, screenHeight),
      SizedBox(width: screenWidth * 0.15),
      _buildImage('assets/images/carrot.png', screenWidth, screenHeight),
      SizedBox(width: screenWidth * 0.15),
      _buildImage('assets/images/straw.png', screenWidth, screenHeight),
    ],
  );
}



  Widget _buildCentralIllustration(double screenWidth, double screenHeight) {
    return Container(
      width: screenWidth * 0.5,
      height: screenHeight * 0.3,
      child: Image.asset(
        'assets/images/cuate.png',
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildTextContent(double screenWidth, double screenHeight) {
  return Column(
    children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
        child: Text(
          "Amazing Deals, Fresh Groceries & Fast Delivery",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: screenWidth * 0.06,
            fontWeight: FontWeight.bold,
            fontFamily: 'italic2',
            color: Colors.black,
            height: 1.3,
          ),
        ),
      ),
      SizedBox(height: screenHeight * 0.03),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: Text(
          "Discover everyday fresh and healthy groceries at prices cheaper than your local supermarket â€” with great discounts and cashbacks too!",
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: screenWidth * 0.032,
            color: Colors.grey[700],
            height: 1.5,
          ),
        ),
      ),
    ],
  );
}


  Widget _buildActionButtons(double screenWidth, double screenHeight) {
    return Column(
      children: [
        // Explore Products button
        Container(
          width: screenWidth * 0.9,
          height: screenHeight * 0.06,
          decoration: BoxDecoration(
            color: Color(0xFF0B9061),
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
           /* boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: screenWidth * 0.02,
                spreadRadius: screenWidth * 0.005,
                offset: Offset(0, screenHeight * 0.005),
              )
            ],*/
          ),
          child: TextButton(
            onPressed: () {
              // Navigate to product listing
            },
            child: Text(
              "Explore products",
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        
        // Login/Signup button
        Container(
          width: screenWidth * 0.9,
          height: screenHeight * 0.06,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            border: Border.all(
              color: Color(0xFF0B9061),
              width: screenWidth * 0.005,
            ),
          ),
          child: TextButton(
            onPressed: () {
              // Navigate to login/signup
              Get.off(() => LoginScreen());
            },
            child: Text(
              "Login / Sign up",
              style: GoogleFonts.inter(
                color: Color(0xFF0B9061),
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}