
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../controllers/auth_controller.dart';

class ResetPassword extends StatefulWidget {
  @override
  _ResetPasswordState createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  bool _isPasswordVisible = false;
  bool _isChecked = false;
  final authController=Get.find<AuthController>();

  final TextEditingController emailController = TextEditingController();





  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;


    return Obx(
          ()=> Stack(
          children: [ Scaffold(
            resizeToAvoidBottomInset: true, // Prevents overflow when keyboard appears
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
                            Container(
                              height: screenHeight * 0.45,
                              width: double.infinity,
                              color: Colors.black,
                              padding: EdgeInsets.only(left: 20, bottom: 30),
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                "cluckandegg Login\nTell us your login details.",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.06,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // White Section
                            Container(
                              color: Colors.white,
                              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: screenHeight * 0.05),

                                  //name
                                  TextField(
                                    controller: emailController,
                                    decoration: InputDecoration(
                                      hintText: "Email",
                                      // labelText: "Email",
                                      border: OutlineInputBorder(),
                                      suffixIcon: Icon(Icons.email,),
                                    ),
                                  ),

                                 /* SizedBox(height: screenHeight * 0.02),

                                  // Password Field
                                  TextField(
                                    controller: passwordController,
                                    obscureText: !_isPasswordVisible,
                                    decoration: InputDecoration(
                                      labelText: "Password",
                                      border: OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isPasswordVisible = !_isPasswordVisible;
                                          });
                                        },
                                      ),
                                    ),
                                  ),*/

                                  //   SizedBox(height: screenHeight * 0.02),

                               //   SizedBox(height: screenHeight * 0.02),







                                  SizedBox(height: screenHeight * 0.05),

                                  // Agree & Continue Button
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.purple,
                                        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () {
                                        // Handle login
                                        String email = emailController.text.trim();
                                      //  String password = passwordController.text.trim();
                                        authController.resetPassword(context, email);
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Reset Password",
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.05,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: screenWidth * 0.04),
                                          Icon(Icons.arrow_forward, color: Colors.white),
                                        ],
                                      ),
                                    ),
                                  ),
                                /*  SizedBox(height: screenHeight * 0.02),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("Don't Have an account ?",style: TextStyle(
                                          color: Colors.black,
                                          fontSize: screenHeight*0.018
                                      ),),
                                      SizedBox(width: screenWidth*0.02,),
                                      InkWell(
                                        onTap: ()
                                        {
                                         // Get.to(()=>SignUpScreen2());
                                        },
                                        child: Text("SignUp",style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: screenHeight*0.018,

                                        ),),
                                      ),

                                    ],
                                  ),

                                  SizedBox(height: screenHeight * 0.03),*/
                                ],
                              ),
                            ),

                           /* Spacer(),

                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: InkWell(
                                onTap: ()
                                {
                               //   Get.to(()=>SignUpScreen2());
                                },
                                child: Text("Forgot Password",style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: screenHeight*0.018,

                                ),),
                              ),
                            ),*/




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
          ]
      ),
    );
  }
}