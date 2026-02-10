import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'coin_delivery_controller.dart';
import 'coin_selection_screen.dart';

class CoinDeliveryLandingScreen extends StatelessWidget {
  const CoinDeliveryLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CoinDeliveryController());

    return Scaffold(
      backgroundColor: Colors.white, // Prevent theme bleed
      body: Column(
        children: [
          // Top Section with Background Image
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white, // Prevent theme bleed at edges
              image: DecorationImage(
                image: AssetImage("assets/images/gullak/deliveryCoinbg.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 24.0, right: 24.0, top: 12.0, bottom: 40.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back Button
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child:
                              const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Text(
                          "Deliver Coin",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Features List
                        _buildFeatureRow(Icons.verified_user_outlined,
                            "100% | 999 Pure Gold & Silver Coins"),
                        const SizedBox(height: 12),
                        _buildFeatureRow(Icons.local_shipping_outlined,
                            "Delivery within 10-14 days"),
                        const SizedBox(height: 12),
                        _buildFeatureRow(
                            Icons.shield_outlined, "Insurance Protected"),

                        // Minimum height spacer to ensure background covers enough area
                        // and pushes bottom content down
                        const SizedBox(height: 180),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Section
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What would you like to get delivered?",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gold Option
                    _buildOptionCard(
                        context,
                        "Gold",
                        "assets/images/gullak/goldCoin.png",
                        const Color(0xFFFFF9C4), // Light Yellow
                        () {
                      controller.selectedMetal.value = 'Gold';
                      Get.to(() => const CoinSelectionScreen());
                    }),

                    const SizedBox(height: 16),

                    // Silver Option
                    _buildOptionCard(
                        context,
                        "Silver",
                        "assets/images/gullak/silverCoin.png",
                        const Color(0xFFEEEEEE), // Light Grey
                        () {
                      controller.selectedMetal.value = 'Silver';
                      Get.to(() => const CoinSelectionScreen());
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionCard(BuildContext context, String title, String asset,
      Color bgColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D2D2D),
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child:
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
