import 'package:cluckandegg/screens/subscribe_sucess.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import 'daily_subscription.dart';

class CartWallet extends StatelessWidget
{
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
          onPressed: () {
            Get.back();
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Add Money',
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(25, 25, 25, 1),
                fontSize: height * 0.022,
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
            SizedBox(height: 10,),
             ProductItemWidget(),
            SizedBox(height: 10,),
            WalletTileWidget(),
            IconTextRowWidget(),
          ],
        ),
      ),

      // 🔹 Sticky bottom Delivery Summary
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: const    SubscribeButtonWidget(),
      ),
    );

  }

}



class ProductItemWidget extends StatelessWidget {
  const ProductItemWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.015,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟩 Product Image
          Container(
            width: width * 0.13,
            height: height * 0.07,
            decoration: BoxDecoration(
              color: const Color(0xFFE9EBEE),
              borderRadius: BorderRadius.circular(6),
              image: const DecorationImage(
                image: NetworkImage("https://placehold.co/100x100"),
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: width * 0.04),

          // 🟩 Product Name + Quantity
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Relish Chicken boneless',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF191919),
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'Net Qty: 230-250 g',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF7F7F7F),
                    fontSize: width * 0.03,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: width * 0.03),

          // 🟩 Price + Weekday Plan
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹140/pack',
                style: GoogleFonts.inter(
                  color: const Color(0xFF191919),
                  fontSize: width * 0.037,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: height * 0.005),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/wallet.svg', // ⚠️ your SVG path here
                    width: width * 0.035,
                    height: width * 0.035,
                    color: const Color(0xFF626262),
                  ),
                  SizedBox(width: width * 0.01),
                  Text(
                    'Weekday Plan',
                    style: GoogleFonts.nunitoSans(
                      color: const Color(0xFF626262),
                      fontSize: width * 0.032,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class WalletTileWidget extends StatelessWidget {
  const WalletTileWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🟩 SVG Icon
          Container(
            width: width * 0.08,
            height: width * 0.08,
            decoration: BoxDecoration(
              color: const Color(0xFF191919),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/wallet.svg', // ⚠️ Replace with your icon
                width: width * 0.07,
                height: width * 0.07,
                //color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: width * 0.03),

          // 🟩 Texts: Store Wallet + ₹100.00
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Store Wallet',
                        style: GoogleFonts.nunitoSans(
                          color: const Color(0xFF343434),
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: height * 0.005),
                      Text(
                        '₹100.00',
                        style: GoogleFonts.nunitoSans(
                          color: const Color(0xFF111111),
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Spacer
                const Spacer(),

                // 🟩 Right Text: Add Money
                Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    'Add Money',
                    style: GoogleFonts.nunitoSans(
                      color: const Color(0xFF00BF62),
                      fontSize: width * 0.032,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class IconTextRowWidget extends StatelessWidget {
  const IconTextRowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: const BoxDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟩 SVG Icon
          SvgPicture.asset(
            'assets/icons/warning.svg', // ⚠️ Replace with your SVG path
            width: width * 0.05,
            height: width * 0.05,
          ),
          SizedBox(width: width * 0.03),

          // 🟩 Text beside icon (wrapped)
          Expanded(
            child: Text(
              'Wallet will be used for payment and Recharge Store Wallet for upcoming deliveries',
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(90, 90, 90, 1),
                fontSize: width * 0.03,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class SubscribeButtonWidget extends StatelessWidget {
  const SubscribeButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return InkWell(
      onTap: () {
        Get.to(()=>SubScribeSucess());
      },
      child: Container(
        width: double.infinity,
        height: height * 0.055,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.045,
          vertical: height * 0.015,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF0B9061), // Primary color
        ),
        child: Center(
          child: Text(
            'Subscribe Now',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: width * 0.042,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}



