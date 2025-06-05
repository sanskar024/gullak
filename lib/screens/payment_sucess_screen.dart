import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:hello_store/screens/my_orders_screen.dart';
import 'package:hello_store/screens/order_summary_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(seconds: 3), () {
        Get.to(() => OrderSummaryScreen());
      });
    });

    return Scaffold(
      body: Center(
        child: Image.asset("assets/images/payment.gif"),
      ),
    );
  }
}
