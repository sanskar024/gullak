import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'coin_delivery_controller.dart';
import 'delivery_checkout_screen.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final controller = Get.find<CoinDeliveryController>();
  final _pincodeController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  bool _isPincodeVerified = false;
  bool _isVerifying = false;

  @override
  void dispose() {
    _pincodeController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _verifyPincode() {
    final pincode = _pincodeController.text.trim();
    if (pincode.length != 6) {
      Get.snackbar("Invalid", "Please enter a valid 6-digit pincode",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    // Simulate verification
    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        _isPincodeVerified = true;
        _isVerifying = false;
      });
    });
  }

  void _confirmAddress() {
    if (!_isPincodeVerified) {
      Get.snackbar("Required", "Please verify your pincode first",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final address1 = _addressLine1Controller.text.trim();
    if (address1.isEmpty) {
      Get.snackbar("Required", "Please enter your address",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final fullAddress =
        "${address1}, ${_addressLine2Controller.text.trim()}, ${_cityController.text.trim()}, ${_stateController.text.trim()} - ${_pincodeController.text.trim()}";

    // Store address in controller
    controller.deliveryAddress.value = fullAddress;
    controller.deliveryName.value =
        "User"; // Will be taken from Firebase Auth later

    Get.to(() => const DeliveryCheckoutScreen());
  }

  @override
  Widget build(BuildContext context) {
    final isGold = controller.selectedMetal.value == 'Gold';
    final Color accentColor =
        isGold ? const Color(0xFF1B4D3E) : const Color(0xFF37474F);
    final Color scaffoldBg =
        isGold ? const Color(0xFFFFFDF2) : const Color(0xFFF5F7FA);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D2D2D)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          "Add Address",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Radio header
              Row(
                children: [
                  Icon(Icons.radio_button_checked, color: accentColor),
                  const SizedBox(width: 10),
                  Text(
                    "Add New Address",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Pincode
              Text(
                "Pincode",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        hintText: "Area Pincode",
                        hintStyle: GoogleFonts.plusJakartaSans(
                            color: Colors.grey[400]),
                        counterText: "",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _isVerifying ? null : _verifyPincode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: _isPincodeVerified
                            ? Colors.green[50]
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _isVerifying
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: accentColor),
                            )
                          : Text(
                              _isPincodeVerified ? "✓ VERIFIED" : "VERIFY",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _isPincodeVerified
                                    ? Colors.green
                                    : accentColor,
                              ),
                            ),
                    ),
                  ),
                ],
              ),

              // Expandable Address Fields (shown after pincode verification)
              if (_isPincodeVerified) ...[
                const SizedBox(height: 20),
                _buildTextField("Address Line 1", "House/Flat No, Building",
                    _addressLine1Controller),
                const SizedBox(height: 14),
                _buildTextField("Address Line 2", "Street, Locality",
                    _addressLine2Controller),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                        child:
                            _buildTextField("City", "City", _cityController)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildTextField(
                            "State", "State", _stateController)),
                  ],
                ),
              ],

              const SizedBox(height: 28),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isPincodeVerified ? _confirmAddress : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "Confirm Address",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
