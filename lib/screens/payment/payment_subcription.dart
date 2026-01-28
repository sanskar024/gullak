import 'package:HSCustomerDemo/screens/payment/checkoutscreen.dart';
import '../../widgets/price_summary_2.dart';
import 'package:HSCustomerDemo/screens/subscription/weekly_twice_subsrciption.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentSubscription extends StatefulWidget {
  @override
  State<PaymentSubscription> createState() => _PaymentSubscriptionState();
}

class _PaymentSubscriptionState extends State<PaymentSubscription> {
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(
              thickness: 0.3,
              height: 1,
            ),
            BuildAddress(height, width, context),
            SizedBox(
              height: height * 0.01,
            ),
            BuildSubscribedProducts(height, width, context),
            SizedBox(
              height: height * 0.01,
            ),
            BuildOneTimeProducts(height, width, context),
            SizedBox(
              height: height * 0.01,
            ),
            BuildPriceDetails(height, width, context),
          ],
        ),
      ),
    );
  }

  Widget BuildPriceDetails(height, width, context) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Product details"),
            SizedBox(
              height: height * 0.02,
            ),
            PriceSummary2()
          ],
        ),
      ),
    );
  }

  Widget BuildOneTimeProducts(height, width, context) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("One time purchase"),
            SizedBox(
              height: height * 0.02,
            ),
            SubscriptionItemCard(),
            SizedBox(
              height: height * 0.01,
            ),
            SubscriptionItemCard()
          ],
        ),
      ),
    );
  }

  Widget BuildSubscribedProducts(height, width, context) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Subscribed products"),
            SizedBox(
              height: height * 0.02,
            ),
            SubscriptionCard(title: "Weekly Twice Subscription", count: 2),
            SizedBox(
              height: height * 0.02,
            ),
            SubscriptionCard(title: "Daily Subscription", count: 1),
            SizedBox(
              height: height * 0.02,
            ),
            SubscriptionCard(title: "One time purchase", count: 1)
          ],
        ),
      ),
    );
  }

  Widget BuildAddress(height, width, context) {
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Address',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'GR Homes, Hosa road .......',
                style: TextStyle(
                  fontSize: 13,
                  color: Color.fromRGBO(25, 25, 25, 1),
                ),
              ),
              Icon(Icons.arrow_drop_down_outlined)
            ],
          ),
        ],
      ),
    );
  }
}

class SubscriptionCard extends StatelessWidget {
  final String title;
  final int count;

  const SubscriptionCard({
    super.key,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(width * 0.02),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color.fromRGBO(242, 242, 242, 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              color: const Color.fromRGBO(25, 25, 25, 1),
              fontSize: width * 0.035,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: height * 0.01),

          // Show the container 'count' times
          for (int i = 0; i < count; i++) ...[
            SubscriptionItemCard(),
            SizedBox(height: height * 0.01),
          ],
        ],
      ),
    );
  }
}

class SubscriptionItemCard extends StatelessWidget {
  const SubscriptionItemCard({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(width * 0.03),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
        border: Border.all(
          color: const Color.fromRGBO(232, 232, 232, 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            width: width * 0.18,
            height: width * 0.18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              image: const DecorationImage(
                image: AssetImage('assets/images/meat.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: width * 0.02),

          // Description Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spiced Paneer Tikka',
                  style: TextStyle(
                    color: const Color.fromRGBO(25, 25, 25, 1),
                    fontSize: width * 0.03,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  '200-220 g',
                  style: TextStyle(
                    color: const Color.fromRGBO(127, 127, 127, 1),
                    fontSize: width * 0.03,
                  ),
                ),
                SizedBox(height: height * 0.005),

                // Date & Quantity
                Row(
                  children: [
                    Text(
                      'Daily , 14th July',
                      style: TextStyle(
                        color: const Color.fromRGBO(11, 144, 97, 1),
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: width * 0.03),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.01,
                        vertical: height * 0.005,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color.fromRGBO(232, 232, 232, 1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '3 pc',
                            style: TextStyle(
                              color: const Color.fromRGBO(25, 25, 25, 1),
                              fontSize: width * 0.03,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, size: 22),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Price Info
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Row(
              children: [
                Text(
                  'â‚¹120',
                  style: TextStyle(
                    color: const Color.fromRGBO(25, 25, 25, 1),
                    fontSize: width * 0.03,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: width * 0.02),
                Text(
                  'â‚¹12,499',
                  style: TextStyle(
                    color: const Color.fromRGBO(102, 102, 102, 1),
                    fontSize: width * 0.03,
                    decoration: TextDecoration.lineThrough,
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
