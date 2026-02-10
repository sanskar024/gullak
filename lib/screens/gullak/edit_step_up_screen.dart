import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'digital_gold_controller.dart';

class EditStepUpScreen extends StatelessWidget {
  const EditStepUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Find the existing controller
    final controller = Get.find<DigitalGoldController>();

    // Create a local rx variable for the slider so we don't update the main state
    // until confirmed? Or just use the main straight away?
    // The prompt says "dynamic", implying we see the numbers change.
    // The controller is already reactive. Let's use the controller directly.
    // However, to calculate the "compare" values, we need the controller to expose comparison logic.

    // Theme Colors
    const Color creamBg = Color(0xFFFFFDF2);
    const Color darkGreen = Color(0xFF1B4D3E);
    const Color greenAccent = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: creamBg,
      appBar: AppBar(
        backgroundColor: darkGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Edit Step-up",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  "FAQs",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_outward, size: 12, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            "Step-up SIP Calculator",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D2D2D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Step up returns in 5 years",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Normal SIP Bar
                Obx(() {
                  double normalVal =
                      controller.calculateSipReturnsForComparison(0.0);
                  double stepUpVal =
                      controller.calculateSipReturnsForComparison(
                          controller.stepUpPercentage.value);

                  // Calculate heights relative to the max value (stepUpVal)
                  // Base comparison
                  double maxHeight = 200.0;
                  // If stepUpVal is 0 (shouldn't be), safe divide
                  double normalHeight =
                      (normalVal / (stepUpVal == 0 ? 1 : stepUpVal)) *
                          maxHeight;

                  // Correction: logic should normalize to the larger value.
                  double maxVal = stepUpVal > normalVal ? stepUpVal : normalVal;
                  if (maxVal == 0) maxVal = 1;

                  double h1 = (normalVal / maxVal) * maxHeight;
                  double h2 = (stepUpVal / maxVal) * maxHeight;

                  return _buildBar(
                    label:
                        "₹${controller.amount.value.toInt()}/${controller.frequency.value == 'Daily' ? 'day' : 'month'} SIP",
                    value: "₹${_formatLakhs(normalVal)}",
                    height: h1,
                    color: darkGreen,
                    isGradient: false,
                  );
                }),

                const SizedBox(width: 40),

                // Step-Up SIP Bar
                Obx(() {
                  double stepUpVal =
                      controller.calculateSipReturnsForComparison(
                          controller.stepUpPercentage.value);
                  double normalVal =
                      controller.calculateSipReturnsForComparison(0.0);

                  double maxVal = stepUpVal > normalVal ? stepUpVal : normalVal;
                  if (maxVal == 0) maxVal = 1;
                  double h2 = (stepUpVal / maxVal) *
                      200.0; // 200 is reference max height

                  return _buildBar(
                    label:
                        "with ${controller.stepUpPercentage.value.toInt()}% Step-Up",
                    value: "₹${_formatLakhs(stepUpVal)}",
                    height: h2,
                    color:
                        Colors.purple, // Placeholder, ignored due to gradient
                    isGradient: true,
                  );
                }),
              ],
            ),
          ),

          // Green Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: const Color(0xFF6B8E6A), // Muted green from image
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "View future SIP Amounts",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
              ],
            ),
          ),

          // Controls Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Annual SIP Step-Up",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),

                // + - Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCircleBtn(Icons.remove, () {
                      if (controller.stepUpPercentage.value > 0) {
                        controller.stepUpPercentage.value -= 5; // Step by 5%
                      }
                    }),
                    const SizedBox(width: 30),
                    Obx(() => Text(
                          "${controller.stepUpPercentage.value.toInt()}%",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2D2D2D),
                          ),
                        )),
                    const SizedBox(width: 30),
                    _buildCircleBtn(Icons.add, () {
                      // Max limit? standard seems to be 10, 20, 30. Let's cap at 50%
                      if (controller.stepUpPercentage.value < 50) {
                        controller.stepUpPercentage.value += 5;
                      }
                    }),
                  ],
                ),

                const SizedBox(height: 10),

                // Slider
                Obx(() => SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: darkGreen,
                        inactiveTrackColor: Colors.grey[200],
                        thumbColor: darkGreen,
                        overlayColor: darkGreen.withOpacity(0.2),
                        trackHeight: 6,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 10),
                      ),
                      child: Slider(
                        value: controller.stepUpPercentage.value.toDouble(),
                        min: 0,
                        max: 50,
                        divisions: 10, // 0, 5, 10 ... 50
                        onChanged: (val) {
                          controller.stepUpPercentage.value = val;
                        },
                      ),
                    )),

                const SizedBox(height: 20),

                // Info Banner
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4E8), // Light greenish-grey
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.pause_circle_filled,
                          color: Color(0xFF6B8E6A), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        "Pause/Cancel anytime",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6B8E6A),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Confirm Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.isStepUpEnabled.value =
                          controller.stepUpPercentage.value > 0;
                      controller
                          .calculateReturns(); // ensure main screen is updated
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Confirm",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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

  String _formatLakhs(double value) {
    double lakhs = value / 100000;
    return "${lakhs.toStringAsFixed(2)} L";
  }

  Widget _buildBar(
      {required String label,
      required String value,
      required double height,
      required Color color,
      required bool isGradient}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22, // Bigger
            color: isGradient
                ? const Color(0xFFD644C8)
                : const Color(0xFF2D2D2D), // Pinkish text if gradient
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 100, // Fixed bar width
          height: height > 0 ? height : 10,
          decoration: BoxDecoration(
            color: isGradient ? null : color,
            gradient: isGradient
                ? const LinearGradient(
                    colors: [
                      Color(0xFFE040FB),
                      Color(0xFF7B1FA2)
                    ], // Pink-Purple gradient
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
        ),
      ],
    );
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
}
