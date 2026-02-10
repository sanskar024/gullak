import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'silver_controller.dart';
import 'checkout_screen.dart';
import 'identity_verification_screen.dart';

class SilverDetailsScreen extends StatelessWidget {
  const SilverDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(SilverController());

    // Theme Colors
    const Color darkGreen = Color(0xFF1B4D3E);
    const Color creamBg = Color(0xFFFFFDF2);
    const Color goldGradientStart = Color(0xFFFBE8A6); // Light Gold
    const Color goldGradientEnd =
        Color(0xFFD4AF37); // Darker Gold, adjust to match image
    // Actually the image looks more like FFE599 to FFC107 or similar light yellow
    const Color cardColor = Color(0xFFF6DE9F); // Approximate flat or gradient

    return Scaffold(
      backgroundColor: creamBg, // White/Cream background from image
      appBar: AppBar(
        backgroundColor: darkGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Silver",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          // Top Section (Scrollable if needed, but aim for fit)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  Text(
                    "Projected 5 year returns",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Gold/Yellow Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF5C3), Color(0xFFE8C872)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Obx(() {
                      if (controller.investmentType.value == 'SIP') {
                        return Column(
                          children: [
                            Text(
                              "${controller.projectedReturnsWeight.value.toStringAsFixed(2)} gm",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2D2D2D),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "worth ₹${controller.formattedProjectedValue}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                color: const Color(0xFF4A4A4A),
                              ),
                            ),
                          ],
                        );
                      } else {
                        // One Time
                        return Column(
                          children: [
                            Text(
                              "₹ ${controller.formattedTotalAmount}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2D2D2D),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "for ${controller.oneTimeWeight.value >= 1000 ? '${(controller.oneTimeWeight.value / 1000).toStringAsFixed(0)} kg' : '${controller.oneTimeWeight.value.toInt()} gm'}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                color: const Color(0xFF4A4A4A),
                              ),
                            ),
                          ],
                        );
                      }
                    }),
                  ),

                  const SizedBox(height: 20),

                  // Performance Button
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9), // Light green tint
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.show_chart,
                            size: 16, color: darkGreen),
                        const SizedBox(width: 8),
                        Text(
                          "View silver performance",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_outward,
                            size: 12, color: darkGreen),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Silver Image
                  SizedBox(
                    height: 150,
                    child: Image.asset(
                      "assets/images/gullak/silverCoin.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Controls Container
          Container(
            padding:
                const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 32),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle Switch (SIP / One Time)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildToggleBtn("Setup SIP", controller, "SIP"),
                      _buildToggleBtn("One time", controller, "One Time"),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // SIP Specific Controls: Frequency, Date
                Obx(() {
                  if (controller.investmentType.value == 'SIP') {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildFreqBtn("Monthly", controller),
                            _buildFreqBtn("Weekly", controller),
                            _buildFreqBtn("Daily", controller),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => _showDatePicker(context, controller),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "On every ",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14, color: Colors.grey[600]),
                              ),
                              Text(
                                "${controller.sipDate.value}${_getDaySuffix(controller.sipDate.value)}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down,
                                  size: 16, color: darkGreen),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Text(
                      "Choose investment quantity",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    );
                  }
                }),

                const SizedBox(height: 24),

                // Amount / Weight Input
                Obx(() {
                  bool isSIP = controller.investmentType.value == 'SIP';
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCircleBtn(Icons.remove, () {
                        if (isSIP) {
                          if (controller.sipAmount.value > 500)
                            controller.sipAmount.value -= 500;
                        } else {
                          if (controller.oneTimeWeight.value > 100)
                            controller.oneTimeWeight.value -= 100;
                        }
                      }),
                      const SizedBox(width: 20),
                      Text(
                        isSIP
                            ? "₹ ${controller.formattedSipAmount}"
                            : "${controller.formattedOneTimeWeight} gm",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(width: 20),
                      _buildCircleBtn(Icons.add, () {
                        if (isSIP) {
                          controller.sipAmount.value += 500;
                        } else {
                          controller.oneTimeWeight.value += 100;
                        }
                      }),
                    ],
                  );
                }),

                const SizedBox(height: 10),

                // Slider
                Obx(() {
                  bool isSIP = controller.investmentType.value == 'SIP';
                  double val = isSIP
                      ? controller.sipAmount.value
                      : controller.oneTimeWeight.value;
                  double min = isSIP ? 500 : 100;
                  double max = isSIP ? 50000 : 5000;
                  int divs = isSIP ? 99 : 49;

                  return SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: darkGreen,
                      inactiveTrackColor: Colors.grey[200],
                      thumbColor: darkGreen,
                      trackHeight: 4,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 10),
                    ),
                    child: Slider(
                      value: val,
                      min: min,
                      max: max,
                      divisions: divs,
                      onChanged: (v) {
                        if (isSIP) {
                          controller.sipAmount.value = v;
                        } else {
                          controller.oneTimeWeight.value = v;
                        }
                      },
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (controller.investmentType.value == 'SIP') {
                        _showReviewModal(context, controller);
                      } else {
                        // One Time flow
                        final double amount = controller.totalAmount.value;

                        // Check KYC Limit (2 Lakhs)
                        if (amount > 200000) {
                          _showKYCWarningModal(context, controller);
                        } else {
                          final String weightStr =
                              "${controller.oneTimeWeight.value} gm";
                          Get.to(() => CheckoutScreen(
                                amount: amount,
                                metalType: "Silver",
                                frequency: "One Time",
                                weight: weightStr,
                              ));
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Obx(() => Text(
                          controller.investmentType.value == 'SIP'
                              ? "Review Plan"
                              : "View Summary",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(
      String label, SilverController controller, String type) {
    return Obx(() {
      bool isSelected = controller.investmentType.value == type;
      return GestureDetector(
        onTap: () => controller.investmentType.value = type,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1B4D3E) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildFreqBtn(String label, SilverController controller) {
    return Obx(() {
      bool isSelected = controller.sipFrequency.value == label;
      return GestureDetector(
        onTap: () => controller.sipFrequency.value = label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: isSelected ? const Color(0xFF1B4D3E) : Colors.grey[300]!,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFF1B4D3E) : Colors.grey[600],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCircleBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24, color: Colors.black87),
      ),
    );
  }

  void _showDatePicker(BuildContext context, SilverController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Saving monthly, every ${controller.sipDate.value}${_getDaySuffix(controller.sipDate.value)}",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Calendar Grid (Simplistic 1-31)
              SizedBox(
                height: 300,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: 31,
                  itemBuilder: (context, index) {
                    int day = index + 1;
                    return Obx(() {
                      bool isSelected = controller.sipDate.value == day;
                      return GestureDetector(
                        onTap: () => controller.sipDate.value = day,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? const Color(0xFFFFD700)
                                : Colors.transparent, // Yellow selection
                          ),
                          child: Text(
                            "$day",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color:
                                  isSelected ? Colors.black : Colors.grey[700],
                            ),
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D3E),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text("Confirm",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return "th";
    switch (day % 10) {
      case 1:
        return "st";
      case 2:
        return "nd";
      case 3:
        return "rd";
      default:
        return "th";
    }
  }

  void _showReviewModal(BuildContext context, SilverController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Almost there!",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "You will save",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),

              // Item 1: Metal
              _buildReviewItem(
                icon: Icons.bar_chart_rounded,
                title: "in 999 Digital Silver",
                subtitle:
                    "Bought ${controller.sipFrequency.value.toLowerCase()} at it's live price",
                color: Colors.orangeAccent,
              ),

              // Item 2: Amount
              _buildReviewItem(
                icon: Icons.account_balance_wallet_outlined,
                title:
                    "₹ ${controller.formattedSipAmount}/${controller.sipFrequency.value.toLowerCase()}",
                subtitle: "(3% GST mandatory for all silver purchases)",
                color: Colors.orangeAccent,
              ),

              // Item 3: Duration
              _buildReviewItem(
                icon: Icons.access_time_filled_rounded,
                title: "For 5 years",
                subtitle:
                    "powered by UPI Autopay", // Simplification of the image's "powered by UPI Autopay"
                color: Colors.orangeAccent,
                isUpiLogo: true, // Special handling/placeholder if needed
              ),

              const SizedBox(height: 30),

              // Pause Info
              Center(
                child: Text(
                  "You can pause or cancel anytime",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Setup Autopay Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close modal

                    // Calc logic for passing to Checkout
                    double amount = controller.sipAmount.value;
                    double rateWithGst = controller.silverRate.value * 1.03;
                    double w = amount / rateWithGst;
                    String weightStr = "${w.toStringAsFixed(2)} gm";

                    Get.to(() => CheckoutScreen(
                          amount: amount,
                          metalType: "Silver",
                          frequency: controller.sipFrequency.value,
                          weight: weightStr,
                        ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D3E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "Setup Autopay",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviewItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    bool isUpiLogo = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 4),
                if (isUpiLogo)
                  Row(
                    children: [
                      Text(
                        "powered by ",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 0),
                        child: Text("UPI",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey[800])),
                      ),
                      Text(
                        " Autopay",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showKYCWarningModal(BuildContext context, SilverController controller) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon Stack
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10, right: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors
                            .orange[50], // Light orange background for icon
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.perm_identity,
                          size: 48, color: Colors.orange[400]),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B4D3E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer,
                                color: Colors.white, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              "30s",
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  "Let's get you verified first",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1B4D3E), // Dark Green
                  ),
                ),
                const SizedBox(height: 12),

                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(text: "Your asset limit of "),
                      TextSpan(
                        text: "₹2,00,000",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const TextSpan(text: "\nwithout KYC is exceeding."),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Complete KYC Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Get.to(() => const IdentityVerificationScreen());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B4D3E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Complete KYC",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Change Amount Button
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "I'll change the amount",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1B4D3E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
