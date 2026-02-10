import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'digital_gold_controller.dart';
import 'edit_step_up_screen.dart';
import 'checkout_screen.dart';

class DigitalGoldDetailsScreen extends StatelessWidget {
  const DigitalGoldDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DigitalGoldController());

    // Theme Colors
    const Color creamBg = Color(0xFFFFFDF2);
    const Color darkGreen = Color(0xFF1B4D3E);
    const Color greenAccent = Color(0xFF2E7D32);
    const Color goldColor = Color(0xFFFFD700);

    return Scaffold(
      backgroundColor: creamBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              "Need Help?",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Section (Returns, Breakdown, Image)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 1),

                // Header Texts
                Text(
                  "Projected returns in 5 years",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),

                // Main Amount Display
                Obx(() => Text(
                      "₹${controller.formattedReturns}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: darkGreen,
                      ),
                    )),

                const SizedBox(height: 12),

                // Investment Breakdown
                Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Investment: ₹${controller.formattedInvested}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          height: 12,
                          width: 1,
                          color: Colors.grey[400],
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        Text(
                          "Earning: ₹${controller.formattedEarnings}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )),

                const Spacer(flex: 1),

                // Gold Bar Image Stack
                // Using Flexible to ensure image doesn't overflow but takes available space
                Flexible(
                  flex: 35,
                  child: Container(
                    margin: EdgeInsets.zero,
                    child: Image.asset(
                      "assets/images/gullak/goldBars.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const Spacer(flex: 1),
              ],
            ),
          ),

          // Bottom Controls Sheet (Fixed Height/Wrap Content)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              // No Shadow
            ),
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle Switch (SIP / One Time)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Obx(() => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildToggleBtn(
                            title: "Setup SIP",
                            isSelected:
                                controller.investmentType.value == 'SIP',
                            onTap: () =>
                                controller.investmentType.value = 'SIP',
                          ),
                          _buildToggleBtn(
                            title: "One Time",
                            isSelected:
                                controller.investmentType.value == 'One Time',
                            onTap: () =>
                                controller.investmentType.value = 'One Time',
                          ),
                        ],
                      )),
                ),

                const SizedBox(height: 24),
                // Frequency Buttons (SIP) OR Weight Pills (One Time)
                Obx(() {
                  if (controller.investmentType.value == 'One Time') {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildWeightBtn(2.0, controller),
                        _buildWeightBtn(5.0, controller),
                        _buildWeightBtn(10.0, controller),
                      ],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFreqBtn("Daily", controller),
                      _buildFreqBtn("Weekly", controller),
                      _buildFreqBtn("Monthly", controller),
                    ],
                  );
                }),

                // Add spacing only if SIP is selected to avoid huge gaps?
                // Or keep it consistent. Let's add conditional spacing.
                Obx(() => controller.investmentType.value == 'SIP'
                    ? const SizedBox(height: 30)
                    : const SizedBox(height: 30)),
                // Amount Slider Section (SIP) or Weight Display (One Time)
                Obx(() {
                  if (controller.investmentType.value == 'One Time') {
                    // One Time: 2gm display + Payable amount below
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildCircleBtn(Icons.remove, () {
                              if (controller.oneTimeWeight.value > 0.5) {
                                controller.oneTimeWeight.value -= 0.5;
                              }
                            }),
                            const SizedBox(width: 20),
                            Text(
                              "${controller.oneTimeWeight.value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}gm",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF2D2D2D),
                              ),
                            ),
                            const SizedBox(width: 20),
                            _buildCircleBtn(Icons.add, () {
                              controller.oneTimeWeight.value += 0.5;
                            }),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Amount payable: ₹${controller.formattedPayable}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    );
                  } else {
                    // SIP: Amount display
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildCircleBtn(Icons.remove, () {
                          if (controller.amount.value > 50) {
                            controller.amount.value -= 50;
                          }
                        }),
                        const SizedBox(width: 20),
                        Text(
                          "₹${controller.amount.value.round()}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                        const SizedBox(width: 20),
                        _buildCircleBtn(Icons.add, () {
                          controller.amount.value += 50;
                        }),
                      ],
                    );
                  }
                }),
                const SizedBox(height: 10),
                // Slider
                Obx(() {
                  double val = controller.investmentType.value == 'One Time'
                      ? controller.oneTimeWeight.value
                      : controller.amount.value;
                  double min = controller.investmentType.value == 'One Time'
                      ? 0.5
                      : 50.0;
                  double max = controller.investmentType.value == 'One Time'
                      ? 20.0
                      : 10000.0;
                  int divisions =
                      controller.investmentType.value == 'One Time' ? 39 : 199;

                  return SliderTheme(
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
                      value: val,
                      min: min,
                      max: max,
                      divisions: divisions,
                      onChanged: (v) {
                        if (controller.investmentType.value == 'One Time') {
                          controller.oneTimeWeight.value = v;
                        } else {
                          controller.amount.value = v;
                        }
                      },
                    ),
                  );
                }),

                const SizedBox(height: 20),

                // Annual Step Up Option
                Obx(() {
                  if (controller.investmentType.value == 'One Time') {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9C4).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFFFD54F), width: 0.5),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: controller.isStepUpEnabled.value,
                            activeColor: darkGreen,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            onChanged: (val) => controller.toggleStepUp(val),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Annual SIP Step-up (10%)",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF4A4A4A),
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Get.to(() => const EditStepUpScreen());
                          },
                          icon: const Icon(Icons.edit,
                              size: 14, color: darkGreen),
                          label: Text(
                            "Edit",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // Add spacing for One Time to balance the layout if needed,
                // but shrink is better for 'fit in viewport' logic.
                Obx(() => controller.investmentType.value == 'One Time'
                    ? const SizedBox(height: 24)
                    : const SizedBox.shrink()),

                // Proceed Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      final bool isSIP =
                          controller.investmentType.value == 'SIP';
                      double amount = isSIP
                          ? controller.amount.value
                          : controller.payableAmount.value;
                      String weightStr;

                      if (isSIP) {
                        // Estimate weight for SIP amount
                        double rateWithGst = controller.goldRate.value * 1.03;
                        double w = amount / rateWithGst;
                        weightStr = "${w.toStringAsFixed(4)} gm";
                      } else {
                        weightStr = "${controller.oneTimeWeight.value} gm";
                      }

                      Get.to(() => CheckoutScreen(
                            amount: amount,
                            metalType: "Digital Gold",
                            frequency:
                                isSIP ? controller.frequency.value : "One Time",
                            weight: weightStr,
                          ));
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
                      "Proceed",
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

  Widget _buildToggleBtn(
      {required String title,
      required bool isSelected,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B4D3E) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildFreqBtn(String label, DigitalGoldController controller) {
    return Obx(() {
      final isSelected = controller.frequency.value == label;
      return GestureDetector(
        onTap: () => controller.frequency.value = label,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? const Color(0xFF1B4D3E) : Colors.grey[300]!,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFF1B4D3E) : Colors.grey[500],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildWeightBtn(double weight, DigitalGoldController controller) {
    bool isSelected = controller.oneTimeWeight.value == weight;
    return GestureDetector(
      onTap: () => controller.setOneTimeWeight(weight),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? const Color(0xFF1B4D3E) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          "${weight.toStringAsFixed(0)} gm",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF5F1), // Very light green/grey
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }
}
