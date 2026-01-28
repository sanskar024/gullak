import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/utils/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class AddMoneyPopup2 extends StatefulWidget {
  const AddMoneyPopup2({super.key, required this.defaultAmount});

  final double defaultAmount;

  @override
  State<AddMoneyPopup2> createState() => _AddMoneyPopup2State();
}

class _AddMoneyPopup2State extends State<AddMoneyPopup2> {
  bool showExpanded = false;
  TextEditingController _amountController = TextEditingController();

  late Razorpay razorpay;

  double? topUpAmount;

  @override
  void initState() {
    super.initState();
    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout(double amount) {
    final razorpayKey = dotenv.env['ROZORPAY_KEY'];
    final razorpayName = dotenv.env['ROZORPAY_NAME'];
    final razorpayDescription = dotenv.env['ROZORPAY_DESCRIPTION'];
    print(razorpayKey);
     print(razorpayName);
      print(razorpayDescription);

    var options = {
      'key': razorpayKey,
      'amount': (amount * 100).toInt(), // amount in paise
      'name': razorpayName,
      'description': razorpayDescription,
    };
    try {
    razorpay.open(options);
  } catch (e) {
    debugPrint(e.toString());
  }
  }

  @override
  void dispose() {
    razorpay.clear(); // removes all listeners
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final walletRef =
          FirebaseFirestore.instance.collection('wallets').doc(uid);

      // Get current data
      final snapshot = await walletRef.get();

      double currentBalance = 0.0;
      int nextTransactionId = 1;
      List<dynamic> currentTransactions = [];

      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        currentBalance = (data['balance'] ?? 0).toDouble();
        nextTransactionId = (data['lastTransactionId'] ?? 0) + 1;

        if (data['transactions'] != null) {
          currentTransactions = List.from(data['transactions']);
        }
      }

      // Create new transaction - USE DateTime.now() NOT FieldValue.serverTimestamp()
      final newTransaction = {
        'id': nextTransactionId,
        'amount': topUpAmount,
        'type': 'add',
        'method': 'Razorpay',
        'paymentId': response.paymentId ?? '',
        'createdAt': Timestamp.now(), // âœ… USE THIS INSTEAD
      };

      currentTransactions.add(newTransaction);

      // Update wallet
      await walletRef.set({
        'balance': currentBalance + topUpAmount!,
        'lastTransactionId': nextTransactionId,
        'updatedAt':
            FieldValue.serverTimestamp(), // âœ… This is fine at root level
        'transactions': currentTransactions,
      }, SetOptions(merge: true));

      if (!mounted) return;

      Navigator.of(context).pop();
      snackBarMsg("Wallet Updated Sucessfully");
    } catch (e, st) {
      debugPrint('ðŸ”¥ Wallet update failed: $e');
      debugPrintStack(stackTrace: st);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update wallet: ${e.toString()}')),
      );
    }
  }

  void _handlePaymentError() {
    print("Error");
  }

  void _handleExternalWallet() {}

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    _amountController.text = widget.defaultAmount.toStringAsFixed(0);

    return Container(
      width: width,
      padding: EdgeInsets.only(
        top: height * 0.01,
        left: width * 0.04,
        right: width * 0.04,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom +
              20, // moves content above keyboard
        ),
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: width * 0.12,
              height: height * 0.005,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E2E2),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            SizedBox(height: height * 0.02),
            Text(
              'Add Money to Wallet',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: const Color(0xFF111111),
                fontSize: width * 0.045,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            SizedBox(height: height * 0.025),

            // âœ… Editable Amount Box
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04, vertical: height * 0.01),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0B9061), width: 1),
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    'â‚¹',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF111111),
                      fontSize: width * 0.06,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: width * 0.02),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      cursorColor: const Color(0xFF0B9061),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Enter amount",
                        hintStyle: GoogleFonts.inter(
                          color: Colors.grey,
                          fontSize: width * 0.045,
                        ),
                        isDense: true,
                      ),
                      style: GoogleFonts.inter(
                        color: const Color(0xFF111111),
                        fontSize: width * 0.05,
                        fontWeight: FontWeight.w600,
                      ),
                      onChanged: (value) {
                        // Allow only digits
                        if (value.isNotEmpty &&
                            !RegExp(r'^\d+$').hasMatch(value)) {
                          final numeric =
                              value.replaceAll(RegExp(r'[^0-9]'), '');
                          _amountController.text = numeric;
                          _amountController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: numeric.length),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.04),

            // âœ… Continue button
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: height * 0.015,
                bottom: height * 0.015,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE7E7E7), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () {
                  final enteredText = _amountController.text.trim();
                  final enteredAmount = double.tryParse(enteredText) ?? 0;

                  if (enteredAmount >= 500) {
                    print("âœ… Entered Amount: â‚¹$enteredAmount");
                    topUpAmount = enteredAmount;
                    openCheckout(enteredAmount);
                  } else {
                    snackBarMsg('Minimum amount is â‚¹500');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Minimum amount is â‚¹500')),
                    );
                  }
                },
                child: Container(
                  height: height * 0.065,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B9061),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Continue',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
