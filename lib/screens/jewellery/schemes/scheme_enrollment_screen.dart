import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/plan_details_screen.dart';
import 'package:HSCustomerDemo/controllers/user_schemes_controller.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/scheme_confirmation_screen.dart';
import 'dart:math';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class SchemeEnrollmentScreen extends StatefulWidget {
  final PlanType planType;
  final double monthlyAmount;

  const SchemeEnrollmentScreen({
    super.key,
    required this.planType,
    required this.monthlyAmount,
  });

  @override
  State<SchemeEnrollmentScreen> createState() => _SchemeEnrollmentScreenState();
}

class _SchemeEnrollmentScreenState extends State<SchemeEnrollmentScreen> {
  int currentStep = 1;
  final Color maroon = const Color(0xFF832729);
  final Color gold = const Color(0xFFD4AF37);

  // Form Controllers
  final TextEditingController nomineeController = TextEditingController();
  final RxBool termsAccepted = false.obs;
  final RxString selectedPaymentMethod = "gpay".obs;

  late Razorpay _razorpay;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout(double amount) {
    setState(() {
      _isProcessing = true;
    });

    final razorpayKey = dotenv.env['ROZORPAY_KEY'];
    final razorpayName = dotenv.env['ROZORPAY_NAME'] ?? 'Hero Store';
    final razorpayDescription =
        dotenv.env['ROZORPAY_DESCRIPTION'] ?? 'Scheme Payment';

    if (razorpayKey == null || razorpayKey.isEmpty) {
      debugPrint('Error: ROZORPAY_KEY not found in .env');
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment configuration missing (Key).')),
      );
      return;
    }

