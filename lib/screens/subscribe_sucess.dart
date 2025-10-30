import 'package:cluckandegg/screens/home_menu.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

class SubScribeSucess extends StatefulWidget
{
  final RxString startdate;
  final RxString type;
  const SubScribeSucess({Key? key, required this.startdate, required this.type,
  }) : super(key: key);
  @override
  State<SubScribeSucess> createState() => _SubScribeSucessState();
}

class _SubScribeSucessState extends State<SubScribeSucess> {


  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return PopScope(
      canPop: false, // blocks the back button
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Get.offAll(HomeMenu());
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F0F0),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
            onPressed: () {
              Get.offAll(HomeMenu());
            },
          ),

          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Your Subscription Sucessful',
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                  color: const Color.fromRGBO(25, 25, 25, 1),
                  fontSize: height * 0.018,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
            ],
          ),
        ),

        // 🔹 Keep scrollable content
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                  SubscriptionSuccessScreen(startdate: widget.startdate, type:widget.type,)
            ],
          ),
        ),

      ),
    );

  }
}


class SubscriptionSuccessScreen extends StatefulWidget {

  final RxString startdate;
  final RxString type;
  const SubscriptionSuccessScreen({Key? key, required this.startdate, required this.type,
  }) : super(key: key);


  @override
  State<SubscriptionSuccessScreen> createState() => _SubscriptionSuccessScreenState();
}

class _SubscriptionSuccessScreenState extends State<SubscriptionSuccessScreen> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: height * 0.01),
        color: const Color(0xFFF5F5F5),
        child: Column(
          children: [
            SizedBox(height: height * 0.01),

            // 🟩 First Section: Success Image + Message
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(width * 0.04),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/icons/sucess2.gif"),
                  SizedBox(height: height * 0.015),
                  Text(
                    'Successful',
                    style: GoogleFonts.inter(
                      color: Colors.black,
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  Text(
                    'Please maintain sufficient balance in your wallet to ensure smooth order processing',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: const Color(0xFF666666),
                      fontSize: width * 0.035,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.015),

            // 🟩 Second Section: Subscription Info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(width * 0.04),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/calendar.svg', // ⚠️ Replace with actual SVG
                        width: width * 0.05,
                        height: width * 0.05,
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        '${widget.type??''}',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF0B9061),
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.01),
                  Text(
                    'Recharge Store Wallet for uninterrupted services',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF666666),
                      fontSize: width * 0.035,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.015),

            // 🟩 Third Section: Alert Box
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(width * 0.04),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alert!',
                    style: GoogleFonts.inter(
                      color: Colors.black,
                      fontSize: width * 0.042,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: height * 0.015),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(width * 0.03),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE8E8E8),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Icon + Text Column
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SvgPicture.asset(
                                'assets/icons/whatsapp.svg', // ⚠️ Replace
                                width: width * 0.08,
                                height: width * 0.08,
                              ),
                              SizedBox(width: width * 0.03),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Whatsapp alerts',
                                      style: GoogleFonts.dmSans(
                                        color: const Color(0xFF191919),
                                        fontSize: width * 0.035,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.005),
                                    Text(
                                      'This will help you not miss your order on due date and your store wallet balance alert.',
                                      style: GoogleFonts.dmSans(
                                        color: const Color(0xFF666666),
                                        fontSize: width * 0.03,
                                        fontWeight: FontWeight.w400,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Toggle Switch (Static UI)
                        Container(
                          width: width * 0.13,
                          height: height * 0.035,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B9061),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              width: height * 0.025,
                              height: height * 0.025,
                              margin: EdgeInsets.only(right: width * 0.02),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x28262C47),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.02),
          ],
        ),
      ),
    );
  }
}
