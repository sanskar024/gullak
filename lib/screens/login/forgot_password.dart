import 'package:HSCustomerDemo/screens/login/login_screen3.dart';
import 'package:HSCustomerDemo/screens/login/signup_screen2.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';

class ForgotPassword extends StatefulWidget {
  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final authController = Get.find<AuthController>();

  final TextEditingController _mobileController = TextEditingController();

  final FocusNode _mobileFocus = FocusNode();

  bool _mobileTouched = false;
  bool _passwordTouched = false;
  bool _obscurePassword = true;

  bool get _isMobileValid => RegExp(
          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
      .hasMatch(_mobileController.text);

  Color _getColor(bool isValid, bool touched) =>
      (!touched || isValid) ? Color(0xFF262626) : Color(0xFFA83A19);

  OutlineInputBorder _getBorder(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color, width: 0),
        borderRadius: BorderRadius.circular(8),
      );

  @override
  void initState() {
    super.initState();
    _mobileFocus.addListener(() {
      if (_mobileFocus.hasFocus && !_mobileTouched) {
        setState(() {
          _mobileTouched = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _mobileFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color mobileColor = _getColor(_isMobileValid, _mobileTouched);

    final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          //crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WelcomeHeader2(),
            SizedBox(height: 60),
            // âœ… Mobile Field
            TextField(
              controller: _mobileController,
              focusNode: _mobileFocus,
              cursorColor: mobileColor,
              style: GoogleFonts.plusJakartaSans(
                color: mobileColor,
                fontSize: 15,
                height: 1.5,
              ),
              decoration: InputDecoration(
                labelText: 'Email',
                floatingLabelBehavior: FloatingLabelBehavior.auto,
                labelStyle: GoogleFonts.plusJakartaSans(
                  color: mobileColor,
                  fontSize: 13,
                  height: 1.5,
                ),
                hintText: 'Enter email',
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
                counterText: '',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                enabledBorder: _getBorder(mobileColor),
                focusedBorder: _getBorder(mobileColor),
                border: _getBorder(mobileColor),
              ),
              onChanged: (_) => setState(() {}),
            ),

            InkWell(
              onTap: (_isMobileValid)
                  ? () {
                      print("Continue clicked");
                      authController.resetPassword(
                          context, _mobileController.text.toString());
                    }
                  : null,
              child: Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Container(
                  height: height * 0.065,
                  width: width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: (_isMobileValid)
                        ? AppColors.primaryOrange
                        : Color.fromARGB(255, 222, 222, 222),
                  ),
                  child: Center(
                    child: Text(
                      'Continue',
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
            SizedBox(
              height: 15,
            ),
            Center(
              child: Wrap(
                children: [
                  const Text("Remembered your password ? ",
                      style: TextStyle(
                        color: Color.fromRGBO(97, 97, 97, 1),
                      )),
                  GestureDetector(
                    onTap: () => Get.off(() => LoginScreen3()),
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w700,
                      ),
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
}
