import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'coin_delivery_controller.dart';
import 'cart_summary_screen.dart';

class CoinSelectionScreen extends StatelessWidget {
  const CoinSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CoinDeliveryController>();

    // Dynamic Colors based on Metal
    Color primaryColor;
    Color lightColor;
    String heroImage;
    List<double> weights; // in grams

    return Obx(() {
      final isGold = controller.selectedMetal.value == 'Gold';
      String bannerImage;
      if (isGold) {
        primaryColor = const Color(0xFFFFE082); // Amber 200
        lightColor = const Color(0xFFFFF8E1); // Amber 50
        heroImage = "assets/images/gullak/goldCoin.png"; // Gold Coin
        bannerImage = "assets/images/gullak/goldcoinbg.png";
        weights = [0.1, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0];
      } else {
        primaryColor =
            const Color(0xFF0D4731); // Darker blue/green to match silver bg
        lightColor = const Color(0xFFE3F2FD); // Blue 50
        heroImage = "assets/images/gullak/silverCoin.png"; // Silver Coin
        bannerImage = "assets/images/gullak/silvercoinbg.png";
        weights = [10.0, 20.0, 50.0, 100.0, 250.0, 500.0, 1000.0];
      }

      final Color contentColor = isGold ? Colors.black87 : Colors.white;

      return Scaffold(
        backgroundColor:
            isGold ? lightColor : const Color(0xFF031424), // Match silver bg
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: contentColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            "Choose coin",
            style: GoogleFonts.plusJakartaSans(
              color: contentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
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
                  color: contentColor,
                ),
              ),
            )
          ],
        ),
        body: Column(
          children: [
            // Hero Image Area
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isGold
                    ? lightColor
                    : const Color(0xFF031424), // Prevent edge bleed
                image: DecorationImage(
                  image: AssetImage(bannerImage),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Content List
            Expanded(
              child: Container(
                transform:
                    Matrix4.translationValues(0, -30, 0), // Slight overlap
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    // Security Banner
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9), // Light Green
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.verified_user,
                              color: Color(0xFF2E7D32), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            "${isGold ? '24k Pure Gold' : '999 Pure Silver'} Secured via Augmont",
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Coin List
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        itemCount: weights.length,
                        separatorBuilder: (_, __) => const Divider(height: 20),
                        itemBuilder: (context, index) {
                          double w = weights[index];
                          String weightStr = w < 1.0
                              ? "${w}gm"
                              : "${w.toInt()}gm"; // 0.1gm vs 1gm
                          double price = controller.getPrice(
                              controller.selectedMetal.value, w);
                          String priceStr = controller.formatPrice(price);
                          String key = weightStr; // Simple key

                          return Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    weightStr,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${controller.selectedMetal.value} Price: ₹$priceStr",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),

                              // Add Button / Counter
                              Obx(() {
                                int qty = controller.getQuantity(key);
                                if (qty == 0) {
                                  return OutlinedButton(
                                    onPressed: () => controller.addToCart(key),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Color(0xFF1B4D3E)),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 6),
                                    ),
                                    child: Text(
                                      "ADD",
                                      style: GoogleFonts.plusJakartaSans(
                                        color: const Color(0xFF1B4D3E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                } else {
                                  // Counter UI
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B4D3E),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        InkWell(
                                          onTap: () =>
                                              controller.removeFromCart(key),
                                          child: const Icon(Icons.remove,
                                              color: Colors.white, size: 16),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          "$qty",
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        InkWell(
                                          onTap: () =>
                                              controller.addToCart(key),
                                          child: const Icon(Icons.add,
                                              color: Colors.white, size: 16),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Bar
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Obx(() {
                double total = controller.cartTotalValue;
                int count = controller.totalItems;

                if (count == 0) {
                  return Container(
                    width: double.infinity,
                    height: 50,
                    alignment: Alignment.center,
                    color: Colors.grey[200], // Disabled look
                    child: Text(
                      "Please select a coin",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey[500],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                } else {
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to Cart Summary Screen
                        Get.to(() => const CartSummaryScreen());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4D3E),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${count} Item${count > 1 ? 's' : ''} | ₹${controller.formatPrice(total)}",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Row(
                            children: [
                              Text("Proceed to Pay",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward,
                                  color: Colors.white, size: 18),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                }
              }),
            ),
          ],
        ),
      );
    });
  }
}
