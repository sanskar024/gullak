import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:intl/intl.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';

/// Gold Schemes - Main Landing Screen
/// Showcases available gold saving schemes with premium UI/UX
class GoldSchemesScreen extends StatefulWidget {
  const GoldSchemesScreen({super.key});

  @override
  State<GoldSchemesScreen> createState() => _GoldSchemesScreenState();
}

class _GoldSchemesScreenState extends State<GoldSchemesScreen> {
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
          onPressed: () {
            // Check if we can pop, otherwise navigate to home
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              // Navigate to home screen (bottom nav index 0)
              final controller = Get.find<AppScreenController>();
              controller.selectedMenu.value = 0;
            }
          },
        ),
        centerTitle: true,
        title: Text(
          "GOLD SCHEMES",
          style: GoogleFonts.inter(
            color: _primaryBlack,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroSection(),
            const SizedBox(height: 32),
            _buildSchemesGrid(),
            const SizedBox(height: 32),
            _buildWhyChooseSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Save systematically,\nown gold effortlessly",
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Choose from our curated gold saving schemes designed to help you build wealth through disciplined investing.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchemesGrid() {
    final schemes = [
      {
        'name': 'Golden Harvest',
        'subtitle': '10-Month Savings Plan',
        'tenure': '10 Months',
        'minAmount': 'â‚¹2,000/month',
        'benefit': '75% Discount',
        'benefitDesc': 'On 1st installment value',
        'icon': Ionicons.leaf_outline,
        'popular': true,
        'color': const Color(0xFFFFD700),
      },
      {
        'name': 'Golden Bloom',
        'subtitle': '11-Month Advance Plan',
        'tenure': '11 Months',
        'minAmount': 'â‚¹1,000/month',
        'benefit': '50% Off',
        'benefitDesc': 'On making charges',
        'icon': Ionicons.flower_outline,
        'popular': false,
        'color': const Color(0xFFFF6B6B),
      },
      {
        'name': 'Swarnanidhi',
        'subtitle': 'Gold Booking Scheme',
        'tenure': '8 Months',
        'minAmount': 'â‚¹3,000/month',
        'benefit': 'Price Lock',
        'benefitDesc': 'Against rising rates',
        'icon': Ionicons.lock_closed_outline,
        'popular': false,
        'color': const Color(0xFF4ECDC4),
      },
      {
        'name': 'Wedding Advance',
        'subtitle': 'Special Occasion Plan',
        'tenure': 'Flexible',
        'minAmount': 'â‚¹5,000/month',
        'benefit': 'Best Rate',
        'benefitDesc': 'Guaranteed lowest price',
        'icon': Ionicons.heart_outline,
        'popular': false,
        'color': const Color(0xFFFF69B4),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "AVAILABLE SCHEMES",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ...schemes.map((scheme) => _buildSchemeCard(scheme)).toList(),
        ],
      ),
    );
  }

  Widget _buildSchemeCard(Map<String, dynamic> scheme) {
    final isPopular = scheme['popular'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GoldSchemeDetailsScreen(scheme: scheme),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: isPopular ? _accentGold : Colors.grey[200]!,
              width: isPopular ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              // Popular badge
              if (isPopular)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  color: _accentGold,
                  child: Text(
                    "MOST POPULAR",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (scheme['color'] as Color).withOpacity(0.1),
                          ),
                          child: Icon(
                            scheme['icon'] as IconData,
                            color: scheme['color'] as Color,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                scheme['name'] as String,
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryBlack,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                scheme['subtitle'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Ionicons.chevron_forward,
                          color: Colors.grey[400],
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: Colors.grey[200], height: 1),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSchemeDetail(
                            "Tenure",
                            scheme['tenure'] as String,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey[200],
                        ),
                        Expanded(
                          child: _buildSchemeDetail(
                            "Min. Amount",
                            scheme['minAmount'] as String,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Ionicons.gift_outline,
                            size: 16,
                            color: scheme['color'] as Color,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                                children: [
                                  TextSpan(
                                    text: scheme['benefit'] as String,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      color: _primaryBlack,
                                    ),
                                  ),
                                  TextSpan(text: " ${scheme['benefitDesc']}"),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSchemeDetail(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _primaryBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildWhyChooseSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "WHY GOLD SCHEMES?",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          _buildBenefitItem(
            Ionicons.calendar_outline,
            "Disciplined Saving",
            "Build wealth through systematic monthly investments",
          ),
          const SizedBox(height: 16),
          _buildBenefitItem(
            Ionicons.shield_checkmark_outline,
            "Price Protection",
            "Lock rates and protect against market fluctuations",
          ),
          const SizedBox(height: 16),
          _buildBenefitItem(
            Ionicons.gift_outline,
            "Exclusive Benefits",
            "Enjoy discounts and bonuses on jewelry purchases",
          ),
          const SizedBox(height: 16),
          _buildBenefitItem(
            Ionicons.wallet_outline,
            "Flexible Options",
            "Choose plans that match your budget and goals",
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Icon(icon, size: 20, color: _primaryBlack),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _primaryBlack,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Gold Scheme Details Screen
/// Shows comprehensive information about a specific scheme
class GoldSchemeDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> scheme;

  const GoldSchemeDetailsScreen({super.key, required this.scheme});

  @override
  State<GoldSchemeDetailsScreen> createState() =>
      _GoldSchemeDetailsScreenState();
}

class _GoldSchemeDetailsScreenState extends State<GoldSchemeDetailsScreen> {
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _accentGold = const Color(0xFFD4AF37);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Ionicons.arrow_back, color: _primaryBlack),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          widget.scheme['name'].toString().toUpperCase(),
          style: GoogleFonts.inter(
            color: _primaryBlack,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(),
            const SizedBox(height: 32),
            _buildHowItWorks(),
            const SizedBox(height: 32),
            _buildKeyFeatures(),
            const SizedBox(height: 32),
            _buildCalculator(),
            const SizedBox(height: 32),
            _buildEligibility(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: _buildBottomBar(),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.scheme['color'] as Color,
            (widget.scheme['color'] as Color).withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            widget.scheme['icon'] as IconData,
            color: Colors.white,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            widget.scheme['name'] as String,
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.scheme['subtitle'] as String,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child:
                    _buildHeroStat("Tenure", widget.scheme['tenure'] as String),
              ),
              Expanded(
                child: _buildHeroStat(
                    "Min. Investment", widget.scheme['minAmount'] as String),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildHowItWorks() {
    final steps = [
      {
        'step': '1',
        'title': 'Enroll in Scheme',
        'description': 'Choose your monthly investment amount and start date',
      },
      {
        'step': '2',
        'title': 'Make Monthly Payments',
        'description': 'Pay installments via auto-debit, UPI, or card',
      },
      {
        'step': '3',
        'title': 'Complete Tenure',
        'description': 'Finish all payments as per the scheme duration',
      },
      {
        'step': '4',
        'title': 'Redeem Benefits',
        'description': 'Purchase jewelry with accumulated value + bonuses',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "HOW IT WORKS",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final isLast = index == steps.length - 1;

            return _buildStepItem(
              step['step']!,
              step['title']!,
              step['description']!,
              isLast,
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStepItem(
      String step, String title, String description, bool isLast) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _primaryBlack,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  step,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: Colors.grey[200],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _primaryBlack,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeyFeatures() {
    final features = [
      {
        'icon': Ionicons.gift_outline,
        'title': widget.scheme['benefit'] as String,
        'description': widget.scheme['benefitDesc'] as String,
      },
      {
        'icon': Ionicons.card_outline,
        'title': 'Flexible Payments',
        'description': 'Multiple payment options available',
      },
      {
        'icon': Ionicons.shield_checkmark_outline,
        'title': '100% Secure',
        'description': 'Your investments are fully protected',
      },
      {
        'icon': Ionicons.refresh_outline,
        'title': 'Easy Transfer',
        'description': 'Transfer scheme to family members',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "KEY FEATURES",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.1,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: features.map((feature) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      feature['icon'] as IconData,
                      color: widget.scheme['color'] as Color,
                      size: 24,
                    ),
                    const Spacer(),
                    Text(
                      feature['title'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primaryBlack,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      feature['description'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculator() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        border: Border.all(color: _accentGold.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ionicons.calculator_outline, color: _accentGold, size: 20),
              const SizedBox(width: 12),
              Text(
                "QUICK CALCULATION",
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: _accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "Invest â‚¹5,000/month for 10 months",
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Paid",
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "â‚¹50,000",
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _primaryBlack,
                    ),
                  ),
                ],
              ),
              Icon(Ionicons.add, color: Colors.grey[600], size: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Bonus Value",
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "â‚¹3,750",
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: _accentGold.withOpacity(0.3)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Jewelry Value",
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _primaryBlack,
                ),
              ),
              Text(
                "â‚¹53,750",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _accentGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEligibility() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "ELIGIBILITY & TERMS",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),
          _buildTermItem("Age 18 years or above"),
          _buildTermItem("Valid government-issued ID required"),
          _buildTermItem("Scheme must be completed within 400 days"),
          _buildTermItem("Redemption only for jewelry purchases"),
          _buildTermItem("Non-transferable to cash"),
        ],
      ),
    );
  }

  Widget _buildTermItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _primaryBlack,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GoldSchemeEnrollmentFlow(scheme: widget.scheme),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryBlack,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ENROLL NOW",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  fontSize: 13,
                ),
              ),
              const Icon(Ionicons.arrow_forward_outline, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gold Scheme Enrollment Flow
/// Multi-step enrollment process
class GoldSchemeEnrollmentFlow extends StatefulWidget {
  final Map<String, dynamic> scheme;

  const GoldSchemeEnrollmentFlow({super.key, required this.scheme});

  @override
  State<GoldSchemeEnrollmentFlow> createState() =>
      _GoldSchemeEnrollmentFlowState();
}

class _GoldSchemeEnrollmentFlowState extends State<GoldSchemeEnrollmentFlow> {
  final PageController _pageController = PageController();
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _accentGold = const Color(0xFFD4AF37);

  int _currentStep = 0;
  double _monthlyAmount = 5000;
  String _paymentMethod = '';
  bool _autoPayEnabled = false;
  DateTime _startDate = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(
            _currentStep == 0 ? Ionicons.close : Ionicons.arrow_back,
            color: _primaryBlack,
          ),
          onPressed:
              _currentStep == 0 ? () => Navigator.pop(context) : _previousStep,
        ),
        centerTitle: true,
        title: Text(
          "ENROLL IN ${widget.scheme['name'].toString().toUpperCase()}",
          style: GoogleFonts.inter(
            color: _primaryBlack,
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildAmountStep(),
                _buildPaymentMethodStep(),
                _buildAutoPayStep(),
                _buildReviewStep(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: List.generate(4, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
              height: 3,
              decoration: BoxDecoration(
                color: isActive ? _primaryBlack : Colors.grey[200],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAmountStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose monthly amount",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Select how much you'd like to invest each month.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                Text(
                  "â‚¹${NumberFormat("#,##,###").format(_monthlyAmount)}",
                  style: GoogleFonts.inter(
                    fontSize: 48,
                    fontWeight: FontWeight.w300,
                    color: _primaryBlack,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "per month",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primaryBlack,
              inactiveTrackColor: Colors.grey[200],
              thumbColor: _primaryBlack,
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: _monthlyAmount,
              min: 1000,
              max: 50000,
              divisions: 98,
              onChanged: (value) => setState(() => _monthlyAmount = value),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("â‚¹1,000",
                  style:
                      GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
              Text("â‚¹50,000",
                  style:
                      GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "SCHEME SUMMARY",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Investment",
                        style: GoogleFonts.inter(
                            fontSize: 13, color: Colors.grey[700])),
                    Text(
                      "â‚¹${NumberFormat("#,##,###").format(_monthlyAmount * 10)}",
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _primaryBlack),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Bonus Value",
                        style: GoogleFonts.inter(
                            fontSize: 13, color: Colors.grey[700])),
                    Text(
                      "â‚¹${NumberFormat("#,##,###").format(_monthlyAmount * 0.75)}",
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.green[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.grey[300]),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Value",
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _primaryBlack)),
                    Text(
                      "â‚¹${NumberFormat("#,##,###").format((_monthlyAmount * 10) + (_monthlyAmount * 0.75))}",
                      style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _accentGold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodStep() {
    final methods = [
      {
        'name': 'UPI',
        'icon': Ionicons.wallet_outline,
        'subtitle': 'Google Pay, PhonePe, Paytm'
      },
      {
        'name': 'Card',
        'icon': Ionicons.card_outline,
        'subtitle': 'Debit/Credit Card'
      },
      {
        'name': 'Net Banking',
        'icon': Ionicons.business_outline,
        'subtitle': 'Bank Transfer'
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select payment method",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Choose how you'd like to make monthly payments.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),
          ...methods.map((method) {
            final isSelected = _paymentMethod == method['name'];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () =>
                    setState(() => _paymentMethod = method['name'] as String),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryBlack : Colors.white,
                    border: Border.all(
                      color: isSelected ? _primaryBlack : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        color: isSelected ? Colors.white : _primaryBlack,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color:
                                    isSelected ? Colors.white : _primaryBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              method['subtitle'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: isSelected
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Ionicons.checkmark_circle,
                          color: Colors.white,
                          size: 24,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildAutoPayStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Enable auto-pay",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Set up automatic monthly payments for hassle-free investing.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _autoPayEnabled ? _primaryBlack : const Color(0xFFF9F9F9),
              border: Border.all(
                color: _autoPayEnabled ? _primaryBlack : Colors.grey[200]!,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Auto-pay",
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _autoPayEnabled ? Colors.white : _primaryBlack,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Automatic deduction on due date",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: _autoPayEnabled
                              ? Colors.white70
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _autoPayEnabled,
                  onChanged: (value) => setState(() => _autoPayEnabled = value),
                  activeColor: Colors.white,
                  activeTrackColor: Colors.grey[700],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "START DATE",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _startDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 90)),
              );
              if (date != null) {
                setState(() => _startDate = date);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Ionicons.calendar_outline,
                      color: _primaryBlack, size: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "First Payment Date",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd MMMM yyyy').format(_startDate),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _primaryBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Ionicons.chevron_forward,
                      color: Colors.grey[400], size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Review & confirm",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Please review your enrollment details before confirming.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _primaryBlack,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ENROLLMENT SUMMARY",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 20),
                _buildSummaryRow("Scheme", widget.scheme['name'] as String),
                const SizedBox(height: 16),
                _buildSummaryRow("Monthly Amount",
                    "â‚¹${NumberFormat("#,##,###").format(_monthlyAmount)}"),
                const SizedBox(height: 16),
                _buildSummaryRow("Payment Method", _paymentMethod),
                const SizedBox(height: 16),
                _buildSummaryRow(
                    "Auto-pay", _autoPayEnabled ? "Enabled" : "Disabled"),
                const SizedBox(height: 16),
                _buildSummaryRow(
                    "Start Date", DateFormat('dd MMM yyyy').format(_startDate)),
                const SizedBox(height: 16),
                _buildSummaryRow("Tenure", widget.scheme['tenure'] as String),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Ionicons.document_text_outline,
                  size: 18, color: Colors.grey[600]),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[700], height: 1.5),
                    children: [
                      const TextSpan(text: "By confirming, you agree to our "),
                      TextSpan(
                        text: "Terms & Conditions",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: " and "),
                      TextSpan(
                        text: "Scheme Policy",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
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

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final canProceed = _currentStep == 0 ||
        (_currentStep == 1 && _paymentMethod.isNotEmpty) ||
        (_currentStep == 2) ||
        (_currentStep == 3);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: canProceed
              ? () {
                  if (_currentStep == 3) {
                    _confirmEnrollment();
                  } else {
                    _nextStep();
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryBlack,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey[300],
            minimumSize: const Size(double.infinity, 56),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _currentStep == 3 ? "CONFIRM ENROLLMENT" : "CONTINUE",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  fontSize: 13,
                ),
              ),
              Icon(
                _currentStep == 3
                    ? Ionicons.checkmark
                    : Ionicons.arrow_forward_outline,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmEnrollment() {
    // Show success and navigate back
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Ionicons.checkmark,
                  size: 30,
                  color: Colors.green[700],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Enrollment Successful!",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: _primaryBlack,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "You've successfully enrolled in ${widget.scheme['name']}. Your first payment is scheduled for ${DateFormat('dd MMM yyyy').format(_startDate)}.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlack,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                child: Text(
                  "GO TO DASHBOARD",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
