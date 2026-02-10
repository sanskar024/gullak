import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/plan_details_screen.dart';
import 'package:HSCustomerDemo/controllers/user_schemes_controller.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/scheme_confirmation_screen.dart';

class JewellerySchemesDashboard extends StatelessWidget {
  const JewellerySchemesDashboard({super.key});

  final Color maroon = const Color(0xFF832729);
  final Color gold = const Color(0xFFD4AF37);
  final Color cream = const Color(0xFFFFFDD0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Header Section (Retained)
            _buildHeaderSection(context),

            // 2. Gold Rate Ticker (Retained)
            _buildGoldRateTicker(),

            const SizedBox(height: 24),

            // Active Schemes Section (New)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Obx(() {
                final schemesController = Get.put(UserSchemesController());
                if (schemesController.activeSchemes.isEmpty)
                  return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "YOUR ACTIVE PLANS",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...schemesController.activeSchemes
                        .map((scheme) => _buildActiveSchemeCard(scheme)),
                    const SizedBox(height: 32),
                  ],
                );
              }),
            ),

            // 3. New "Select Savings Plan" Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Grow your wealth \nin ",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 28,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E1E1E),
                          ),
                        ),
                        TextSpan(
                          text: "gold",
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 28,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Choose the path to your dream jewelry.",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Plan Cards
                  _buildPlanCard(
                    title: "Golden Harvest",
                    description:
                        "Save a fixed amount monthly towards your purchase.",
                    tag: "POPULAR",
                    icon: Icons.savings_outlined, // Placeholder for Piggy
                    bullets: [
                      "10 Monthly Installments",
                      "100% Discount on 1st Installment value",
                      "Redeem for Jewelry after maturity"
                    ],
                    buttonText: "Select Golden Harvest",
                    onTap: () => Get.to(() => const PlanDetailsScreen(
                        planType: PlanType.goldenHarvest)),
                    isPopular: true,
                  ),

                  const SizedBox(height: 16),

                  _buildPlanCard(
                    title: "Flexi Weight",
                    description:
                        "Accumulate gold grams at current market rates.",
                    tag: null,
                    icon: Icons.scale_outlined, // Placeholder for Scale
                    bullets: [
                      "Save directly in Gold Weight",
                      "Protect against future price hikes",
                      "Flexible monthly payments"
                    ],
                    buttonText: "Select Flexi Weight",
                    onTap: () => Get.to(() => const PlanDetailsScreen(
                        planType: PlanType.flexiWeight)),
                  ),

                  const SizedBox(height: 16),

                  _buildPlanCard(
                    title: "Lump Sum",
                    description: "Invest a single amount now for future value.",
                    tag: null,
                    icon: Icons.diamond_outlined, // Placeholder for Diamond
                    bullets: [
                      "One-time secure payment",
                      "Attractive interest benefits",
                      "Short lock-in period"
                    ],
                    buttonText: "Select Lump Sum",
                    onTap: () => Get.to(() =>
                        const PlanDetailsScreen(planType: PlanType.lumpSum)),
                  ),

                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSchemeCard(EnrolledScheme scheme) {
    return GestureDetector(
      onTap: () => Get.to(() => SchemeConfirmationScreen(scheme: scheme)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: maroon.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: maroon.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.stars, color: maroon, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scheme.planName,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1E1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Next Due: ${scheme.nextDueDate.day}/${scheme.nextDueDate.month}/${scheme.nextDueDate.year}",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8)),
              child: Text(
                "Active",
                style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700]),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: maroon,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),

          // Total Wealth Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Wealth",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up,
                        color: Color(0xFFD4AF37), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      "+12% this year",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Saved Value",
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text("₹0",
                          style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)), // zero state
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Gold Weight",
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.white70)),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "0.00", // zero state
                              style: GoogleFonts.playfairDisplay(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFD4AF37)),
                            ),
                            TextSpan(
                              text: " g",
                              style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70),
                            ),
                          ],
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
    );
  }

  Widget _buildGoldRateTicker() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.currency_rupee, size: 16, color: maroon),
          const SizedBox(width: 6),
          Text(
            "TODAY'S RATE ",
            style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                letterSpacing: 0.5),
          ),
          Text(
            "22k: ₹5,450/g  |  24k: ₹5,950/g",
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String description,
    required String? tag,
    required IconData icon,
    required List<String> bullets,
    required String buttonText,
    required VoidCallback onTap,
    bool isPopular = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEFEFEF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          )
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tag != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBF4E0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFB08C28),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    Text(
                      title,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(
                            0xFF832729), // Maroon title as per image
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F5F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF832729), size: 24),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 13,
              height: 1.5,
              color: const Color(0xFF555555),
            ),
          ),

          const SizedBox(height: 16),

          // Bullets
          ...bullets.map((bullet) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6.0),
                      child: Icon(Icons.diamond,
                          size: 8, color: Color(0xFFD4AF37)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildBulletText(bullet),
                    ),
                  ],
                ),
              )),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF832729),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper to bold specific parts of text if needed, simplified for now
  Widget _buildBulletText(String text) {
    // Check if text starts with "100% Discount" to bold it
    if (text.contains("100% Discount")) {
      final parts = text.split("100% Discount");
      return RichText(
          text: TextSpan(
              style: GoogleFonts.inter(
                  fontSize: 13, color: const Color(0xFF444444), height: 1.4),
              children: [
            TextSpan(
                text: "100% Discount",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFF832729))),
            TextSpan(text: parts.length > 1 ? parts[1] : ""),
          ]));
    }

    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        color: const Color(0xFF444444),
        height: 1.4,
      ),
    );
  }
}
