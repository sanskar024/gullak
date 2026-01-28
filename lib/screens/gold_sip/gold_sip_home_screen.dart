import 'package:HSCustomerDemo/screens/gold_sip/gold_sip_controller.dart';
import 'package:HSCustomerDemo/screens/gold_sip/gold_sip_setup_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:intl/intl.dart';

class GoldSipHomeScreen extends StatefulWidget {
  const GoldSipHomeScreen({super.key});

  @override
  State<GoldSipHomeScreen> createState() => _GoldSipHomeScreenState();
}

class _GoldSipHomeScreenState extends State<GoldSipHomeScreen> {
  final controller = Get.put(GoldSipController());
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _accentGold = const Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Ionicons.arrow_back, color: _primaryBlack),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          "GOLD SIP",
          style: GoogleFonts.inter(
            color: _primaryBlack,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Ionicons.notifications_outline, color: _primaryBlack),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLiveRateHeader(),
            const SizedBox(height: 24),
            _buildPortfolioSection(),
            const SizedBox(height: 24), // Reduced spacing
            _buildCompactCalculatorSection(), // New Compact Section
            const SizedBox(height: 24),
            _buildWhyGoldSipSection(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GoldSipSetupFlow()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryBlack,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52), // Slightly compact
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "START SIP NOW",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    fontSize: 13,
                  ),
                ),
                const Icon(Ionicons.arrow_forward_outline, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveRateHeader() {
    return Container(
      width: double.infinity,
      color: _primaryBlack,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Pulsing dot simulation (static for now, could be animated)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    color: Color(0xFF00FF00), // Bright green
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Color(0xFF00FF00),
                          blurRadius: 4,
                          spreadRadius: 1)
                    ]),
              ),
              const SizedBox(width: 8),
              Text(
                "LIVE MARKET RATE",
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() => Text(
                    "â‚¹${NumberFormat("#,##0.00").format(controller.liveGoldRate.value)}/g",
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  )),
              Obx(() => controller.isRateLoading.value
                  ? SizedBox(
                      height: 2,
                      width: 20,
                      child: LinearProgressIndicator(color: Colors.white24))
                  : Text(
                      "24K Pure Gold â€¢ Updated ${controller.lastUpdatedTime}",
                      style: GoogleFonts.inter(
                        color: Colors.white54,
                        fontSize: 9,
                      ),
                    )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 24, vertical: 20), // Compact padding
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "VAULT BALANCE",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 6),
                Obx(() => Text(
                      "${controller.totalGoldGrams.value}g",
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w400,
                        color: _primaryBlack,
                        height: 1.0,
                      ),
                    )),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Obx(() => Text(
                      "â‚¹${NumberFormat("#,##,###").format(controller.currentValuation.value)}",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _primaryBlack,
                        letterSpacing: -0.5,
                      ),
                    )),
                const SizedBox(height: 4),
                // Profit indicator
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Ionicons.caret_up,
                        size: 10, color: Colors.green),
                    Text(
                      " 12.5%",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  // COMPACT CALCULATOR
  Widget _buildCompactCalculatorSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "SIP CALCULATOR",
                style: GoogleFonts.inter(
                  color: Colors.grey[500],
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _accentGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "11% CAGR",
                  style: GoogleFonts.inter(
                    color: _accentGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Inputs
          _buildCompactSliderInput(
            label: "Monthly Investment",
            value: controller.calcAmount,
            min: 500,
            max: 20000,
            divisions: 39,
            format: (v) => "â‚¹${NumberFormat("#,##0").format(v)}",
            onChanged: (v) => controller.updateCalcAmount(v),
          ),

          const SizedBox(height: 12), // Tighter spacing

          _buildCompactSliderInput(
            label: "Duration",
            value: controller.calcYears,
            min: 1,
            max: 10,
            divisions: 9,
            format: (v) => "${v.toInt()} Years",
            onChanged: (v) => controller.updateCalcYears(v),
          ),

          const SizedBox(height: 24),

          // Results - Compact Grid
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _primaryBlack,
              borderRadius: BorderRadius.circular(0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildResultItem("Total Invested", controller.totalInvested,
                    isPrimary: false),
                Container(width: 1, height: 30, color: Colors.white24),
                _buildResultItem(
                    "Projected Wealth", controller.projectedReturns,
                    isPrimary: true),
                Container(width: 1, height: 30, color: Colors.white24),
                _buildResultItem("Total Returns", controller.wealthGained,
                    isPrimary: false, isGreen: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSliderInput({
    required String label,
    required RxDouble value,
    required double min,
    required double max,
    required int divisions,
    required String Function(double) format,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87)),
            Obx(() => Text(format(value.value),
                style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _primaryBlack))),
          ],
        ),
        SizedBox(
          height: 24, // Reduced height for slider container
          child: Obx(() => SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _primaryBlack,
                  inactiveTrackColor: Colors.grey[200],
                  thumbColor: _primaryBlack,
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6), // Smaller thumb
                  overlayShape: SliderComponentShape.noOverlay, // No overlay
                  overlayColor: Colors.transparent,
                ),
                child: Slider(
                  value: value.value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              )),
        ),
      ],
    );
  }

  Widget _buildResultItem(String label, RxDouble value,
      {bool isPrimary = false, bool isGreen = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            color: Colors.white54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Obx(() => Text(
              "â‚¹${NumberFormat.compact().format(value.value)}", // Compact format e.g. 1.2M or 50k
              style: GoogleFonts.inter(
                fontSize: isPrimary ? 18 : 14,
                fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                color: isGreen ? const Color(0xFF4CAF50) : Colors.white,
              ),
            )),
      ],
    );
  }

  Widget _buildWhyGoldSipSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              "WHY INVEST?",
              style: GoogleFonts.inter(
                color: Colors.grey[500],
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.0,
              ),
            ),
          ),
          const SizedBox(height: 16), // Reduced from 24
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildFeatureCard(
                    Ionicons.shield_checkmark_outline, "100% Secured"),
                const SizedBox(width: 12),
                _buildFeatureCard(Ionicons.trending_up, "Beats Inflation"),
                const SizedBox(width: 12),
                _buildFeatureCard(Ionicons.wallet_outline, "High Liquidity"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(IconData icon, String title) {
    return Container(
      width: 120, // Smaller card
      height: 100, // Smaller height
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: _primaryBlack),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 13, // Smaller font
              color: _primaryBlack,
              fontWeight: FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }
}
