import 'package:HSCustomerDemo/screens/uitls/horizontal_option_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_options_cart.dart';

class WeeklyTwiceSubscription extends StatefulWidget {
  final Map<String, dynamic> product;

  WeeklyTwiceSubscription({required this.product});
  @override
  State<WeeklyTwiceSubscription> createState() =>
      _WeeklyTwiceSubscriptionState();
}

class _WeeklyTwiceSubscriptionState extends State<WeeklyTwiceSubscription> {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Color(0xFFF0F0F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
          onPressed: () {
            Get.back();
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Plan',
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontSize: height * 0.022,
                  letterSpacing:
                      0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.w500,
                  height: 1),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SvgPicture.asset(
                "assets/images/home/search.svg",
                color: Colors.black,
                height: 23,
              ),
            )
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(
            thickness: 0.3,
            height: 1,
          ),
          /*  SubscriptionProduct(product: widget.product,
               productvariant: widget.productvariant,
               productprice: productprice, productstrikedprice: productstrikedprice,),*/
          SizedBox(
            height: height * 0.01,
          ),
          //  SubscriptionType(
          //  height: height,
          //width: width, product: widget.product,
          //),
          //SizedBox(height: height*0.01,),
          BuildSelectDays(context, height, width),
          SizedBox(
            height: height * 0.01,
          ),
          BuildQuantity(context, height, width),
          SizedBox(
            height: height * 0.02,
          ),
          AddToCartButtonSection(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            price: 'â‚¹${widget.product['price']}',
            mrp: (widget.product['strike_price'] != null)
                ? 'â‚¹${widget.product['strike_price']}'
                : 'null',
            buttonText: 'Confirm Order',
            onTap: () {
              // Add to cart logic here
            },
          ),
        ],
      ),
    );
  }

  Widget BuildQuantity(context, height, width) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Select Quantity for day"),
            SizedBox(
              height: height * 0.02,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Start date',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 14,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.w600,
                      height: 1),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.03,
                    vertical: height * 0.01,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(232, 232, 232, 1),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "14th July 2025",
                        style: TextStyle(
                          color: const Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'DM Sans',
                          fontSize: height * 0.015,
                          fontWeight: FontWeight.normal,
                          height: 1,
                        ),
                      ),
                      SizedBox(width: width * 0.025),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'Edit',
                          style: TextStyle(
                            color: const Color.fromRGBO(11, 144, 97, 1),
                            fontFamily: 'DM Sans',
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.normal,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
            SizedBox(
              height: height * 0.01,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Wednesday',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 12,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1),
                ),
                Spacer(),
                QuantitySelector(
                  initialQuantity: 3,
                )
              ],
            ),
            SizedBox(
              height: height * 0.01,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Friday',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 12,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1),
                ),
                Spacer(),
                QuantitySelector(
                  initialQuantity: 1,
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget BuildSelectDays(context, height, width) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Select days"),
            SizedBox(
              height: height * 0.02,
            ),
            //  HorizontalOptionSelector(
            //  options: ['Su','M','Tu','W','Th','F','SA'], product: widget.product,
            //),
          ],
        ),
      ),
    );
  }
}

class SectionHeader2 extends StatelessWidget {
  final String title;

  const SectionHeader2(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.left,
      style: const TextStyle(
        color: Color.fromRGBO(25, 25, 25, 1),
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.bold,
        height: 1,
      ),
    );
  }
}

class SubscriptionType extends StatefulWidget {
  final Map<String, dynamic> product;
  final double height;
  final double width;
  final RxString type;
  final RxString productvariant;
  final RxInt productprice;
  final RxInt productstrikedprice;

  const SubscriptionType({
    Key? key,
    required this.height,
    required this.width,
    required this.product,
    required this.type,
    required this.productvariant,
    required this.productprice,
    required this.productstrikedprice,
  }) : super(key: key);

  @override
  State<SubscriptionType> createState() => _SubscriptionTypeState();
}

class _SubscriptionTypeState extends State<SubscriptionType> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SectionHeader2("Select your Subscription type"),
            SizedBox(height: widget.height * 0.02),
            HorizontalOptionSelector(
              options: ['Daily', 'Alternate', 'Every 3 Days'],
              product: widget.product,
              type: widget.type,
              productvariant: widget.productvariant,
              productprice: widget.productprice,
              productstrikedprice: widget.productstrikedprice,
              isInSubscriptionScreen: true,
            ),
          ],
        ),
      ),
    );
  }
}
