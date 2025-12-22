import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils/snackbar.dart';

class WalletScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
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
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              'Wallet',
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(25, 25, 25, 1),
                fontSize: height * 0.022,
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
          ],
        ),
      ),

      // 🔹 Keep scrollable content
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WalletCard(),
          ],
        ),
      ),
    );
  }
}

class WalletCard extends StatelessWidget {
  const WalletCard({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.05,
        //vertical: height * 0.03,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 💰 Wallet Balance Card
          Container(
            width: double.infinity,
            //  height: height*0.16,
            padding: EdgeInsets.symmetric(
                horizontal: width * 0.06, vertical: height * 0.04),
            decoration: BoxDecoration(
              color: const Color(0xFFD5F2E5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('wallets')
                        .doc(FirebaseAuth.instance.currentUser!.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      // Loading state
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Text(
                          '₹0',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: const Color(0xFF111111),
                            fontSize: width * 0.07,
                            fontWeight: FontWeight.w800,
                          ),
                        );
                      }

                      // Error state
                      if (snapshot.hasError) {
                        return Text(
                          '₹0',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: const Color(0xFF111111),
                            fontSize: width * 0.07,
                            fontWeight: FontWeight.w800,
                          ),
                        );
                      }

                      // Get balance
                      double balance = 0.0;
                      if (snapshot.hasData &&
                          snapshot.data != null &&
                          snapshot.data!.exists) {
                        final data =
                            snapshot.data!.data() as Map<String, dynamic>?;
                        if (data != null && data['balance'] != null) {
                          balance = (data['balance'] is int)
                              ? (data['balance'] as int).toDouble()
                              : (data['balance'] as double);
                        }
                      }

                      return Text(
                        '₹${balance.toStringAsFixed(0)}', // Shows as ₹500
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF111111),
                          fontSize: width * 0.07,
                          fontWeight: FontWeight.w800,
                        ),
                      );
                    },
                  ),
                  SizedBox(height: height * 0.008),
                  Text(
                    'Available Balance',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: const Color(0xFF5A5A5A),
                      fontSize: width * 0.035,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: height * 0.02),

          // ➕ Add Money Button
          InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const AddMoneyPopup1(),
              );
            },
            child: Align(
              alignment: Alignment.centerRight, // aligns to end
              child: Container(
                height: height * 0.05,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE7E7E7), width: 1),
                  borderRadius: BorderRadius.circular(32),
                ),
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: Row(
                  mainAxisSize: MainAxisSize.min, // wrap content
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, color: const Color(0xFF343434)),
                    SizedBox(width: width * 0.03),
                    Text(
                      'Add Money',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF343434),
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: height * 0.03),

          // 📜 Transactions Title
          Text(
            'Transactions',
            style: GoogleFonts.inter(
              color: const Color(0xFF343434),
              fontSize: width * 0.04,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: height * 0.015),

          // 🧾 Transaction List
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('p_transactions')
                .where('userid',
                    isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                .orderBy("perform_time", descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              // Loading state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(),
                );
              }

              // Error state
              if (snapshot.hasError) {
                print(snapshot.error);
                return Center(
                  child: Text('Error loading transactions'),
                );
              }

              if (snapshot.hasData) {}

              // Get transactions
              // if (snapshot.hasData &&
              //     snapshot.data != null &&
              //     snapshot.data!.exists) {
              //   final data = snapshot.data!.data() as Map<String, dynamic>?;
              //   if (data != null && data['transactions'] != null) {
              //     transactions = List.from(data['transactions']);
              //     // Sort by ID descending (newest first)
              //     transactions
              //         .sort((a, b) => (b['id'] ?? 0).compareTo(a['id'] ?? 0));
              //   }
              // }

              // Empty state
              if (snapshot.data!.docs.length < 1) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No transactions yet',
                      style: GoogleFonts.inter(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }

              // final  transaction = snapshot.data!.docs[0].data();
              // print(transaction ?? "");

              // Show transactions
              return Column(
                children: [
                  ...snapshot.data!.docs.map((transaction) {
                    final amount = transaction['price'] ?? 0;
                    // String type; // 'add' or 'deduct'
                    // try {
                    //   type = transaction["status"];
                    // } catch (e) {
                    //   type = "deducted";
                    // }
                    // final method = transaction['method'] ?? 'Unknown';

                    final data = transaction.data() as Map<String, dynamic>;

                    final String paymentId =
                        (data.containsKey('id') && data['id'] != null)
                            ? data['id'].toString()
                            : "";

                    // You don’t have a 'status' field in that screenshot, so keep a default
                    String type;
                    if (data.containsKey('status') && data['status'] != null) {
                      type = data['status'].toString();
                    } else {
                      type = "";
                    }
                    // final paymentId = transaction['id'];
                    final createdAt = transaction['perform_time'];

                    // Determine if outgoing or incoming

                    print(type);

                    // Format title based on type
                    String title;
                    if (type == 'add') {
                      title = 'Added Money To Wallet';
                    } else {
                      title = 'Payment for Order #$paymentId';
                    }

                    // Format time
                    String timeString = 'Unknown time';
                    if (createdAt != null) {
                      DateTime dateTime;
                      if (createdAt is Timestamp) {
                        dateTime = createdAt.toDate();
                      } else if (createdAt is String) {
                        dateTime = DateTime.parse(createdAt);
                      } else {
                        dateTime = DateTime.now();
                      }

                      final now = DateTime.now();
                      final difference = now.difference(dateTime);

                      timeString =
                          DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);

                      //   if (difference.inDays == 0) {
                      //     timeString = 'Today at ${DateFormat('hh:mm a').format(dateTime)}';
                      //   } else if (difference.inDays == 1) {
                      //     timeString = 'Yesterday at ${DateFormat('hh:mm a').format(dateTime)}';
                      //   } else {
                      //     timeString = DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
                      //   }
                    }

                    return Column(
                      children: [
                        _buildTransactionItem(
                          context,
                          title: title,
                          time: timeString,
                          amount: '${amount.toStringAsFixed(0)}',
                          outgoing: type,
                        ),
                        if (transaction != snapshot.data!.docs.last)
                          SizedBox(height: height * 0.015),
                      ],
                    );
                  }).toList(),
                ],
              );
            },
          )
        ],
      ),
    );
  }

  // 💳 Reusable Transaction Item
  Widget _buildTransactionItem(
    BuildContext context, {
    required String title,
    required String time,
    required String amount,
    required String outgoing,
  }) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.015,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7E7E7)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Left Part - Icon + Details
          Expanded(
            child: Row(
              children: [
                Container(
                  width: width * 0.11,
                  height: width * 0.11,
                  decoration: BoxDecoration(
                    color: outgoing == ""
                        ? Colors.grey.shade300
                        : outgoing == "deducted"
                            ? const Color(0xFFFFCDD2)
                            : const Color(0xFFD5F2E5),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      outgoing == ""
                          ? "assets/icons/faq.svg"
                          : outgoing == "deducted"
                              ? 'assets/icons/arrow_out.svg'
                              : 'assets/icons/arrow_in.svg',
                      width: width * 0.04,
                      height: width * 0.04,
                      color: outgoing == ""
                          ? Colors.black
                          : outgoing == "deducted"
                              ? Color(0xFFD32F2F)
                              : Color(0xFF0B9061),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.04),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF111111),
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: height * 0.003),
                      Text(
                        time,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF626262),
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right Side Amount
          SizedBox(width: width * 0.02), // optional spacing
          Text(
            outgoing == ""
                ? "₹$amount"
                : outgoing == "credited"
                    ? "+ ₹$amount"
                    : "- ₹$amount",
            style: TextStyle(
              color: outgoing == ""
                  ? Colors.black
                  : outgoing == "credited"
                      ? Colors.green
                      : Colors.red,
              fontSize: width * 0.037,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class AddMoneyPopup1 extends StatefulWidget {
  const AddMoneyPopup1({super.key});

  @override
  State<AddMoneyPopup1> createState() => _AddMoneyPopup1State();
}

class _AddMoneyPopup1State extends State<AddMoneyPopup1> {
  bool showExpanded = false;
  final TextEditingController _amountController =
      TextEditingController(text: "1500");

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
        'createdAt': Timestamp.now(), // ✅ USE THIS INSTEAD
      };

      currentTransactions.add(newTransaction);

      // Update wallet
      await walletRef.set({
        'balance': currentBalance + topUpAmount!,
        'lastTransactionId': nextTransactionId,
        'updatedAt':
            FieldValue.serverTimestamp(), // ✅ This is fine at root level
        'transactions': currentTransactions,
      }, SetOptions(merge: true));

      final userid = FirebaseAuth.instance.currentUser!.uid;
      final now = DateTime.now().toIso8601String();
      final txRef = FirebaseFirestore.instance.collection('p_transactions');

      await txRef.add({
        "id": "TOPUP$now", // or any ID scheme
        "userid": userid,
        "status": "credited", // <-- matches what UI expects
        "price": topUpAmount, // top‑up amount
        "perform_time": now,
        "status_description": "Amount credited to wallet",
      });

      if (!mounted) return;

      Navigator.of(context).pop();
      snackBarMsg("Wallet Updated Sucessfully");
    } catch (e, st) {
      debugPrint('🔥 Wallet update failed: $e');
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

            // ✅ Editable Amount Box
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
                    '₹',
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

            // ✅ Continue button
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
                    print("✅ Entered Amount: ₹$enteredAmount");
                    topUpAmount = enteredAmount;
                    openCheckout(enteredAmount);
                  } else {
                    snackBarMsg('Minimum amount is ₹500');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Minimum amount is ₹500')),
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

class AddMoneyPopup extends StatefulWidget {
  const AddMoneyPopup({super.key});

  @override
  State<AddMoneyPopup> createState() => _AddMoneyPopupState();
}

class _AddMoneyPopupState extends State<AddMoneyPopup> {
  bool showExpanded = false;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      //height: height*0.65,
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
            SizedBox(height: height * 0.02),

            // Amount Box
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(width * 0.04),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0B9061), width: 1),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                '2000',
                style: GoogleFonts.inter(
                  color: const Color(0xFF111111),
                  fontSize: width * 0.045,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
            SizedBox(height: height * 0.03),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select Payment Method',
                style: GoogleFonts.inter(
                  color: const Color(0xFF414141),
                  fontSize: width * 0.045,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
            SizedBox(height: height * 0.015),

            // Existing payment cards
            _paymentCard(
              context,
              borderColor: const Color(0xFF111111),
              iconPath: 'assets/icons/visa.svg',
              title: '**** **** **** 8970',
              subtitle: 'Expires: 12/26',
            ),
            SizedBox(height: height * 0.015),
            _paymentCard(
              context,
              borderColor: const Color(0xFFE7E7E7),
              iconPath: 'assets/icons/visa.svg',
              title: '**** **** **** 4321',
              subtitle: 'Expires: 09/27',
            ),
            SizedBox(height: height * 0.015),
            _paymentCard(
              context,
              borderColor: const Color(0xFFE7E7E7),
              iconPath: 'assets/icons/visa.svg',
              title: 'mailaddress@mail.com',
              subtitle: 'UPI ID',
            ),
            SizedBox(height: height * 0.02),

            // Add Payment Method section (toggle)
            GestureDetector(
              onTap: () {
                setState(() {
                  showExpanded = !showExpanded;
                });
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: showExpanded
                    ? _expandedAddPayment(context)
                    : Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          key: const ValueKey("collapsed"),
                          height: height * 0.05,
                          padding:
                              EdgeInsets.symmetric(horizontal: width * 0.04),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFE7E7E7), width: 1),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add, color: Color(0xFF343434)),
                              SizedBox(width: width * 0.02),
                              Text(
                                'Add Payment Method',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF343434),
                                  fontSize: width * 0.032,
                                  fontWeight: FontWeight.w600,
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),

            SizedBox(height: height * 0.03),

            // Continue button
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
                  showDialog(
                    context: context,
                    barrierDismissible: false, // user must tap button to close
                    barrierColor:
                        Colors.black.withOpacity(0.4), // dim background
                    builder: (context) {
                      return Center(
                        child: Material(
                          color: Colors.transparent,
                          child: AddSuccessPopup(),
                        ),
                      );
                    },
                  );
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

  Widget _paymentCard(
    BuildContext context, {
    required Color borderColor,
    required String iconPath,
    required String title,
    required String subtitle,
  }) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: width * 0.08,
            height: height * 0.03,
          ),
          SizedBox(width: width * 0.03),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: const Color(0xFF5A5A5A),
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: const Color(0xFFB7B7B7),
                  fontSize: width * 0.035,
                  fontWeight: FontWeight.w500,
                  height: 1.36,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _expandedAddPayment(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      key: const ValueKey("expanded"),
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7E7E7), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              const Icon(Icons.add, color: Color(0xFF343434)),
              SizedBox(width: width * 0.02),
              Text(
                'Add Payment Method',
                style: GoogleFonts.inter(
                  color: const Color(0xFF343434),
                  fontSize: width * 0.032,
                  fontWeight: FontWeight.w600,
                  height: 1.7,
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.02),
          Column(
            children: [
              _inputBox(context, 'Select Bank'),
              SizedBox(height: height * 0.015),
              _inputBox(context, 'Enter Account Number'),
            ],
          ),
          SizedBox(height: height * 0.02),
          GestureDetector(
            onTap: () {
              setState(() {
                showExpanded = false; // collapse on Save
              });
            },
            child: Container(
              width: width * 0.3,
              padding: EdgeInsets.symmetric(vertical: height * 0.012),
              decoration: BoxDecoration(
                color: const Color(0xFF0B9061),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'Save',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputBox(BuildContext context, String hintText) {
    final width = MediaQuery.of(context).size.width;
    return Container(
      width: double.infinity,
      height: 48,
      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE7E7E7), width: 1),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        hintText,
        style: GoogleFonts.inter(
          color: const Color(0xFFB3B3B3),
          fontSize: width * 0.036,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class AddSuccessPopup extends StatelessWidget {
  const AddSuccessPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: width * 0.9,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.06,
        vertical: height * 0.03,
      ),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: height * 0.6, // Limit height to 60%
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Top Right Close Icon
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: width * 0.05,
                    color: const Color(0xFF5A5A5A),
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),

              // Tick SVG
              Center(
                child: Container(
                  height: width * 0.22,
                  width: width * 0.22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset('assets/icons/tick.svg'),
                ),
              ),

              SizedBox(height: height * 0.03),

              // Title & Subtitle
              Center(
                child: Column(
                  children: [
                    Text(
                      'Add Success',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF111111),
                        fontSize: width * 0.055,
                        fontWeight: FontWeight.w500,
                        height: 1.27,
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text(
                      'Your money has been added successfully',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF626262),
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.03),

              // Amount section
              Center(
                child: Column(
                  children: [
                    Text(
                      'Amount',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF626262),
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: height * 0.005),
                    Text(
                      '₹500',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF111111),
                        fontSize: width * 0.09,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.04),

              // Button
              SizedBox(
                width: double.infinity,
                height: height * 0.065,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B9061),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Back to Home',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
