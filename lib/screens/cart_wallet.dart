import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/screens/subscribe_sucess.dart';
import 'package:cluckandegg/screens/wallet_screen.dart';
import 'package:cluckandegg/utils/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'daily_subscription.dart';

class CartWallet extends StatefulWidget {
  final RxString startdate;
  final RxString time;
  final Map<String, dynamic> product;
  final RxString type;
  final RxString productvariant;
  final RxInt productprice;
  final RxString startTime;
  final RxString endTime;



  const CartWallet({Key? key, required this.startdate,required this.time,
    required this.product,required this.type,
    required this.productvariant,required this.productprice, required this.startTime,required this.endTime
}) : super(key: key);

  @override
  State<CartWallet> createState() => _CartWalletState();
}

class _CartWalletState extends State<CartWallet> {




  @override
  Widget build(BuildContext context) {



    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;



    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
          onPressed: () {
            Get.back();
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Add Money',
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10,),
           ProductItemWidget(product: widget.product, productvariant: widget.productvariant,
             productprice: widget.productprice, type: widget.type,),
          SizedBox(height: 10,),
          WalletTileWidget(),
          IconTextRowWidget(),
          Spacer(),
          SubscribeButtonWidget(
            productprice: widget.productprice,
            product: widget.product,
            productvariant: widget.productvariant,
            type: widget.type,
            startdate: widget.startdate,
            time: widget.time,
            startTime: widget.startTime,
            endTime: widget.endTime,
          ),
          SizedBox(height: height*0.1,),
        ],
      ),

    );

  }
}



class ProductItemWidget extends StatelessWidget {
  final Map<String, dynamic> product;

  final RxString productvariant;

  final RxInt productprice;
  final RxString type;



  ProductItemWidget({required this.product,
    required this.productvariant,required this.productprice,
  required this.type
    ,});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.015,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟩 Product Image
          Container(
            width: width * 0.13,
            height: height * 0.07,
            decoration: BoxDecoration(
              color: const Color(0xFFE9EBEE),
              borderRadius: BorderRadius.circular(6),
              image: DecorationImage(
                image: NetworkImage("${product['img']}"),
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: width * 0.04),

          // 🟩 Product Name + Quantity
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['title']['en'] ?? 'NA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF191919),
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  productvariant.toString()??'',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF7F7F7F),
                    fontSize: width * 0.03,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: width * 0.03),

