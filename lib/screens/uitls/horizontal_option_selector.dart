import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/screens/subscription/daily_subscription.dart';

class HorizontalOptionSelector extends StatelessWidget {
  final List<String> options;
  final Map<String, dynamic> product;
  final RxString type; // âœ… Changed to RxString for reactivity
  final RxString productvariant;
  final RxInt productprice;
  final RxInt productstrikedprice;
  final bool isInSubscriptionScreen;

  const HorizontalOptionSelector({
    Key? key,
    required this.options,
    required this.product,
    required this.type, // âœ… Now RxString
    required this.productvariant,
    required this.productprice,
    required this.productstrikedprice,
    this.isInSubscriptionScreen = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Obx(() => Row( // âœ… Wrapped in Obx for reactivity
        children: options.map((item) {
          return GestureDetector(
            onTap: () {
              print('Selected type: $item');

              if (isInSubscriptionScreen) {
                // âœ… If already in DailySubscription screen, just update the type
                type.value = item;
              } else {
                // âœ… If in initial screen, navigate to DailySubscription
                Get.to(() => DailySubscription(
                  product: product,
                  type: RxString(item), // Pass as RxString
                  productvariant: productvariant,
                  productprice: productprice,
                  productstrikedprice: productstrikedprice,
                ));
              }
            },
            child: Container(
              margin: EdgeInsets.only(right: width * 0.02),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.036,
                vertical: height * 0.008,
              ),
              decoration: BoxDecoration(
                color: (type.value == item) ? const Color(0xFFE7F4EF) : null,
                border: Border.all(
                  color: (type.value == item)
                      ? AppColors.primaryGreen
                      : const Color(0xFFE8E8E8),
                ),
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
      )),
    );
  }
}

// âœ… In DailySubscription screen, create this controller or variable:
// class DailySubscription extends StatelessWidget {
//   final Map<String, dynamic> product;
//   final RxString selectedType; // âœ… Changed from String to RxString
//   final RxString productvariant;
//   final RxInt productprice;
//   final RxInt productstrikedprice;
//
//   DailySubscription({
//     required this.product,
//     required this.selectedType,
//     required this.productvariant,
//     required this.productprice,
//     required this.productstrikedprice,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: [
//           HorizontalOptionSelector(
//             options: ['Daily', 'Alternate', 'Week Days', 'Week end'],
//             product: product,
//             selectedType: selectedType, // Pass the RxString
//             productvariant: productvariant,
//             productprice: productprice,
//             productstrikedprice: productstrikedprice,
//             isInSubscriptionScreen: true,
//           ),
//           // âœ… Use Obx to rebuild UI when selectedType changes
//           Obx(() => Text('Current type: ${selectedType.value}')),
//         ],
//       ),
//     );
//   }
// }
