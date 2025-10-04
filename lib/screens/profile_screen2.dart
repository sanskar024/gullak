import 'package:cluckandegg/screens/settings_screen.dart';
import 'package:cluckandegg/screens/signup_screen_email.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:cluckandegg/screens/my_orders_screen.dart';
import 'package:google_fonts/google_fonts.dart';


import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../utils/app_colors.dart';
import 'home_menu.dart';
import 'login_screen3.dart';

class ProfileScreen2 extends StatefulWidget
{
  const ProfileScreen2({super.key});

  @override
  State<ProfileScreen2> createState() => _ProfileScreenState2();
}

class _ProfileScreenState2 extends State<ProfileScreen2> {
  final AuthController authController=Get.find<AuthController>();

  final  profileController = Get.put<ProfileController>(ProfileController());
  final appController=Get.find<AppScreenController>();


  @override
  Widget build(BuildContext context) {
    var user=FirebaseAuth.instance.currentUser;
    profileController.getAppVersion();

   var height=MediaQuery.of(context).size.height;
   var width=MediaQuery.of(context).size.width;


   var  name= " ";
   var email= " ";
   var role="";


    return  PopScope(
      canPop: false, // blocks the back button
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          appController.selectedMenu.value = 0;
        }
      },
      child:user == null
          ? _buildProfileLoginPrompt(context) // 🔹 Guest → show login/register prompt
          :  Obx(
          ()=> Scaffold(
          backgroundColor: (profileController.isLightMode==true)? Colors.white :
          Color(0xff0D0D0D),
          body: Padding(
            padding: EdgeInsets.fromLTRB(15, 45, 25, 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: MediaQuery.of(context).size.height*0.04,
                      width: MediaQuery.of(context).size.width*0.03,
                      decoration: BoxDecoration(
                          borderRadius : BorderRadius.only(
                            topLeft: Radius.circular(3),
                            topRight: Radius.circular(3),
                            bottomLeft: Radius.circular(3),
                            bottomRight: Radius.circular(3),
                          ),
                          color : Color.fromRGBO(189, 161, 238, 1)),
                    ),
                    SizedBox(width: 12,),
                    Text("My Profile",style: TextStyle(
                        color:
                        (profileController.isLightMode==true)? Colors.black:
                        Colors.white,
                        fontFamily: 'SpaceGrotesk',
                        // fontWeight: FontWeight.bold,
                        fontSize: 18
                    ),)
                  ],
                ),
                SizedBox(height: 20,),
                Container(
                  width: MediaQuery.of(context).size.width*1,
                  height: MediaQuery.of(context).size.height*0.12,
                  decoration: BoxDecoration(

                    color : //Color.fromRGBO(240, 240, 240, 1),
                    (profileController.isLightMode==true)?
                    Color(0xff0D0D0D): Colors.white,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(14, 0,0, 0),
                        child: Text(profileController.nameuser.value??'', style: TextStyle(
                          color:(profileController.isLightMode==true)?
                              Colors.white:
                          Color.fromRGBO(0, 0, 0, 1),
                          //fontFamily: 'SpaceGrotesk',
                          fontSize: 20,
                          letterSpacing: 0,
                          fontWeight: FontWeight.bold,
                        ),),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(14, 0,0, 0),
                        child: Text(profileController.emailuser.value??'', style: TextStyle(
                          color:(profileController.isLightMode==true)?
                          Colors.white:
                          Color.fromRGBO(0, 0, 0, 0.6),
                          //fontFamily: 'SpaceGrotesk',
                          fontSize: 12,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w100,
                        ),),
                      ),

                    ],
                  ),

                ),
               /* SizedBox(height: 25,),
                Container(
                  width: MediaQuery.of(context).size.width*1,
                  height: MediaQuery.of(context).size.height*0.1,
                  color :(profileController.isLightMode==true)?
                  Color(0xF5F5F5F5):
                 Color.fromRGBO(28, 28, 30, 1),

                  child:  Row(

                    children: [
                      Expanded(
                        child: Container(

                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "0",
                                  style: TextStyle(fontSize: 15,
                                      color:(profileController.isLightMode==true)?
                                          Colors.black:
                                  Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                 Text(
                                  "Calls",
                                  style: TextStyle(fontSize: 15,
                                      color:(profileController.isLightMode==true)?
                                      Colors.black:
                                      Colors.white,fontFamily: "SpaceGrotesk"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1, // Divider width
                        height: MediaQuery.of(context).size.height*0.06,  // Divider height
                        color: (profileController.isLightMode==true)?
                      Colors.black:
                      Colors.white,

                      ),



                      Expanded(
                        child: Container(

                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                 Text(
                                      "0",
                                      style: TextStyle(
                                        color:(profileController.isLightMode==true)?
                                        Colors.black:
                                        Colors.white,
                                        fontSize: 17,
                                        letterSpacing: 0,
                                        fontWeight: FontWeight.bold,
                                      )
                                ),
                                Text(
                                  "Leads",
                                  style: TextStyle(fontSize: 15,
                                      color:(profileController.isLightMode==true)?
                                      Colors.black:
                                      Colors.white,fontFamily: "SpaceGrotesk"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      Container(
                        width: 1, // Divider width
                        height: MediaQuery.of(context).size.height*0.06,  // Divider height
                        color:(profileController.isLightMode==true)?
                        Colors.black:
                        Colors.white,// Divider color
                      ),
                      Expanded(
                        child: Container(

                          child:  Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "0",
                                  style: TextStyle(fontSize: 15,  color:(profileController.isLightMode==true)?
                                  Colors.black:
                                  Colors.white, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  "Bookings",
                                  style: TextStyle(fontSize: 15,  color:(profileController.isLightMode==true)?
                                  Colors.black:
                                  Colors.white,fontFamily: "SpaceGrotesk"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),

                ),*/

                SizedBox(height: height*0.04),
                InkWell(
                  onTap: ()
                  {
                    appController.selectedMenu.value=1;
                  },
                  child: Container(
                    width: width,
                    height: height*0.09,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:(profileController.isLightMode==false)?
                        Colors.white:
                        Colors.black
                      )
                    ),
                    child:   Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13,horizontal: 15),
                      child: Row(
                        children: [
                          Text('My Orders', textAlign: TextAlign.left, style: TextStyle(
                              color: (profileController.isLightMode==true)?
                              Color.fromRGBO(14, 10, 31, 1):
                                  Colors.white,
                              fontFamily: 'SpaceGrotesk',
                              fontSize: height*0.02,
                              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1
                          ),),
                          Spacer(),
                          Icon(Icons.chevron_right,size: height*0.03,color: (profileController.isLightMode==true)?
                            Colors.black:Colors.white
                            ,)
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height*0.013),
                Container(
                  width: width,
                  height: height*0.09,
                  decoration: BoxDecoration(
                      border: Border.all(
                          color:(profileController.isLightMode==false)?
                          Colors.white:
                          Colors.black
                      )
                  ),
                  child:
                  InkWell(
                    onTap: ()
                    {
                    //  authController.logout(context);
                      Get.to(()=>SettingsScreen());
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0,horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text('Settings', textAlign: TextAlign.left, style: TextStyle(
                              color: (profileController.isLightMode==true)?
                              Color.fromRGBO(14, 10, 31, 1):
                              Colors.white,
                              fontFamily: 'SpaceGrotesk',
                              fontSize: height*0.02,
                              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1
                          ),),
                          Spacer(),
                          Icon(Icons.chevron_right,size: height*0.03,color: (profileController.isLightMode==true)?
                          Colors.black:Colors.white)
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height*0.013),
              /*  InkWell(
                  onTap: ()
                  {

                  },
                  child: Container(
                    width: width,
                    height: height*0.09,
                    decoration: BoxDecoration(
                        border: Border.all(
                            color:(profileController.isLightMode==false)?
                            Colors.white:
                            Colors.black
                        )
                    ),
                    child:   Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0,horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            (profileController.isLightMode==true)?
                            'Switch to Dark Mode':
                            'Switch to Light Mode'
                            , textAlign: TextAlign.left, style: TextStyle(
                              color:  (profileController.isLightMode==true)?
                      Color.fromRGBO(14, 10, 31, 1):
                      Colors.white,
                              fontFamily: 'SpaceGrotesk',
                              fontSize: height*0.02,
                              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1
                          ),),
                          Spacer(),
                          Icon(Icons.chevron_right,size: height*0.03,color: (profileController.isLightMode==true)?
                          Colors.black:Colors.white)
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height*0.013),*/
                Container(
                  width: width,
                  height: height*0.09,
                  decoration: BoxDecoration(
                      border: Border.all(
                          color:(profileController.isLightMode==false)?
                          Colors.white:
                          Colors.black
                      )
                  ),
                  child:   InkWell(
                    onTap: ()
                    {
                      authController.logout(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0,horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text('Logout', textAlign: TextAlign.left, style: TextStyle(
                              color: (profileController.isLightMode==true)?
                              Color.fromRGBO(14, 10, 31, 1):
                              Colors.white,
                              fontFamily: 'SpaceGrotesk',
                              fontSize: height*0.02,
                              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1
                          ),),
                          Spacer(),
                          Icon(Icons.chevron_right,size: height*0.03,color: (profileController.isLightMode==true)?
                          Colors.black:Colors.white)
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 25,),
                Center(
                  child:
                  Obx(
                    ()=> Text('Version : ${profileController.version}', textAlign: TextAlign.left, style: TextStyle(
                        color: (profileController.isLightMode==true)?
                        Color.fromRGBO(14, 10, 31, 1):
                        Colors.white,
                        fontFamily: 'SpaceGrotesk',
                        fontSize: height*0.02,
                        letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1
                    ),),
                  ),
                ),




              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildProfileLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_outline,
              size: 100,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              "You are not logged in!",
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Please login or register to access your profile and settings.",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.to(() => SignUpScreen3Email(),
                      arguments: {"redirect": "profile"});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Register",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Get.to(() => LoginScreen3(),
                      arguments: {"redirect": "profile"});
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryGreen, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}