import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/scheme_enrollment_screen.dart';

enum PlanType { goldenHarvest, flexiWeight, lumpSum }

class PlanDetailsScreen extends StatefulWidget {
  final PlanType planType;

  const PlanDetailsScreen({super.key, required this.planType});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  // Theme Colors
  final Color maroon = const Color(0xFF832729);
  final Color gold = const Color(0xFFD4AF37);
  final Color darkBlue = const Color(0xFF1A1F2C);
  final Color beige = const Color(0xFFF9F5F0);

  // State Variables
  RxDouble selectedAmount = 5000.0.obs;

  // Plan Configurations
  String get title {
    switch (widget.planType) {
      case PlanType.goldenHarvest:
        return "Golden Harvest";
      case PlanType.flexiWeight:
        return "Flexi Weight";
      case PlanType.lumpSum:
        return "Lump Sum Secure";
    }
  }

  String get subtitle {
    switch (widget.planType) {
      case PlanType.goldenHarvest:
        return "Secure your future jewelry purchase with our most popular savings plan.";
      case PlanType.flexiWeight:
        return "Accumulate gold grams monthly and protect against price hikes.";
      case PlanType.lumpSum:
        return "One-time investment for guaranteed appreciation/benefits.";
    }
  }

  double get minAmount => widget.planType == PlanType.lumpSum ? 50000 : 1000;
  double get maxAmount => widget.planType == PlanType.lumpSum ? 1000000 : 50000;
  int get divisions => (maxAmount - minAmount) ~/ 1000;

  @override
  void initState() {
    super.initState();
    if (widget.planType == PlanType.lumpSum) selectedAmount.value = 100000.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Stack(
              children: [
                // Background Element (Scrolls with content)
                Container(
                  height: 380,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: maroon,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),

                // Foreground Content
                Column(
                  children: [
                    _buildAppBar(context),
                    _buildHeaderContent(),
                    const SizedBox(height: 20),
                    _buildCalculatorCard(),
                    const SizedBox(height: 30),
                    _buildHowItWorks(),
                    const SizedBox(height: 120), // Bottom padding for button
                  ],
                ),
              ],
            ),
          ),

