import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/utils/constants.dart';

import '../controllers/auth_controller.dart';
import '../utils/app_colors.dart';

class MissingDetailsEntryPopup extends StatefulWidget {
  @override
  State<MissingDetailsEntryPopup> createState() =>
      _MissingDetailsEntryPopupState();
}

class _MissingDetailsEntryPopupState extends State<MissingDetailsEntryPopup> {
  final authController = Get.find<AuthController>();

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  final authCtrl = Get.find<AuthController>();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  bool _mobileTouched = false;
  bool _obscurePassword = true;

  bool get _isPhoneValid =>
      RegExp(r'^[0-9]{10}$').hasMatch(_phoneController.text);

  Color _getColor(bool isValid, bool touched) => (!touched || isValid)
      ? Color(0xFF262626)
      :
      //Color(0xFFA83A19);
      AppColors.primaryGreen;
  OutlineInputBorder _getBorder(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color, width: 0),
        borderRadius: BorderRadius.circular(8),
      );

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() {
      if (_nameFocus.hasFocus && !_mobileTouched) {
        setState(() {
          _mobileTouched = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _phoneFocus.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color mobileColor = _getColor(_isPhoneValid, _mobileTouched);
    final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    width * 0.04,
                    height * 0.15,
                    width * 0.04,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WelcomeHeader(
                        str: 'Enter missing details',
                      ),
                      SizedBox(height: height * 0.15),

                      // Name Feild
                      TextField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        cursorColor: mobileColor,
                        style: GoogleFonts.plusJakartaSans(
                          color: mobileColor,
                          fontSize: 15,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          suffixIcon: Icon(Icons.person),
                          labelText: 'Name',
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          labelStyle: GoogleFonts.plusJakartaSans(
                            color: mobileColor,
                            fontSize: 13,
                            height: 1.5,
                          ),
                          hintText: 'Enter Name',
                          hintStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                          counterText: '',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: width * 0.03,
                            vertical: height * 0.02,
                          ),
                          enabledBorder: _getBorder(mobileColor),
                          focusedBorder: _getBorder(mobileColor),
                          border: _getBorder(mobileColor),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      SizedBox(height: height * 0.03),

                      // âœ… Password Field
                      TextField(
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        maxLength: 20,
                        cursorColor: mobileColor,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(
                          color: mobileColor,
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 15,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                            labelText: 'Phone Number',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            labelStyle: GoogleFonts.plusJakartaSans(
                              color: mobileColor,
                              fontSize: 13,
                              height: 1.5,
                            ),
                            hintText: 'Enter Phone Number',
                            hintStyle: const TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                            counterText: '',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: width * 0.03,
                              vertical: height * 0.02,
                            ),
                            enabledBorder: _getBorder(mobileColor),
                            focusedBorder: _getBorder(mobileColor),
                            border: _getBorder(mobileColor),
                            // suffixIconConstraints: BoxConstraints(
                            //   minHeight: height * 0.04,
                            //   minWidth: width * 0.05,
                            // ),
                            suffixIcon: Icon(Icons.phone)),
                        onChanged: (_) => setState(() {}),
                      ),
                      SizedBox(height: height * 0.015),

                      GestureDetector(
                        onTap: () async {
                          try {
                            if (_isPhoneValid &&
                                _nameController.text.trim().isNotEmpty &&
                                _nameController.text.trim().length >= 5) {
                              print(
                                  "email:${FirebaseAuth.instance.currentUser}");

                              authCtrl.isLoading.value = true;

                              await authCtrl.storeUserDetails(
                                  name: _nameController.text,
                                  email: FirebaseAuth
                                          .instance.currentUser!.email ??
                                      '',
                                  mobile: _phoneController.text);
                              log("Missing Details Filled Successfully");
                            } else {
                              log("Failed Missing Details Validation");
                            }
                            authCtrl.isLoading.value = false;
                          } catch (e) {
                            print("Failed To edit Missing Details");
                          } finally {
                            authCtrl.isLoading.value = false;
                            Get.back();
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.only(top: height * 0.03),
                          child: Container(
                            height: height * 0.065,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: _isPhoneValid
                                  ? AppColors.primaryGreen
                                  : Colors.grey,
                            ),
                            child: Obx(
                              () => Center(
                                child: authController.isLoading.value
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Save Details',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.manrope(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          height: 1.5,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class WelcomeHeader extends StatelessWidget {
  final String? str;
  const WelcomeHeader({required this.str, super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: height * 0.04,
              width: width * 0.08,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset("assets/icons/cluck.jpeg"),
            ),
            SizedBox(width: width * 0.02),
            Text(
              AppConstants.appName,
              textAlign: TextAlign.left,
              style: GoogleFonts.manrope(
                color: const Color.fromRGBO(25, 25, 25, 1),
                fontSize: 16,
                fontWeight: FontWeight.normal,
                height: 1,
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.005),
        Text(
          'Oops!',
          textAlign: TextAlign.left,
          style: GoogleFonts.plusJakartaSans(
            color: const Color.fromRGBO(25, 25, 25, 1),
            fontSize: 19,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
        SizedBox(height: height * 0.005),
        Text(
          str!,
          textAlign: TextAlign.left,
          style: GoogleFonts.plusJakartaSans(
            color: const Color.fromRGBO(25, 25, 25, 1),
            fontSize: 12,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
