import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/login/signup_screen_email.dart';
import 'package:HSCustomerDemo/utils/constants.dart';
import 'package:ionicons/ionicons.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';
import 'forgot_password.dart';
import '../home/home_menu.dart';

class LoginScreen3 extends StatefulWidget {
  @override
  State<LoginScreen3> createState() => _LoginScreen3State();
}

class _LoginScreen3State extends State<LoginScreen3> {
  final authController = Get.find<AuthController>();

  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _mobileFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _mobileTouched = false;
  bool _passwordTouched = false;
  bool _obscurePassword = true;

  bool get _isMobileValid => RegExp(
          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
      .hasMatch(_mobileController.text);
  bool get _isPasswordValid => _passwordController.text.length >= 6;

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
    _mobileFocus.addListener(() {
      if (_mobileFocus.hasFocus && !_mobileTouched) {
        setState(() {
          _mobileTouched = true;
        });
      }
    });

    _passwordFocus.addListener(() {
      if (_passwordFocus.hasFocus && !_passwordTouched) {
        setState(() {
          _passwordTouched = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    _mobileFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>?;
    final redirect = args?["redirect"];
    final Color mobileColor = _getColor(_isMobileValid, _mobileTouched);
    final Color passwordColor = _getColor(_isPasswordValid, _passwordTouched);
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Spacer(),
                          InkWell(
                            onTap: () {
                              Get.offAll(() => HomeMenu());
                            },
                            child: Row(
                              children: [
                                Text(
                                  "Skip ",
                                  style: GoogleFonts.plusJakartaSans(
                                      color: Colors.black),
                                ),
                                Icon(Icons.chevron_right)
                              ],
                            ),
                          ),
                        ],
                      ),
                      const WelcomeHeader(
                        str: 'Login with your credentials',
                      ),
                      SizedBox(height: height * 0.15),

                      // âœ… Mobile Field
                      Obx(() {
                        final hasError =
                            authController.emailError.value != null;
                        final Color mobileColor = hasError
                            ? Colors.red
                            : _getColor(_isMobileValid, _mobileTouched);

                        return TextField(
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
                            errorText: authController
                                .emailError.value, // null â†’ no error
                            errorStyle: TextStyle(color: Colors.red),
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            labelStyle: GoogleFonts.plusJakartaSans(
                              color: mobileColor,
                              fontSize: 13,
                              height: 1.5,
                            ),
                            hintText: 'Enter email',
                            hintStyle: const TextStyle(
                                color: Colors.grey, fontSize: 15),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: width * 0.03,
                              vertical: height * 0.02,
                            ),
                            enabledBorder: _getBorder(mobileColor),
                            focusedBorder: _getBorder(mobileColor),
                            errorBorder: _getBorder(Colors.red),
                            focusedErrorBorder: _getBorder(Colors.red),
                          ),
                          onChanged: (_) {
                            setState(() {});
                            authController.emailError.value =
                                null; // clear on typing
                          },
                        );
                      }),

                      SizedBox(height: height * 0.03),

                      // âœ… Password Field

                      Obx(() {
                        final hasError =
                            authController.passwordError.value != null;
                        final Color passwordColor = hasError
                            ? Colors.red
                            : _getColor(_isPasswordValid, _passwordTouched);

                        return TextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          obscureText: _obscurePassword,
                          maxLength: 20,
                          cursorColor: passwordColor,
                          style: TextStyle(
                            color: passwordColor,
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 15,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            errorText: authController.passwordError.value,
                            errorStyle: TextStyle(color: Colors.red),
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            labelStyle: GoogleFonts.plusJakartaSans(
                              color: passwordColor,
                              fontSize: 13,
                              height: 1.5,
                            ),
                            hintText: 'Enter password',
                            hintStyle: const TextStyle(
                                color: Colors.grey, fontSize: 15),
                            counterText: '',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: width * 0.03,
                              vertical: height * 0.02,
                            ),
                            enabledBorder: _getBorder(passwordColor),
                            focusedBorder: _getBorder(passwordColor),
                            errorBorder: _getBorder(Colors.red),
                            focusedErrorBorder: _getBorder(Colors.red),
                            suffixIconConstraints: BoxConstraints(
                              minHeight: height * 0.03,
                              minWidth: width * 0.05,
                            ),
                            suffixIcon: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              child: Padding(
                                padding: EdgeInsets.only(right: width * 0.02),
                                child: SvgPicture.asset(
                                  _obscurePassword
                                      ? 'assets/icons/eye.svg'
                                      : 'assets/icons/eye.svg',
                                  width: width * 0.08,
                                  height: height * 0.035,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {});
                            authController.passwordError.value = null;
                          },
                        );
                      }),
                      SizedBox(height: height * 0.015),

                      Row(
                        children: [
                          const Spacer(),
                          InkWell(
                            onTap: () {
                              Get.to(() => ForgotPassword());
                            },
                            child: Text(
                              'Forgot password?',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(
                                color: const Color.fromRGBO(76, 76, 76, 1),
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      GestureDetector(
                        onTap: (_isMobileValid && _isPasswordValid)
                            ? () {
                                authController.login(
                                    _mobileController.text.trim(),
                                    _passwordController.text.trim(),
                                    context,
                                    redirect ?? '');
                              }
                            : null,
                        child: Padding(
                          padding: EdgeInsets.only(top: height * 0.03),
                          child: Container(
                            height: height * 0.065,
                            width: width,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: (_isMobileValid && _isPasswordValid)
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
                      ),
                      SizedBox(height: 15),
                      Center(
                        child: Wrap(
                          children: [
                            const Text("Don't have an account? ",
                                style: TextStyle(
                                  color: Color.fromRGBO(97, 97, 97, 1),
                                )),
                            GestureDetector(
                              onTap: () => Get.off(() => SignUpScreen3Email()),
                              child: Text(
                                "Sign Up",
                                style: TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      /*   SizedBox(height: 15),
                      Center(
                        child: InkWell(
                          onTap: ()
                          {
                            Get.to(()=>LoginScreen3Mobile());
                          },
                          child: Text(
                            'Login with Mobile',
                            style: GoogleFonts.manrope(
                              fontSize: height * 0.018,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ),*/
                      SizedBox(height: 40), // Optional bottom spacing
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
                child: Image.asset(
                  'assets/icons/cluck.jpeg',
                )),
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
          'Welcome!',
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