          // Bottom Fixed Button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _buildEnrollButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios,
                  color: Colors.white, size: 20),
              onPressed: () => Get.back(),
            ),
            Text(
              "SCHEME DETAILS",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Icon(Icons.info_outline, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 10),
          if (widget.planType == PlanType.goldenHarvest)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified,
                      color: Color(0xFFFFD700), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    "BEST SELLER",
                    style: GoogleFonts.inter(
                      color: const Color(0xFFFFD700),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w500, // Regular-ish look like reference
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Amount Slider Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.planType == PlanType.lumpSum
                      ? "INVESTMENT AMOUNT"
                      : "MONTHLY INSTALLMENT",
                  style: GoogleFonts.inter(
                    color: Colors.grey[500],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Obx(() => Text(
                      "â‚¹ ${selectedAmount.value.toStringAsFixed(0)}",
                      style: GoogleFonts.playfairDisplay(
                        color: maroon,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    )),
              ],
            ),
            const SizedBox(height: 20),
            Obx(() => SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: maroon,
                    inactiveTrackColor: Colors.grey[200],
                    thumbColor: gold,
                    overlayColor: gold.withOpacity(0.2),
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 10, elevation: 2),
                  ),
                  child: Slider(
                    value: selectedAmount.value,
                    min: minAmount,
                    max: maxAmount,
                    divisions: divisions > 0 ? divisions : 1,
                    onChanged: (val) {
                      // Snap to closest 500 or 1000
                      selectedAmount.value = (val / 1000).round() * 1000.0;
                    },
                  ),
                )),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("â‚¹${(minAmount / 1000).toStringAsFixed(0)}K",
                      style:
                          GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                  Text("â‚¹${(maxAmount / 1000).toStringAsFixed(0)}K",
                      style:
                          GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Summary Stats Grid
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: beige,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.transparent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.planType == PlanType.lumpSum
                              ? "TOTAL INVESTMENT"
                              : widget.planType == PlanType.flexiWeight
                                  ? "TOTAL PAID (11MO)"
                                  : "TOTAL PAID (10MO)",
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 6),
                        Obx(() {
                          double totalPaid;
                          if (widget.planType == PlanType.goldenHarvest) {
                            totalPaid = selectedAmount.value * 10;
                          } else if (widget.planType == PlanType.flexiWeight) {
                            totalPaid = selectedAmount.value * 11;
                          } else {
                            totalPaid = selectedAmount.value;
                          }

                          return Text(
                            "â‚¹ ${totalPaid.toStringAsFixed(0)}",
                            style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F0), // Light reddish pink
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.planType == PlanType.flexiWeight
                              ? "VA DISCOUNT"
                              : widget.planType == PlanType.lumpSum
                                  ? "INTEREST RATE"
                                  : "JEWELER BONUS",
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: maroon),
                        ),
                        const SizedBox(height: 6),
                        // Only wrap in Obx if dynamic (Golden Harvest), otherwise static text
                        Builder(builder: (context) {
                          if (widget.planType == PlanType.goldenHarvest) {
                            return Obx(() => Text(
                                  "+ â‚¹ ${selectedAmount.value.toStringAsFixed(0)}",
                                  style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: maroon),
                                ));
                          } else if (widget.planType == PlanType.flexiWeight) {
                            return Text(
                              "18% OFF",
                              style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: maroon),
                            );
                          } else {
                            return Text(
                              "+ 8% P.A.",
                              style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: maroon),
                            );
                          }
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Maturity Value Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: darkBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "MATURITY VALUE",
                        style: GoogleFonts.inter(
                          color: const Color(0xFFD4AF37), // Gold text
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Redeemable after ${widget.planType == PlanType.lumpSum ? '12' : '10'} months",
                        style: GoogleFonts.inter(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Obx(() {
                        double maturity;
                        // Simplified calculations
                        if (widget.planType == PlanType.goldenHarvest)
                          maturity = selectedAmount.value * 11;
                        else if (widget.planType == PlanType.flexiWeight)
                          maturity = selectedAmount.value *
                              11; // Weight logic is complex visually, strictly amount
                        else
                          maturity = selectedAmount.value * 1.08;

                        return Text(
                          "â‚¹ ${maturity.toStringAsFixed(0)}",
                          style: GoogleFonts.playfairDisplay(
                            color: const Color(0xFFD4AF37),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowItWorks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user,
                  color: Color(0xFF832729), size: 20),
              const SizedBox(width: 8),
              Text(
                "How it Works",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF191919),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildStep(
            icon: Icons.app_registration,
            title: "Enroll Online",
            desc:
                "Start your plan instantly with the first installment payment securely.",
            isFirst: true,
          ),
          _buildStep(
            icon: Icons.calendar_month,
            title: widget.planType == PlanType.lumpSum
                ? "One-Time Pay"
                : "Pay for 10 Months",
            desc: widget.planType == PlanType.lumpSum
                ? "Secure your money instantly."
                : "Pay fixed installments every month for 10 months duration.",
          ),
          _buildStep(
            icon: Icons.star_border,
            title: widget.planType == PlanType.flexiWeight
                ? "Accumulate Weight"
                : "Get 11th Installment Free",
            desc: widget.planType == PlanType.flexiWeight
                ? "Weight added to profile monthly."
                : "We add a 100% discount equal to one month's installment as a bonus.",
            highlight: true,
          ),
          _buildStep(
            icon: Icons.diamond_outlined,
            title: "Redeem for Jewelry",
            desc:
                "Purchase your favorite gold or diamond jewelry with the maturity value.",
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStep(
      {required IconData icon,
      required String title,
      required String desc,
      bool isFirst = false,
      bool isLast = false,
      bool highlight = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: highlight ? gold.withOpacity(0.1) : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: highlight ? gold : maroon, width: 1.5),
                  ),
                  child: Icon(icon, size: 16, color: highlight ? gold : maroon),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: Colors.grey[300],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.5,
                      color: Colors.grey[600],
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

  Widget _buildEnrollButton() {
    return Container(
      decoration: BoxDecoration(
        color: maroon,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: maroon.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to Enrollment Screen
            Get.to(() => SchemeEnrollmentScreen(
                  planType: widget.planType,
                  monthlyAmount: selectedAmount.value,
                ));
          },
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Enroll in this Plan",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