    var options = {
      'key': razorpayKey,
      'amount': (amount * 100).toInt(), // amount in paise
      'name': razorpayName,
      'description': razorpayDescription,
      'prefill': {
        'contact': '9123456789', // Ideally fetch from Auth or User profile
        'email': 'user@example.com' // Ideally fetch from Auth or User profile
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment initialization failed: $e')),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Handle Payment & Enrollment
    // 1. Create Scheme Data
    var rng = Random();
    String schemeId = "GH-${rng.nextInt(9000) + 1000}";
    String planName = widget.planType == PlanType.goldenHarvest
        ? "Golden Harvest"
        : widget.planType == PlanType.flexiWeight
            ? "Flexi Weight"
            : "Lump Sum";

    var newScheme = EnrolledScheme(
      id: schemeId,
      planName: planName,
      planType: planName,
      monthlyAmount: widget.monthlyAmount,
      startDate: DateTime.now(),
      totalInstallments: widget.planType == PlanType.lumpSum
          ? 1
          : (widget.planType == PlanType.flexiWeight ? 11 : 10),
      installmentsPaid: 1,
    );

    // 2. Add to Controller
    final schemesController = Get.put(UserSchemesController());
    schemesController.enrollScheme(newScheme);

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
    }

    // 3. Navigate to Success
    Get.off(() => SchemeConfirmationScreen(scheme: newScheme));
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      _isProcessing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment Failed: ${response.message}')),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() {
      _isProcessing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('External Wallet: ${response.walletName}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () {
            if (currentStep > 1) {
              setState(() => currentStep--);
            } else {
              Get.back();
            }
          },
        ),
        centerTitle: true,
        title: Text(
          _getAppBarTitle(),
          style: GoogleFonts.playfairDisplay(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline, color: Colors.grey[700]),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          _buildStepper(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildCurrentStepContent(),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (currentStep) {
      case 1:
        return "Enroll in Scheme";
      case 2:
        return "Review Details";
      case 3:
        return "Payment Method";
      default:
        return "";
    }
  }

  Widget _buildStepper() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      child: Row(
        children: [
          _buildStepNode(1, "DETAILS"),
          _buildStepLine(1),
          _buildStepNode(2, "REVIEW"),
          _buildStepLine(2),
          _buildStepNode(3, "PAY"),
        ],
      ),
    );
  }

  Widget _buildStepNode(int step, String label) {
    bool isActive = currentStep >= step;
    bool isCompleted = currentStep > step;

    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? maroon : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? maroon : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text(
                    step.toString(),
                    style: GoogleFonts.inter(
                      color: isActive ? Colors.white : Colors.grey.shade400,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isActive ? maroon : Colors.grey.shade400,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    bool isActive = currentStep > step;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20, left: 4, right: 4),
        color: isActive ? maroon : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    if (currentStep == 1) return _buildStep1Details();
    if (currentStep == 2) return _buildStep2Review();
    if (currentStep == 3) return _buildStep3Payment();
    return Container();
  }

  // STEP 1: Details
  Widget _buildStep1Details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.planType == PlanType.lumpSum
              ? "Investment Amount"
              : "Monthly Installment Amount",
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "₹ ${widget.monthlyAmount.toInt()}",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    "Eligible",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Text(
            "Multiples of ₹1,000",
            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          "Duration",
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.planType == PlanType.lumpSum ? "12 Months" : "11 Months",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Icon(Icons.lock_outline, size: 18, color: Colors.grey[400]),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // Projected Benefit Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFFFFFBEB), const Color(0xFFFFF8E1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.stars, color: Color(0xFFB45309), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Projected Benefit",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildBenefitRow(
                  "Total You Pay",
                  "₹${(widget.planType == PlanType.lumpSum ? widget.monthlyAmount : widget.monthlyAmount * 11).toInt()}",
                  false),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Color(0xFFFCD34D), height: 1),
              ),
              _buildBenefitRow(
                  widget.planType == PlanType.flexiWeight
                      ? "VA DISCOUNT"
                      : "MATURITY BONUS",
                  widget.planType == PlanType.flexiWeight
                      ? "18% OFF"
                      : "₹${(widget.planType == PlanType.lumpSum ? widget.monthlyAmount * 0.08 : widget.monthlyAmount).toInt()}",
                  true),
            ],
          ),
        ),

        const SizedBox(height: 30),

        Text(
          "Nominee Name",
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: nomineeController,
          decoration: InputDecoration(
            hintText: "Enter Full Name",
            hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: maroon),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitRow(String label, String value, bool isHighlight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isHighlight ? 12 : 13,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            color: isHighlight ? maroon : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: isHighlight ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isHighlight ? maroon : Colors.black87,
          ),
        ),
      ],
    );
  }

  // STEP 2: Review
  Widget _buildStep2Review() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF2F2),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.planType == PlanType.goldenHarvest
                          ? "Golden Harvest"
                          : widget.planType == PlanType.flexiWeight
                              ? "Flexi Weight"
                              : "Lump Sum Secure",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: maroon,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.planType == PlanType.lumpSum
                          ? "Fixed Investment Plan"
                          : widget.planType == PlanType.flexiWeight
                              ? "Gold Weight Accumulation"
                              : "Recurring Deposit Scheme",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: maroon.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Details List
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildReviewRow(
                        widget.planType == PlanType.lumpSum
                            ? "Investment Amount"
                            : "Monthly Amount",
                        "₹${widget.monthlyAmount.toInt()}"),
                    const SizedBox(height: 16),
                    _buildReviewRow(
                        "Duration",
                        widget.planType == PlanType.lumpSum
                            ? "12 Months"
                            : "11 Months"),
                    const SizedBox(height: 16),
                    _buildReviewRow("Total Contribution",
                        "₹${(widget.planType == PlanType.lumpSum ? widget.monthlyAmount : widget.monthlyAmount * 11).toInt()}"),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Nominee Name",
                            style: GoogleFonts.inter(
                                fontSize: 13, color: Colors.grey[600])),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              nomineeController.text.isNotEmpty
                                  ? nomineeController.text
                                  : "Not Provided",
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87),
                            ),
                            Text("Spouse",
                                style: GoogleFonts.inter(
                                    fontSize: 10, color: Colors.grey)),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.stars,
                                  size: 16, color: Color(0xFFB45309)),
                              const SizedBox(width: 8),
                              Text(
                                  widget.planType == PlanType.flexiWeight
                                      ? "VA Discount"
                                      : "Maturity Benefit",
                                  style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87)),
                            ],
                          ),
                          Text(
                            widget.planType == PlanType.flexiWeight
                                ? "18% OFF"
                                : "₹${(widget.planType == PlanType.lumpSum ? widget.monthlyAmount * 0.08 : widget.monthlyAmount).toInt()}", // Bonus amount
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: maroon),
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

        const SizedBox(height: 24),

        // Terms
        Obx(() => GestureDetector(
              onTap: () => termsAccepted.value = !termsAccepted.value,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: termsAccepted.value ? maroon : Colors.transparent),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: termsAccepted.value,
                        activeColor: maroon,
                        onChanged: (val) => termsAccepted.value = val!,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "I agree to the Terms & Conditions",
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "• I understand the 11-month lock-in period.\n• Premature closure will result in bonus deduction.",
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                color: Colors.grey[600],
                                height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600])),
        Text(value,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      ],
    );
  }

  // STEP 3: Payment
  Widget _buildStep3Payment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("SAVED UPI OPTIONS",
            style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
                letterSpacing: 0.5)),
        const SizedBox(height: 12),
        _buildPaymentOption(
          id: "gpay",
          title: "Google Pay",
          subtitle: "priya.sharma@okhdfcbank",
          icon: Icons.account_balance_wallet, // Placeholder for GPay
          tag: "Last Used",
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () {},
          icon: Icon(Icons.add_circle_outline, color: maroon, size: 20),
          label: Text("Add new UPI ID",
              style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w600, color: maroon)),
          style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: Alignment.centerLeft),
        ),
        const SizedBox(height: 30),
        Text("OTHER PAYMENT METHODS",
            style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
                letterSpacing: 0.5)),
        const SizedBox(height: 12),
        _buildPaymentOption(
          id: "netbanking",
          title: "Net Banking",
          subtitle: "HDFC, SBI, ICICI & more",
          icon: Icons.account_balance,
        ),
        const SizedBox(height: 12),
        _buildPaymentOption(
          id: "card",
          title: "Credit / Debit Cards",
          subtitle: "Visa, Mastercard, RuPay",
          icon: Icons.credit_card,
        ),
      ],
    );
  }

  Widget _buildPaymentOption(
      {required String id,
      required String title,
      required String subtitle,
      required IconData icon,
      String? tag}) {
    return Obx(() {
      bool isSelected = selectedPaymentMethod.value == id;
      return GestureDetector(
        onTap: () => selectedPaymentMethod.value = id,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isSelected ? maroon : Colors.grey.shade200,
                width: isSelected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.brown[700]),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(title,
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87)),
                        if (tag != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(4)),
                            child: Text(tag,
                                style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green)),
                          )
                        ]
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isSelected ? maroon : Colors.grey.shade300,
                      width: isSelected ? 6 : 1.5),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          if (currentStep != 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock, size: 12, color: Colors.green),
                      const SizedBox(width: 4),
                      Text("Secure Checkout",
                          style: GoogleFonts.inter(
                              fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                  Text("Step $currentStep of 3",
                      style: GoogleFonts.inter(
                          fontSize: 11, color: Colors.grey[600])),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (currentStep < 3) {
                  setState(() => currentStep++);
                } else {
                  // Pay
                  if (!_isProcessing) {
                    _openCheckout(widget.monthlyAmount);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: maroon,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentStep == 3
                        ? (_isProcessing
                            ? "Processing..."
                            : "Pay ₹${widget.monthlyAmount.toInt()}")
                        : (currentStep == 2
                            ? "Confirm Details"
                            : "Proceed to Pay ₹${widget.monthlyAmount.toInt()}"),
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                  if (currentStep != 2) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward,
                        color: Colors.white, size: 18),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
