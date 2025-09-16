import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:cluckandegg/screens/my_orders_screen.dart';
import 'package:cluckandegg/screens/order_summary_screen.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final Map<String, dynamic> order;


  const PaymentSuccessScreen({Key? key,required this.order}) : super(key: key);


  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(seconds: 3), () {
        Get.to(() => OrderSummaryScreen(order: widget.order,));
      });
    });

    return Scaffold(
      body: Center(
        child: Image.asset("assets/images/payment.gif"),
      ),
    );
  }
}