          // 🟩 Price + Weekday Plan
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${productprice}/pack',
                style: GoogleFonts.inter(
                  color: const Color(0xFF191919),
                  fontSize: width * 0.037,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: height * 0.005),
              Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/wallet.svg', // ⚠️ your SVG path here
                    width: width * 0.035,
                    height: width * 0.035,
                    color: const Color(0xFF626262),
                  ),
                  SizedBox(width: width * 0.01),
                  Text(
                    '${type} Plan',
                    style: GoogleFonts.nunitoSans(
                      color: const Color(0xFF626262),
                      fontSize: width * 0.032,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WalletTileWidget extends StatefulWidget {
  const WalletTileWidget({super.key});

  @override
  State<WalletTileWidget> createState() => _WalletTileWidgetState();
}

class _WalletTileWidgetState extends State<WalletTileWidget> {


  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🟩 SVG Icon
          Container(
            width: width * 0.08,
            height: width * 0.08,
            decoration: BoxDecoration(
              color: const Color(0xFF191919),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/wallet.svg', // ⚠️ Replace with your icon
                width: width * 0.07,
                height: width * 0.07,
                //color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: width * 0.03),

          // 🟩 Texts: Store Wallet + ₹100.00
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Store Wallet',
                        style: GoogleFonts.nunitoSans(
                          color: const Color(0xFF343434),
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: height * 0.005),
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('wallets')
                            .doc(FirebaseAuth.instance.currentUser!.uid)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || !snapshot.data!.exists) {
                            return Text(
                              '₹0.00',
                              style: GoogleFonts.nunitoSans(
                                color: const Color(0xFF111111),
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.w700,
                              ),
                            );
                          }

                          final data = snapshot.data!.data() as Map<String, dynamic>?;
                          final balance = (data?['balance'] ?? 0).toDouble();

                          return Text(
                            '₹${balance.toStringAsFixed(2)}',
                            style: GoogleFonts.nunitoSans(
                              color: const Color(0xFF111111),
                              fontSize: width * 0.04,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),

                    ],
                  ),
                ),

                // Spacer
                const Spacer(),

                // 🟩 Right Text: Add Money
                InkWell(
                  onTap: ()
                  {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const AddMoneyPopup2(),
                    );
                  },
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Text(
                      'Add Money',
                      style: GoogleFonts.nunitoSans(
                        color: const Color(0xFF00BF62),
                        fontSize: width * 0.032,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        height: 1.4,
                      ),
                    ),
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


class IconTextRowWidget extends StatelessWidget {
  const IconTextRowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: const BoxDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟩 SVG Icon
          SvgPicture.asset(
            'assets/icons/warning.svg', // ⚠️ Replace with your SVG path
            width: width * 0.05,
            height: width * 0.05,
          ),
          SizedBox(width: width * 0.03),

          // 🟩 Text beside icon (wrapped)
          Expanded(
            child: Text(
             'Your Store Wallet will be used to pay for each order. The wallet balance will be automatically deducted for every delivery. Please keep your wallet recharged to ensure uninterrupted orders',
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(90, 90, 90, 1),
                fontSize: width * 0.03,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class SubscribeButtonWidget extends StatelessWidget {
  final RxString startdate;
  final RxString time;
  final Map<String, dynamic> product;
  final RxString type;
  final RxString productvariant;
  final RxInt productprice;
  final RxString startTime;
  final RxString endTime;
  const SubscribeButtonWidget({Key? key, required this.startdate,required this.time,
    required this.product,required this.type,
    required this.productvariant,required this.productprice, required this.startTime,required this.endTime
  }) : super(key: key);
  Future<String> _generateNextSubId() async {
    final subsRef = FirebaseFirestore.instance.collection('p_subscriptions');

    // Get the latest subscription based on 'id' field
    final querySnapshot = await subsRef
        .orderBy('subscription_id', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      // First subscription
      return 'SUB1000000001';
    } else {
      final lastId = querySnapshot.docs.first.get('subscription_id'); // ✅ use field value
      final lastNum = int.tryParse(lastId.replaceAll('SUB', '')) ?? 1000000000;
      final nextNum = lastNum + 1;
      return 'SUB$nextNum';
    }
  }

  Future<void> saveSubscriptionToFirestore(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      final uid = user.uid;

      // 🔹 Step 1: Fetch current wallet balance
      final walletDoc = await FirebaseFirestore.instance
          .collection('wallets')
          .doc(uid)
          .get();

      final walletData = walletDoc.data();
      final double walletBalance = (walletData?['balance'] ?? 0).toDouble();

      // 🔹 Step 2: Compare with price
      if (walletBalance < productprice.value) {
        snackBarMsg("Insufficient balance");
        return;
      }

      // 🔹 Step 3: Deduct price from wallet (will add later)

      // 🔹 Step 4: Generate subscription ID
      String subscriptionid = await _generateNextSubId();

      // 🔹 Step 5: Compute start timestamp in milliseconds (then to String)
      int startTimestampInt;

      if (startdate == null || startdate.trim().isEmpty) {
        // If startdate is empty → tomorrow’s date at 00:00:00
        DateTime now = DateTime.now();
        DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
        startTimestampInt = tomorrow.millisecondsSinceEpoch;
      } else {
        // If startdate has value like "31/10/2025"
        try {
          List<String> parts = startdate.split('/');
          if (parts.length == 3) {
            int day = int.parse(parts[0]);
            int month = int.parse(parts[1]);
            int year = int.parse(parts[2]);
            DateTime parsedDate = DateTime(year, month, day);
            startTimestampInt = parsedDate.millisecondsSinceEpoch;
          } else {
            startTimestampInt = DateTime.now().millisecondsSinceEpoch;
          }
        } catch (e) {
          startTimestampInt = DateTime.now().millisecondsSinceEpoch;
        }
      }

      // convert to string
      String startTimestamp = startTimestampInt.toString();

      // 🔹 Step 6: Create subscription_days array
      List<String> subscriptionDays = [startTimestamp];

     // print("🕒 Final Start Timestamp (string): $startTimestamp");
    //  print("📅 subscription_days: $subscriptionDays");

      // 🔹 Step 7: Save subscription (test mode)

    final docRef = FirebaseFirestore.instance
        .collection('p_subscriptions')
        .doc(subscriptionid);

    await docRef.set({
      'user_id': uid,
      'price': productprice.value,
      'product_id': product['uuid'] ?? '',
      'product_variant': productvariant.value,
      'status': "active",
      'type': type.value,
      'is_paused': false,
      'subscription_id': subscriptionid,
      'start_timestamp': startTimestamp,
      'next_delivery_date':startTimestamp,
      "delivery_start_time":startTime.value,
      'delivery_end_time':endTime.value,
      'subscription_days': subscriptionDays,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    debugPrint('✅ Subscription saved successfully for $uid');
    Get.to(() => SubScribeSucess(startdate: startdate, type: type));


    } catch (e) {
      debugPrint('❌ Error saving subscription: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
      rethrow;
    }
  }





  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12)
      ),
      child: InkWell(
        onTap: () {
          saveSubscriptionToFirestore(context);
        },
        child: Container(
          width: double.infinity,
          height: height * 0.065,
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.045,
            vertical: height * 0.02,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF0B9061), // Primary color
          ),
          child: Center(
            child: Text(
              'Subscribe Now',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: width * 0.042,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class AddMoneyPopup2 extends StatefulWidget {
  const AddMoneyPopup2({super.key});

  @override
  State<AddMoneyPopup2> createState() => _AddMoneyPopup2State();
}

class _AddMoneyPopup2State extends State<AddMoneyPopup2> {
  bool showExpanded = false;
  final TextEditingController _amountController = TextEditingController(text: "1500");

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
    var options = {
      'key':
     // 'rzp_test_4TrNSHC7GEqBeY',
      'rzp_live_RQdbCRwwVpL1ZG',
      'amount': (amount * 100).toInt(), // amount in paise
      'name': 'Cluck And Egg Wallet',
      'description': 'Add Money to Wallet',
    };
    razorpay.open(options);
  }

  @override
  void dispose() {
    razorpay.clear(); // removes all listeners
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final walletRef = FirebaseFirestore.instance.collection('wallets').doc(uid);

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
        'updatedAt': FieldValue.serverTimestamp(), // ✅ This is fine at root level
        'transactions': currentTransactions,
      }, SetOptions(merge: true));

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



  void _handlePaymentError()
  {
print("Error");
  }

  void _handleExternalWallet()
  {

  }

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
          bottom: MediaQuery.of(context).viewInsets.bottom + 20, // moves content above keyboard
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
              padding: EdgeInsets.symmetric(horizontal: width * 0.04, vertical: height * 0.01),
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
                        if (value.isNotEmpty && !RegExp(r'^\d+$').hasMatch(value)) {
                          final numeric = value.replaceAll(RegExp(r'[^0-9]'), '');
                          _amountController.text = numeric;
                          _amountController.selection = TextSelection.fromPosition(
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
                    topUpAmount=enteredAmount;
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




