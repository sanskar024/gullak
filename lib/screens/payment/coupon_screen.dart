import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';

import '../../controllers/cart_controller.dart';
import '../../utils/snackbar.dart';

class CouponsScreen extends StatefulWidget {
  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Coupons',
          style: TextStyle(fontSize: screenWidth * 0.045),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade400,
            height: 1,
          ),
        ),
      ),
      body: CouponList(),
    );
  }
}

class CouponList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return ListView(
      padding: EdgeInsets.all(screenWidth * 0.04),
      children: [
        CouponInputSection(),
        SizedBox(height: screenHeight * 0.03),
        SectionTitle(title: 'Best coupons for you'),
        SizedBox(height: screenHeight * 0.015),
        //  BestCouponCard(priceorpercent: 50,type: "price",code:'STE123'),
        BestCouponCard(priceorpercent: 5, type: "percent", code: 'HSWO123'),
        SizedBox(height: screenHeight * 0.03),
        SectionTitle(title: 'Bank offers'),
        SizedBox(height: screenHeight * 0.015),
        BankOffersList(),
      ],
    );
  }
}

class CouponInputSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
      ),
      padding: EdgeInsets.all(screenWidth * 0.008),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: TextStyle(fontSize: screenWidth * 0.035),
              decoration: InputDecoration(
                hintText: 'Type coupon code here',
                hintStyle: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: Colors.black,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.01,
                  vertical: screenHeight * 0.01,
                ),
              ),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          SizedBox(
            width: screenWidth * 0.25,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                ),
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
              ),
              child: Text(
                'Apply',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BankOffersList extends StatelessWidget {
  final List<Map<String, dynamic>> offers = [
    {
      'code': 'HSW0123',
      'description': 'Upto ₹50 cashback',
      'details': 'Valid on orders above ₹299 using HDFC Bank cards',
    },
    {
      'code': 'SBI2023',
      'description': 'Upto 10% cashback',
      'details': 'Special offer for SBI credit card users',
    },
    {
      'code': 'SBI2023',
      'description': 'Upto 10% cashback',
      'details': 'Special offer for SBI credit card users',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      children: offers.map((offer) => BankOfferCard(offer: offer)).toList(),
    );
  }
}

class BankOfferCard extends StatelessWidget {
  final Map<String, dynamic> offer;

  const BankOfferCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: ExpansionTile(
        leading: Image.asset(
          'assets/icons/cart/green_sale.png',
          width: screenWidth * 0.1,
          height: screenWidth * 0.1,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              offer['description'],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.038,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            Text(
              'Use code ${offer['code']}',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.032,
              ),
            ),
          ],
        ),
        trailing: Icon(Icons.expand_more, size: screenWidth * 0.06),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.01,
            ),
            child: Text(
              offer['details'],
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: screenWidth * 0.035,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Text(
      title,
      style: TextStyle(
        fontSize: screenWidth * 0.045,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}

class CouponDetailText extends StatelessWidget {
  final String text;

  const CouponDetailText(this.text);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.005),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: screenWidth * 0.01, color: Colors.black),
          SizedBox(width: screenWidth * 0.02),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: screenWidth * 0.032)),
          ),
        ],
      ),
    );
  }
}

class BestCouponCard extends StatefulWidget {
  final int priceorpercent;
  final String type;
  final String code;

  const BestCouponCard(
      {required this.priceorpercent,
      required this.type,
      required this.code,
      Key? key})
      : super(key: key);

  @override
  _BestCouponCardState createState() => _BestCouponCardState();
}

class _BestCouponCardState extends State<BestCouponCard> {
  final controller = Get.find<CartController>();

  void _showOverlay(BuildContext context, int discount) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.04),
          ),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset("assets/images/coupon_applied.gif"),
                Text(
                  '${widget.code} Applied',
                  style: TextStyle(
                      fontSize: screenWidth * 0.04,
                      fontWeight: FontWeight.w600),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'You saved ₹${discount}\nwith this promo code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    'Got it, thanks',
                    style: TextStyle(
                      fontSize: screenWidth * 0.04,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int discount = ((5 / 100) * controller.totalPrice.value).round();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/icons/cart/blue_sale.png',
                  width: screenWidth * 0.12,
                  height: screenWidth * 0.12,
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (widget.type == 'price')
                            ? 'Flat ₹${widget.priceorpercent} off'
                            : 'Flat ${widget.priceorpercent}% off',
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Use code ${widget.code}',
                        style: TextStyle(
                          fontSize: screenWidth * 0.03,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: controller.issecondCouponApplied.value
                      ? () {
                          controller.issecondCouponApplied.value = false;
                          controller.secondcouponvalue.value = 0;
                          controller.totalcouponvalue.value -= discount;
                          //   controller.totalPrice.value=controller.totalPrice.value+discount;
                          controller.finaltotalPrice.value =
                              controller.finaltotalPrice.value + discount;
                          setState(() {
                            controller.issecondCouponApplied.value = false;
                          });
                        }
                      : () {
                          if (controller.totalPrice.value < 500) {
                            snackBarMsg(
                                "Coupon Applicable for ₹500 or more orders");
                          } else {
                            _showOverlay(context, discount);
                            //   snackBarMsg("Coupon Applied");
                            controller.issecondCouponApplied.value = true;
                            controller.secondcouponvalue.value = discount;
                            controller.totalcouponvalue.value += discount;
                            // controller.totalPrice.value-=discount;
                            controller.finaltotalPrice.value -= discount;
                            setState(() {
                              controller.issecondCouponApplied.value = true;
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.issecondCouponApplied.value
                        ? Colors.grey
                        : AppColors.primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06,
                      vertical: screenHeight * 0.01,
                    ),
                  ),
                  child: Text(
                    controller.issecondCouponApplied.value ? 'Remove' : 'Apply',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.035,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.01),
            Divider(),
            SizedBox(height: screenHeight * 0.015),
            CouponDetailText('All orders above ₹499'),
            CouponDetailText(
              'Select grocery categories Fruits, Vegetables, Dairy and Bakery',
            ),
            //  CouponDetailText('First-time users only'),
            CouponDetailText(
              'Applicable on prepaid orders (UPI/ Debit/ Credit Card)',
            ),
            CouponDetailText('Valid from 18th June to 22nd June 2025'),
            CouponDetailText('Use code : FRESH20 at checkout'),
          ],
        ),
      ),
    );
  }
}
