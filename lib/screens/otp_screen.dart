import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/payment_controller.dart';
import 'package:hello_store/screens/my_orders_screen.dart';
import 'package:hello_store/screens/payment_sucess_screen.dart';
import 'package:hello_store/utils/app_colors.dart';
import 'package:hello_store/utils/snackbar.dart';

class OtpController extends GetxController {
  final TextEditingController otpController = TextEditingController();
  final paymentController=Get.find<PaymentController>();
  var isLoading = false.obs;
  List<TextEditingController> otpBoxes = List.generate(4, (_) => TextEditingController());

  Future<void> verifyOtpAndPlaceOrder(String uid, BuildContext context) async {
    isLoading.value = true;

    final otpEntered = otpController.text.trim();
    if (otpEntered.length != 4) {
      Get.snackbar("Error", "Please enter a valid 4-digit OTP");
      isLoading.value = false;
      return;
    }

    // 🔍 Get the latest OTP document
    final querySnapshot = await FirebaseFirestore.instance
        .collection("otps")
        .doc(uid)
        .collection("user_otps")
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      Get.snackbar("Error", "OTP expired or not found");
      isLoading.value = false;
      return;
    }

    final data = querySnapshot.docs.first.data();
    final docId = querySnapshot.docs.first.id;

    final storedOtp = data['otp'];
    final expiry = (data['expiry'] as Timestamp).toDate();

    if (DateTime.now().isAfter(expiry)) {
      snackBarMsg("OTp has expired");
      isLoading.value = false;
      return;
    }

    if (storedOtp != otpEntered) {
      snackBarMsg("Invalid OTP");
      isLoading.value = false;
      return;
    }

    // ✅ OTP is valid, place order
    var order = await paymentController.placeOrder(context);
    var realOrder = await paymentController.getOrderWithProducts(order?['id']);

    if (realOrder != null) {
      Get.to(() => PaymentSuccessScreen(order: realOrder));
    }

    // 🧹 Delete all OTPs for the user (clean up)
    final allOtps = await FirebaseFirestore.instance
        .collection("otps")
        .doc(uid)
        .collection("user_otps")
        .get();

    for (var doc in allOtps.docs) {
      await doc.reference.delete();
    }

    isLoading.value = false;
    snackBarMsg("Order placed successfully");

  }

}

class OtpScreen extends StatelessWidget {
  final String uid; // Pass UID from previous screen

  OtpScreen({required this.uid});

  final controller = Get.put(OtpController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Verify OTP")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Enter the 4-digit OTP sent to your email",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  return SizedBox(
                    width: 50,
                    child: TextField(
                      controller: controller.otpBoxes[index],
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(

                        ),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 3) {
                          FocusScope.of(context).nextFocus();
                        } else if (value.isEmpty && index > 0) {
                          FocusScope.of(context).previousFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              SizedBox(height: 40),

              Obx(() => controller.isLoading.value
                  ? CircularProgressIndicator()
                  : InkWell(
                onTap: () {
                  String otp = controller.otpBoxes.map((e) => e.text).join();
                  controller.otpController.text = otp;
                  controller.verifyOtpAndPlaceOrder(uid, context);
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Place Order",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

}
