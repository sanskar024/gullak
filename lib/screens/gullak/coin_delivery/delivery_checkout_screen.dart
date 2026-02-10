import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'coin_delivery_controller.dart';

class DeliveryCheckoutScreen extends StatefulWidget {
  const DeliveryCheckoutScreen({super.key});

  @override
  State<DeliveryCheckoutScreen> createState() => _DeliveryCheckoutScreenState();
}

class _DeliveryCheckoutScreenState extends State<DeliveryCheckoutScreen> {
  late Razorpay _razorpay;
  bool _isProcessing = false;
  final controller = Get.find<CoinDeliveryController>();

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
    super.dispose();
  }

  void _openCheckout() {
    setState(() => _isProcessing = true);

    final razorpayKey = dotenv.env['ROZORPAY_KEY'];
    final razorpayName = dotenv.env['ROZORPAY_NAME'] ?? 'Gullaks';

    if (razorpayKey == null || razorpayKey.isEmpty) {
      debugPrint('Error: ROZORPAY_KEY not found in .env');
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment configuration missing.')),
      );
      return;
    }

    final totalAmount = controller.cartTotalValue;
    final isGold = controller.selectedMetal.value == 'Gold';
    final coinLabel = isGold ? 'gold' : 'silver';

    var options = {
      'key': razorpayKey,
      'amount': (totalAmount * 100).toInt(), // amount in paise
      'name': razorpayName,
      'description': 'Delivery of ${controller.totalItems} $coinLabel coin(s)',
      'prefill': {
        'contact': FirebaseAuth.instance.currentUser?.phoneNumber ?? '',
        'email': FirebaseAuth.instance.currentUser?.email ?? '',
      },
      'external': {
        'wallets': ['paytm']
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment initialization failed: $e')),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final isGold = controller.selectedMetal.value == 'Gold';

      // Calculate total weight
      double totalWeight = 0.0;
      controller.cartItems.forEach((weightStr, qty) {
        try {
          double w = double.parse(weightStr.replaceAll(RegExp(r'[^0-9.]'), ''));
          totalWeight += w * qty;
        } catch (e) {
          // ignore
        }
      });

      // Build item details for the order
      final List<Map<String, dynamic>> itemDetails = [];
      controller.cartItems.forEach((weightStr, qty) {
        double w =
            double.tryParse(weightStr.replaceAll(RegExp(r'[^0-9.]'), '')) ??
                0.0;
        double price = controller.getPrice(controller.selectedMetal.value, w);
        itemDetails.add({
          'weight': weightStr,
          'quantity': qty,
          'pricePerUnit': price,
          'total': price * qty,
        });
      });

      final orderData = {
        'userId': user.uid,
        'amount': controller.cartTotalValue,
        'metalType': controller.selectedMetal.value,
        'totalWeight': '${totalWeight}gm',
        'totalCoins': controller.totalItems,
        'items': itemDetails,
        'type': 'CoinDelivery',
        'frequency': 'One Time',
        'shippingAddress': controller.deliveryAddress.value,
        'paymentId': response.paymentId,
        'orderId': response.orderId,
        'signature': response.signature,
        'status': 'success',
        'deliveryStatus': 'processing',
        'isPhysicalDelivery': true,
        'estimatedDelivery': '10-14 days',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('gullak_orders')
          .add(orderData);

      if (!mounted) return;

      setState(() => _isProcessing = false);

      // Show success and navigate
      Get.snackbar(
        "Order Placed Successfully! 🎉",
        "Your ${isGold ? 'gold' : 'silver'} coin(s) will be delivered in 10-14 days",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      Future.delayed(const Duration(seconds: 2), () {
        Get.offAllNamed('/gullak_home');
      });
    } catch (e) {
      debugPrint("Error saving order: $e");
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment succeeded but failed to record: $e')),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() => _isProcessing = false);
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
    setState(() => _isProcessing = false);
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
    final isGold = controller.selectedMetal.value == 'Gold';
    const Color darkGreen = Color(0xFF1B4D3E);
    final Color accentColor = isGold ? darkGreen : const Color(0xFF37474F);
    final Color scaffoldBg =
        isGold ? const Color(0xFFFFFDF2) : const Color(0xFFF5F7FA);
    final Color ribbonColor =
        isGold ? const Color(0xFFFFD700) : const Color(0xFFB0BEC5);

    final totalAmount = controller.cartTotalValue;
    final totalCoins = controller.totalItems;
    final coinLabel = isGold ? 'gold' : 'silver';

    // Get user name
    final userName =
        FirebaseAuth.instance.currentUser?.displayName ?? 'Customer';
    final address = controller.deliveryAddress.value;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D2D2D)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Checkout",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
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
                color: const Color(0xFF2D2D2D),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 160),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Delivery Summary
                Text(
                  "Delivering $totalCoins $coinLabel coin${totalCoins > 1 ? 's' : ''}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "₹${totalAmount.toStringAsFixed(2)}",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    text: "from ",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                    children: [
                      TextSpan(
                        text: "Gullaks",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // View Breakdown Chip
                GestureDetector(
                  onTap: () => _showBreakdownSheet(context),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "View breakdown",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.north_east,
                            size: 14, color: Color(0xFF2D2D2D)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Delivery Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Delivering to $userName",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    address.isNotEmpty
                                        ? address
                                        : "No address provided",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: Colors.grey[500],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text(
                                "Edit",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Delivery Timeline Bar
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              ribbonColor.withOpacity(0.3),
                              ribbonColor.withOpacity(0.6),
                            ],
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user,
                                size: 16, color: accentColor),
                            const SizedBox(width: 8),
                            Text(
                              "Secure Delivery in 10-14 days",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Gift ribbon icon for gold
                            if (isGold)
                              const Text("🎁", style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Pay via UPI Section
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
                          color: const Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPaymentIcon("PhonePe", "phonepay_logo.svg"),
                          _buildPaymentIcon("GPay", "googlepay_logo.svg"),
                          _buildPaymentIcon("BHIM", "bhim"),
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
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Secured Badge
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: const Color(0xFFE8F5E9),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_user_outlined,
                            size: 16, color: accentColor),
                        const SizedBox(width: 8),
                        Text(
                          "100% secured payment",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: accentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Proceed Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _openCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _isProcessing
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white),
                              )
                            : Text(
                                "Proceed",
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
          padding: const EdgeInsets.all(10),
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
    if (assetName.endsWith(".svg")) {
      return SvgPicture.asset(
        "assets/images/$assetName",
        fit: BoxFit.contain,
      );
    }
    return const Icon(Icons.payment);
  }

  void _showBreakdownSheet(BuildContext context) {
    final isGold = controller.selectedMetal.value == 'Gold';
    final Color accentColor =
        isGold ? const Color(0xFF1B4D3E) : const Color(0xFF37474F);

    // Calculate breakdown
    double totalWeight = 0.0;
    controller.cartItems.forEach((weightStr, qty) {
      try {
        double w = double.parse(weightStr.replaceAll(RegExp(r'[^0-9.]'), ''));
        totalWeight += w * qty;
      } catch (e) {
        // ignore
      }
    });

    double baseRate = isGold
        ? controller.liveGoldRate24k.value
        : controller.liveSilverRate.value;
    double baseAmount = baseRate * totalWeight;
    double gstAmount = baseAmount * controller.gstRate;
    double deliveryMaking = controller.cartTotalValue - baseAmount - gstAmount;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Price Breakdown",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _breakdownRow("Base Amount", "₹${baseAmount.toStringAsFixed(2)}"),
              _breakdownRow("GST @3%", "₹${gstAmount.toStringAsFixed(2)}"),
              _breakdownRow(
                  "Delivery & Making", "₹${deliveryMaking.toStringAsFixed(0)}"),
              _breakdownRow("Insurance", "₹0 (Free)"),
              const SizedBox(height: 12),
              Divider(color: Colors.grey[200]),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "₹${controller.cartTotalValue.toStringAsFixed(2)}",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _breakdownRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
