import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/payment_controller.dart';
import 'package:hello_store/screens/my_orders_screen.dart';
import 'package:hello_store/screens/payment_sucess_screen.dart';

class OtpController extends GetxController {
  final TextEditingController otpController = TextEditingController();
  final paymentController=Get.find<PaymentController>();
  var isLoading = false.obs;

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
      Get.snackbar("Error", "OTP has expired");
      isLoading.value = false;
      return;
    }

    if (storedOtp != otpEntered) {
      Get.snackbar("Error", "Invalid OTP");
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
    Get.snackbar("Success", "Order placed successfully");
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
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Enter the 4-digit OTP sent to your email/phone"),
            SizedBox(height: 20),
            TextField(
              controller: controller.otpController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: "OTP",
              ),
            ),
            SizedBox(height: 20),
            Obx(() => controller.isLoading.value
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: () {
                controller.verifyOtpAndPlaceOrder(uid,context);
              },
              child: Text("Submit OTP & Place Order"),
            )),
          ],
        ),
      ),
    );
  }
}
