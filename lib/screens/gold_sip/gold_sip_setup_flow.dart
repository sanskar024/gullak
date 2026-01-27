import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:intl/intl.dart';

/// Gold SIP Setup Flow - Multi-step onboarding
/// Steps: 1. Amount Selection → 2. Frequency → 3. Payment Method → 4. Auto-pay Setup → 5. Review & Confirm
class GoldSipSetupFlow extends StatefulWidget {
  const GoldSipSetupFlow({super.key});

  @override
  State<GoldSipSetupFlow> createState() => _GoldSipSetupFlowState();
}

class _GoldSipSetupFlowState extends State<GoldSipSetupFlow> {
  final PageController _pageController = PageController();
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _accentGold = const Color(0xFFD4AF37);

  // User selections
  int _currentStep = 0;
  double _selectedAmount = 5000;
  String _selectedFrequency = 'Monthly';
  String _selectedPaymentMethod = '';
  int _selectedDate = 1;
  bool _autoPayEnabled = false;

  final List<String> _frequencies = ['Weekly', 'Monthly', 'Quarterly'];
  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'UPI', 'icon': Ionicons.wallet_outline, 'subtitle': 'Pay via UPI'},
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

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 4) {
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
          "SET UP SIP",
          style: GoogleFonts.inter(
            color: _primaryBlack,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 2.0,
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
                _buildAmountSelectionStep(),
                _buildFrequencyStep(),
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
        children: List.generate(5, (index) {
          final isActive = index <= _currentStep;
          final isCompleted = index < _currentStep;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index < 4 ? 8 : 0),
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

  // STEP 1: Amount Selection
  Widget _buildAmountSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "How much would you like to invest?",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Choose a monthly investment amount that suits your budget.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // Amount Display
          Center(
            child: Column(
              children: [
                Text(
                  "₹${NumberFormat("#,##,###").format(_selectedAmount)}",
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

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primaryBlack,
              inactiveTrackColor: Colors.grey[200],
              thumbColor: _primaryBlack,
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            ),
            child: Slider(
              value: _selectedAmount,
              min: 500,
              max: 50000,
              divisions: 99,
              onChanged: (value) => setState(() => _selectedAmount = value),
            ),
          ),

          const SizedBox(height: 8),

          // Min/Max labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹500",
                  style:
                      GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
              Text("₹50,000",
                  style:
                      GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
            ],
          ),

          const SizedBox(height: 40),

          // Quick amount buttons
          Text(
            "QUICK SELECT",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [1000, 2500, 5000, 10000, 25000].map((amount) {
              final isSelected = _selectedAmount == amount.toDouble();
              return GestureDetector(
                onTap: () =>
                    setState(() => _selectedAmount = amount.toDouble()),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryBlack : Colors.white,
                    border: Border.all(
                      color: isSelected ? _primaryBlack : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    "₹${NumberFormat("#,###").format(amount)}",
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : _primaryBlack,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 40),

          // Projection preview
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
                  "5-YEAR PROJECTION",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Colors.grey[500],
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
                          "Total Invested",
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${NumberFormat("#,##,###").format(_selectedAmount * 60)}",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _primaryBlack,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Projected Value",
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${NumberFormat("#,##,###").format(_selectedAmount * 60 * 1.75)}",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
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

  // STEP 2: Frequency Selection
  Widget _buildFrequencyStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose your investment frequency",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Select how often you'd like to invest in gold.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // Frequency options
          ...(_frequencies.map((frequency) {
            final isSelected = _selectedFrequency == frequency;
            String subtitle = '';
            String perInstallment = '';

            switch (frequency) {
              case 'Weekly':
                subtitle = 'Invest every week';
                perInstallment =
                    '₹${NumberFormat("#,###").format(_selectedAmount / 4)}';
                break;
              case 'Monthly':
                subtitle = 'Invest every month';
                perInstallment =
                    '₹${NumberFormat("#,###").format(_selectedAmount)}';
                break;
              case 'Quarterly':
                subtitle = 'Invest every 3 months';
                perInstallment =
                    '₹${NumberFormat("#,###").format(_selectedAmount * 3)}';
                break;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () => setState(() => _selectedFrequency = frequency),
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
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? Colors.white : Colors.grey[400]!,
                            width: 2,
                          ),
                          color: isSelected ? Colors.white : Colors.transparent,
                        ),
                        child: isSelected
                            ? Center(
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _primaryBlack,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              frequency,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color:
                                    isSelected ? Colors.white : _primaryBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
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
                      Text(
                        perInstallment,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : _primaryBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList()),

          const SizedBox(height: 24),

          // Date selection
          Text(
            "PREFERRED DATE",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _selectedFrequency == 'Weekly'
                ? "Select day of the week"
                : "Select date of the month",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),

          // Date picker (simplified)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              _selectedFrequency == 'Weekly' ? 7 : 28,
              (index) {
                final date = index + 1;
                final isSelected = _selectedDate == date;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? _primaryBlack : Colors.white,
                      border: Border.all(
                        color: isSelected ? _primaryBlack : Colors.grey[300]!,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _selectedFrequency == 'Weekly'
                            ? [
                                'Mon',
                                'Tue',
                                'Wed',
                                'Thu',
                                'Fri',
                                'Sat',
                                'Sun'
                              ][index]
                            : date.toString(),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : _primaryBlack,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // STEP 3: Payment Method
  Widget _buildPaymentMethodStep() {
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
            "Choose how you'd like to make payments for your SIP.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // Payment method cards
          ...(_paymentMethods.map((method) {
            final isSelected = _selectedPaymentMethod == method['name'];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () =>
                    setState(() => _selectedPaymentMethod = method['name']),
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
                        method['icon'],
                        color: isSelected ? Colors.white : _primaryBlack,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name'],
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color:
                                    isSelected ? Colors.white : _primaryBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              method['subtitle'],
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
          }).toList()),

          const SizedBox(height: 24),

          // Security note
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Icon(Ionicons.shield_checkmark_outline,
                    size: 20, color: Colors.grey[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Your payment information is encrypted and secure",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.4,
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

  // STEP 4: Auto-pay Setup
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
            "Never miss an investment. Set up automatic payments for hassle-free investing.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // Auto-pay toggle card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _autoPayEnabled ? _primaryBlack : const Color(0xFFF9F9F9),
              border: Border.all(
                color: _autoPayEnabled ? _primaryBlack : Colors.grey[200]!,
              ),
            ),
            child: Column(
              children: [
                Row(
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
                              color: _autoPayEnabled
                                  ? Colors.white
                                  : _primaryBlack,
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
                      onChanged: (value) =>
                          setState(() => _autoPayEnabled = value),
                      activeColor: Colors.white,
                      activeTrackColor: Colors.grey[700],
                      inactiveThumbColor: Colors.grey[400],
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Benefits
          Text(
            "BENEFITS",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),

          _buildBenefitItem(
            Ionicons.calendar_outline,
            "Never miss a payment",
            "Automatic deduction ensures consistent investing",
          ),
          const SizedBox(height: 16),
          _buildBenefitItem(
            Ionicons.notifications_off_outline,
            "No reminders needed",
            "Set it and forget it - we handle the rest",
          ),
          const SizedBox(height: 16),
          _buildBenefitItem(
            Ionicons.close_circle_outline,
            "Cancel anytime",
            "You can disable auto-pay whenever you want",
          ),

          const SizedBox(height: 32),

          // Note
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9E6),
              border: Border.all(color: _accentGold.withOpacity(0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Ionicons.information_circle_outline,
                    size: 20, color: _accentGold),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "You'll receive a notification 24 hours before each auto-debit",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[800],
                      height: 1.4,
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

  Widget _buildBenefitItem(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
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
                subtitle,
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

  // STEP 5: Review & Confirm
  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Review your SIP",
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: _primaryBlack,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Please review your investment details before confirming.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),

          // Summary card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _primaryBlack,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "SIP SUMMARY",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 20),
                _buildSummaryRow("Investment Amount",
                    "₹${NumberFormat("#,##,###").format(_selectedAmount)}"),
                const SizedBox(height: 16),
                _buildSummaryRow("Frequency", _selectedFrequency),
                const SizedBox(height: 16),
                _buildSummaryRow("Payment Method", _selectedPaymentMethod),
                const SizedBox(height: 16),
                _buildSummaryRow(
                    "Auto-pay", _autoPayEnabled ? "Enabled" : "Disabled"),
                const SizedBox(height: 16),
                _buildSummaryRow(
                  "First Payment",
                  DateFormat('dd MMM yyyy')
                      .format(DateTime.now().add(const Duration(days: 1))),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Terms & Conditions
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
                        text: "Privacy Policy",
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
        (_currentStep == 1) ||
        (_currentStep == 2 && _selectedPaymentMethod.isNotEmpty) ||
        (_currentStep == 3) ||
        (_currentStep == 4);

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
                  if (_currentStep == 4) {
                    // Final step - process SIP
                    _confirmSIP();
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
                _currentStep == 4 ? "CONFIRM & START SIP" : "CONTINUE",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  fontSize: 13,
                ),
              ),
              Icon(
                _currentStep == 4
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

  void _confirmSIP() {
    // Show success screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GoldSipSuccessScreen()),
    );
  }
}

/// Success Screen after SIP setup
class GoldSipSuccessScreen extends StatelessWidget {
  const GoldSipSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryBlack = const Color(0xFF1A1A1A);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Ionicons.checkmark,
                  size: 40,
                  color: Colors.green[700],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                "SIP Activated!",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: primaryBlack,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Your Gold SIP has been successfully set up.\nYour first payment will be processed soon.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.6,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlack,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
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
                    fontSize: 13,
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
