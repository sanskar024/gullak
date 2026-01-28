import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/controllers/auth_controller.dart';
import 'package:HSCustomerDemo/screens/login/login_screen2.dart';

class SignUpScreen2 extends StatefulWidget {
  @override
  State<SignUpScreen2> createState() => _SignUpScreen2State();
}

class _SignUpScreen2State extends State<SignUpScreen2> {
  bool _isPasswordVisible = false;
  bool _isChecked = false;
  final authController = Get.find<AuthController>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController confirmpasswordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Obx(
      () => Stack(
        children: [
          Scaffold(
            resizeToAvoidBottomInset: true,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            // Black Header (40% of screen)
                            /* Container(
                            height: screenHeight * 0.25,
                            width: double.infinity,
                            color: Colors.black,
                            padding: EdgeInsets.only(left: 20, bottom: 30),
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              "Organic Store SignUp\nTell us your details.",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth * 0.06,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),*/

                            // White Section
                            Expanded(
                              child: Container(
                                color: Colors.white,
                                padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.05),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: screenHeight * 0.03),

                                    TextField(
                                      controller: nameController,
                                      decoration: InputDecoration(
                                        hintText: "Name",
                                        // labelText: "Email",
                                        border: OutlineInputBorder(),
                                        suffixIcon: Icon(
                                          Icons.person,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.02),
                                    TextField(
                                      controller: mobileController,
                                      decoration: InputDecoration(
                                        hintText: "Mobile Number",
                                        // labelText: "Email",
                                        border: OutlineInputBorder(),
                                        suffixIcon: Icon(
                                          Icons.phone,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.02),

                                    TextField(
                                      controller: emailController,
                                      decoration: InputDecoration(
                                        hintText: "Email",
                                        // labelText: "Email",
                                        border: OutlineInputBorder(),
                                        suffixIcon: Icon(Icons.email),
                                      ),
                                    ),

                                    SizedBox(height: screenHeight * 0.02),

                                    TextField(
                                      controller: passwordController,
                                      obscureText: !_isPasswordVisible,
                                      decoration: InputDecoration(
                                        labelText: "Password",
                                        border: OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isPasswordVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isPasswordVisible =
                                                  !_isPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: screenHeight * 0.02),

                                    TextField(
                                      controller: confirmpasswordController,
                                      obscureText: !_isPasswordVisible,
                                      decoration: InputDecoration(
                                        labelText: "Confirm Password",
                                        border: OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isPasswordVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isPasswordVisible =
                                                  !_isPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: screenHeight * 0.03),

                                    // Agree & Continue Button
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.purple,
                                          padding: EdgeInsets.symmetric(
                                              vertical: screenHeight * 0.02),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        onPressed: () {
                                          String email =
                                              emailController.text.trim();
                                          String password =
                                              passwordController.text.trim();
                                          if (authController.validate(
                                              context: context,
                                              name: nameController.text,
                                              mobile: mobileController.text,
                                              email: emailController.text,
                                              password: passwordController.text,
                                              confirmPassword:
                                                  confirmpasswordController
                                                      .text)) {
                                            authController.signup(
                                                email,
                                                password,
                                                nameController.text,
                                                mobileController.text);
                                          }
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Sign Up",
                                              style: TextStyle(
                                                fontSize: screenWidth * 0.05,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(width: screenWidth * 0.02),
                                            Icon(Icons.arrow_forward,
                                                color: Colors.white),
                                          ],
                                        ),
                                      ),
                                    ),

                                    SizedBox(
                                      height: screenHeight * 0.02,
                                    ),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Already Have an account ?",
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: screenHeight * 0.018),
                                        ),
                                        SizedBox(
                                          width: screenWidth * 0.02,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Get.to(() => LoginScreen2());
                                          },
                                          child: Text(
                                            "Login",
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontSize: screenHeight * 0.018,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: screenHeight * 0.03),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (authController.isLoading.value)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}

class WelcomeHeader2 extends StatelessWidget {
  const WelcomeHeader2({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                    height: 30,
                    width: 30,
                    decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(10)),
                    child: Image.asset("assets/icons/cluck.jpeg")),
                //  SvgPicture.asset("assets/icons/hello_icon"),
                const SizedBox(width: 10),
                Text(
                  'Cluck and Egg',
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
            const SizedBox(height: 4),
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
            const SizedBox(height: 4),
            Text(
              'Login with your credentials',
              textAlign: TextAlign.left,
              style: GoogleFonts.plusJakartaSans(
                color: const Color.fromRGBO(25, 25, 25, 1),
                fontSize: 12,
                fontWeight: FontWeight.normal,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
