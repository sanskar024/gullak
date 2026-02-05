import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:hello_store/screens/daily_subscription.dart';
import 'package:hello_store/screens/payment_subcription.dart';
import 'package:hello_store/screens/weekly_twice_subsrciption.dart';

class HorizontalOptionSelector extends StatelessWidget {
  final List<String> options;
  final Map<String, dynamic> product;

  const HorizontalOptionSelector({
    Key? key,
    required this.options,
    required this.product
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((item) {
          return GestureDetector(
            onTap: () {
              if (item == 'Daily') {
                Get.to(()=>DailySubscription(product: product));
              } else if (item == 'Weekly') {
                Get.to(()=>WeeklyTwiceSubscription(product: product,));
              }else if (item == 'Monthly') {
                Get.to(()=>PaymentSubscription());
              }

            },
            child: Container(
              margin: EdgeInsets.only(right: width * 0.02),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.036,
                vertical: height * 0.008,
              ),
              decoration: BoxDecoration(
                border: Border.all(color:  Color.fromRGBO(232, 232, 232, 1),),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: height * 0.016,
                  color: Colors.black87,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
