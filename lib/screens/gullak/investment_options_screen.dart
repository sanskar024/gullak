import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'digital_gold_details_screen.dart';
import 'silver_details_screen.dart';

class InvestmentOptionsScreen extends StatelessWidget {
  const InvestmentOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color creamyYellowBg = Color(0xFFFFFDF2);
    const Color darkText = Color(0xFF2D2D2D);

    return Scaffold(
      backgroundColor: creamyYellowBg,
      appBar: AppBar(
        backgroundColor: creamyYellowBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: Text(
          "Choose how you invest",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text(
              "Buy Assets",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // 1. Digital Gold Card
                GestureDetector(
                  onTap: () {
                    Get.to(() => const DigitalGoldDetailsScreen());
                  },
                  child: _buildOptionCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Digital Gold",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: darkText,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildDataPoint("Returns upto", "11% p.a."),
                                  const SizedBox(width: 16),
                                  _buildDataPoint("Min amount", "₹50"),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Image.asset(
                          "assets/images/gullak/vault.png",
                          width: 100,
                          height: 100,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Silver Card
                GestureDetector(
                  onTap: () {
                    Get.to(() => const SilverDetailsScreen());
                  },
                  child: _buildOptionCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Silver",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildDataPoint("Min amount", "₹100"),
                                ],
                              ),
                            ),
                            Image.asset(
                              "assets/images/gullak/silverCoin.png",
                              width: 90,
                              height: 90,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                    footer: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      color: const Color(0xFFF0E0A8), // Muted Gold/Beige
                      child: Row(
                        children: [
                          const Icon(Icons.show_chart,
                              color: Colors.purple, size: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Silver has grown 80% over last 5 years",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF5D4037),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Jewellery Card
                _buildOptionCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Jewellery Schemes",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: darkText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Plans start from",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "₹2000/month",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: darkText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Image.asset(
                            "assets/images/gullak/chain.png",
                            width: 100,
                            height: 100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                  footer: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    color: const Color(0xFFEEDCC6), // Biege
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          height: 24,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red[800],
                                  child: const Text("T",
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.white))),
                              Positioned(
                                left: 14,
                                child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.purple[800],
                                    child: const Text("C",
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white))),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Get benefits upto 100% Making Charges Off",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF5D4037),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Returns Button
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5F1), // Very light mint/grey
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.show_chart,
                        color: Color(0xFF1B4D3E), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      "Historical returns on Gold & Silver",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1B4D3E),
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_forward,
                    size: 18, color: Color(0xFF1B4D3E)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({required Widget child, Widget? footer}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            padding: const EdgeInsets.all(20),
            child: child,
          ),
          if (footer != null)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: footer,
            ),
        ],
      ),
    );
  }

  Widget _buildDataPoint(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
          ),
        ),
      ],
    );
  }
}
