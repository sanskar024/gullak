import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../utils/snackbar.dart';

class CheckoutScreen extends StatefulWidget {
  final double amount;
  final String metalType; // "Digital Gold" or "Silver"
  final String frequency; // "Daily", "Monthly", "One Time"
  final String weight; // e.g. "0.0234 gm"

  const CheckoutScreen({
    super.key,
    required this.amount,
    required this.metalType,
    required this.frequency,
    required this.weight,
    this.isDelivery = false,
  });

  final bool isDelivery;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _addressController.dispose();
    super.dispose();
  }

  void _openCheckout() {
    setState(() {
      _isProcessing = true;
    });

    final razorpayKey = dotenv.env['ROZORPAY_KEY'];
    final razorpayName = dotenv.env['ROZORPAY_NAME'] ?? 'Hero Store';

    // Validation for Delivery
    if (widget.isDelivery && _addressController.text.trim().isEmpty) {
      setState(() => _isProcessing = false);
      Get.snackbar("Required", "Please enter a delivery address",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (razorpayKey == null || razorpayKey.isEmpty) {
      debugPrint('Error: ROZORPAY_KEY not found in .env');
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment configuration missing (Key).')),
      );
      return;
    }

    var options = {
      'key': razorpayKey,
      'amount': (widget.amount * 100).toInt(), // amount in paise
      'name': razorpayName,
      'description': 'Purchase of ${widget.metalType}',
      'prefill': {
        'contact': FirebaseAuth.instance.currentUser?.phoneNumber ?? '',
        'email': FirebaseAuth.instance.currentUser?.email ?? ''
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment initialization failed: $e')),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 1. Create Transaction Record
      final transactionData = {
        'userId': user.uid,
        'amount': widget.amount,
        'metalType': widget.metalType,
        'weight': widget.weight,
        'frequency': widget.frequency, // "One Time" or SIP frequency
        'type': widget.frequency == "One Time" ? "Buy" : "SIP",
        'paymentId': response.paymentId,
        'orderId': response.orderId,
        'signature': response.signature,
        'status': 'success',
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (widget.isDelivery) {
        transactionData['shippingAddress'] = _addressController.text.trim();
        transactionData['isPhysicalDelivery'] = true;
      }

      await FirebaseFirestore.instance
          .collection('gullak_orders')
          .add(transactionData);

      // 2. Update User Portfolio (Optional/Sidebar logic - assuming gullak_portfolio collection)
      // This is a simplified increment. Real logic might need atomic transactions for precision.
      final portfolioRef = FirebaseFirestore.instance
          .collection('gullak_portfolio')
          .doc(user.uid);

      // We need to parse weight string to number for addition (removing " gm")
      double weightValue = 0.0;
      try {
        weightValue =
            double.parse(widget.weight.replaceAll(RegExp(r'[^0-9.]'), ''));
      } catch (e) {
        print("Error parsing weight for portfolio update: $e");
      }

      final metalField = widget.metalType == "Silver"
          ? "silver_balance_gm"
          : "gold_balance_gm";

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(portfolioRef);

        if (!snapshot.exists) {
          transaction.set(portfolioRef, {
            metalField: weightValue,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          final currentBalance =
              (snapshot.data()?[metalField] ?? 0.0) as double;
          transaction.update(portfolioRef, {
            metalField: currentBalance + weightValue,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      // Show Success Message and Go Back
      Get.snackbar(
        "Payment Successful",
        "Your ${widget.metalType} purchase was successful!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Delay to let user see the message
      Future.delayed(const Duration(seconds: 2), () {
        // Ideally navigate to a success summary screen, but popping is safe for now
        // Using Get.back() twice if needed or off to home
        Get.offAllNamed('/gullak_home');
      });
    } catch (e) {
      debugPrint("Error saving transaction: $e");
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment succeeded but failed to record: $e')),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      _isProcessing = false;
    });
    debugPrint("Payment Error: ${response.code} - ${response.message}");
    Get.snackbar(
      "Payment Failed",
      "Error: ${response.message}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() {
      _isProcessing = false;
    });
    Get.snackbar(
      "External Wallet",
      "Selected wallet: ${response.walletName}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color creamBg = Color(0xFFFFFDF2);
    const Color darkGreen = Color(0xFF1B4D3E);
    const Color textDark = Color(0xFF2D2D2D);

    // Determine Autosave vs Buy text
    final bool isSIP = widget.frequency != "One Time";
    final String actionText = isSIP ? "Autosave" : "Pay";
    final String titleFrequency =
        isSIP ? "${widget.frequency} Autosave" : "Buying";

    return Scaffold(
      backgroundColor: creamBg,
      appBar: AppBar(
        backgroundColor: creamBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textDark),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Checkout",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(
              "Need Help?",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textDark,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 150), // Space for bottom bar
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Summary Section
                Text(
                  titleFrequency,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "₹ ${widget.amount.toStringAsFixed(0)}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "in ${widget.metalType} (${widget.weight})",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "3% GST Applicable on all transactions",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 16),

                // Powered By
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "powered by ",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    // UPI Autopay Placeholder Logic (Text or Icon)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Text("UPI",
                          style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.grey[700])),
                    ),
                    Text(
                      " Autopay >",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Address Section (if Delivery)
                if (widget.isDelivery) _buildAddressInput(),

                // Offers Cards
                _buildOfferCard("Offers", "View all offers"),
                _buildOfferCard("Payment Offers", "View all offers"),

                const SizedBox(height: 20),

                // Payment Options
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Pay via UPI",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPaymentIcon("PhonePe", "phonepay_logo.svg"),
                          _buildPaymentIcon("GPay", "googlepay_logo.svg"),
                          _buildPaymentIcon("BHIM", "bhim"), // Custom handling
                          _buildPaymentIcon("Other UPI", "more"),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Bar
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Secured Badge
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: const Color(0xFFE8F5E9), // Light green
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.verified_user_outlined,
                            size: 16, color: darkGreen),
                        const SizedBox(width: 8),
                        Text(
                          "100% secured payment",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _openCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isProcessing
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white))
                            : Text(
                                "$actionText ₹${widget.amount.toStringAsFixed(0)}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(String title, String action) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified,
              color: Colors.purpleAccent), // Placeholder badge
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  action,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF1B4D3E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward,
                    size: 12, color: Color(0xFF1B4D3E)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentIcon(String label, String assetName) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          padding: const EdgeInsets.all(10), // Padding for inner icon
          child: _getIconContent(assetName),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressInput() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFF1B4D3E)),
              const SizedBox(width: 8),
              Text(
                "Delivery Address",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Enter full address with Pincode...",
              hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _getIconContent(String assetName) {
    if (assetName == "bhim") {
      return Center(
        child: Text(
          "BHIM",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
      );
    }
    if (assetName == "more") {
      return Center(
        child: Text(
          "see\nmore",
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      );
    }

    // SVG Handling
    if (assetName.endsWith(".svg")) {
      return SvgPicture.asset(
        "assets/images/$assetName",
        fit: BoxFit.contain,
      );
    }

    return const Icon(Icons.payment); // Fallback
  }
}
