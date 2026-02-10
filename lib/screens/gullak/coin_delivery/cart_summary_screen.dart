import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'coin_delivery_controller.dart';
import 'add_address_screen.dart';

class CartSummaryScreen extends StatelessWidget {
  const CartSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoinDeliveryController>();

    return Obx(() {
      final isGold = controller.selectedMetal.value == 'Gold';

      // Theme colors based on metal
      final Color headerBg =
          isGold ? const Color(0xFFFFE082) : const Color(0xFFB0BEC5);
      final Color headerLight =
          isGold ? const Color(0xFFFFF8E1) : const Color(0xFFECEFF1);
      final Color accentColor =
          isGold ? const Color(0xFF1B4D3E) : const Color(0xFF37474F);
      final Color scaffoldBg =
          isGold ? const Color(0xFFFFFDF2) : const Color(0xFFF5F7FA);
      final Color cardHighlight =
          isGold ? const Color(0xFFFFF3E0) : const Color(0xFFE3F2FD);

      // Calculate cart details
      final int totalCoins = controller.totalItems;
      final double totalAmount = controller.cartTotalValue;

      // Calculate total weight from cart items
      double totalWeight = 0.0;
      controller.cartItems.forEach((weightStr, qty) {
        try {
          double w = double.parse(weightStr.replaceAll(RegExp(r'[^0-9.]'), ''));
          totalWeight += w * qty;
        } catch (e) {
          // ignore
        }
      });

      // Price breakdown
      double baseRate = isGold
          ? controller.liveGoldRate24k.value
          : controller.liveSilverRate.value;
      double baseAmount = baseRate * totalWeight;
      double gstAmount = baseAmount * controller.gstRate;
      double deliveryMakingCharges = totalAmount - baseAmount - gstAmount;
      double insuranceCost = 0; // Free Insurance
      double netAmount = totalAmount;

      String weightUnit = 'gm';
      String weightDisplay = totalWeight < 1.0
          ? '${totalWeight.toStringAsFixed(1)}$weightUnit'
          : '${totalWeight.toStringAsFixed(totalWeight % 1 == 0 ? 0 : 1)}$weightUnit';

      return Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: headerBg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: isGold ? Colors.black87 : Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border:
                    Border.all(color: isGold ? Colors.black54 : Colors.white70),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                "Need Help?",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isGold ? Colors.black87 : Colors.white,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [headerBg, headerLight],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                children: [
                  Text(
                    "Your Cart Summary",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isGold ? Colors.black87 : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Stats Cards
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: cardHighlight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isGold
                                  ? Colors.amber.withOpacity(0.3)
                                  : Colors.blueGrey.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Total Qty",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: isGold
                                      ? Colors.brown[600]
                                      : Colors.blueGrey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                weightDisplay,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: cardHighlight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isGold
                                  ? Colors.amber.withOpacity(0.3)
                                  : Colors.blueGrey.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Total Coins",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: isGold
                                      ? Colors.brown[600]
                                      : Colors.blueGrey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "$totalCoins",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Price Breakdown Section
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildBreakdownRow(
                        "Base Amount",
                        "₹${baseAmount.toStringAsFixed(2)}",
                        isGold,
                      ),
                      const SizedBox(height: 16),
                      _buildBreakdownRow(
                        "GST @3% for $weightDisplay",
                        "₹${gstAmount.toStringAsFixed(2)}",
                        isGold,
                      ),
                      const SizedBox(height: 16),
                      _buildBreakdownRow(
                        "Delivery and Making\nCharges",
                        "₹${deliveryMakingCharges.toStringAsFixed(0)}",
                        isGold,
                      ),
                      const SizedBox(height: 16),
                      // Insurance with strikethrough
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Insurance Cost",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                "₹100",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: Colors.red,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "₹0",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Divider(color: Colors.grey[200]),
                      const SizedBox(height: 16),
                      // Net Amount
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Net amount payable",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  // Show price breakdown bottom sheet
                                  _showBreakdownSheet(
                                      context, controller, isGold);
                                },
                                child: Text(
                                  "View Breakdown",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: accentColor,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "₹${netAmount.toStringAsFixed(2)}",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Proceed Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              color: scaffoldBg,
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const AddAddressScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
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
      );
    });
  }

  Widget _buildBreakdownRow(String label, String value, bool isGold) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  void _showBreakdownSheet(
      BuildContext context, CoinDeliveryController controller, bool isGold) {
    final Color accentColor =
        isGold ? const Color(0xFF1B4D3E) : const Color(0xFF37474F);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        // Build detailed item-wise breakdown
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
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              ...controller.cartItems.entries.map((entry) {
                final weightStr = entry.key;
                final qty = entry.value;
                double w = double.tryParse(
                        weightStr.replaceAll(RegExp(r'[^0-9.]'), '')) ??
                    0.0;
                double price =
                    controller.getPrice(controller.selectedMetal.value, w);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$weightStr × $qty",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      Text(
                        "₹${(price * qty).toStringAsFixed(2)}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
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
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
