import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hello_store/screens/home_menu.dart';
import 'package:hello_store/screens/login_screen.dart';
import 'package:hello_store/screens/login_screen2.dart';
import 'package:hello_store/screens/verify_email_screen.dart';
import 'package:hello_store/utils/snackbar.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthController extends GetxController
{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var isLoading = false.obs;

  Future<void> askLocationPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      print("Location permission granted.");

    } else {

      print("Location permission denied.");
    }
  }

  Future<void> saveUserFCMToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await FirebaseMessaging.instance.getToken();

    if (token != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
      print("FCM token saved to Firestore for UID: ${user.uid}");
    } else {
      print("Failed to get FCM token");
    }
  }

  Future<void> login(String email, String password) async {
    if (!isValidEmail(email)) {
      snackBarMsg("Invalid Email ,Please enter a valid email address");
      return;
    }

    if (!isValidPassword(password)) {
      snackBarMsg("Weak Password ,Password must be at least 6 characters long");
      return;
    }

    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      await askLocationPermission();
      saveUserFCMToken();
      Get.offAll(()=>HomeMenu());
    } catch (e) {
      snackBarMsg("User not Found");
    } finally {
      isLoading.value = false;
    }
  }


  bool validate({
    required BuildContext context,
    required String name,
    required String mobile,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    // Name validation
    if (name.trim().length < 5) {
      snackBarMsg("Name must be at least 5 characters");
      return false;
    }

    // Mobile validation
    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
      snackBarMsg("Mobile number must be 10 digits");
      return false;
    }

    // Email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(email)) {
      snackBarMsg("Enter a valid email address");
      return false;
    }

    // Password validation
    if (password.length < 6) {
      snackBarMsg("Password must be at least 6 characters");

      return false;
    }

    // Confirm password validation
    if (password != confirmPassword) {
      snackBarMsg("Passwords do not match");
      return false;
    }
  return true;

  }

  Future<void> storeUserDetails({
    required String name,
    required String email,
    required String mobile,
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final token = await FirebaseMessaging.instance.getToken();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'mobile': mobile,
        'createdAt': FieldValue.serverTimestamp(),
        'fcmToken':token.toString()

      });

      print("✅ User details stored successfully.");
    } catch (e) {
      print("❌ Error storing user details: $e");
    }
  }


  Future<void> signup(String email, String password,String name, String mobile) async {
    if (!isValidEmail(email)) {
      snackBarMsg("Invalid Email ,Please enter a valid email address");
      return;
    }

    if (!isValidPassword(password)) {
      snackBarMsg("Weak Password ,Password must be at least 6 characters long");
      return;
    }

    try {
      isLoading.value = true;
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
     await  askLocationPermission();

    //  Get.snackbar("Success", "Signup Successful");
      storeUserDetails(name: name, email: email, mobile: mobile);
      User? user = FirebaseAuth.instance.currentUser;
      //Get.offAll(()=>HomeMenu());

     if (user != null && !user.emailVerified) {
        try {
          await user.sendEmailVerification();
          snackBarMsg("Verification email sent. Please check your inbox.");
          Get.offAll(()=>VerifyEmailScreen());
        } catch (e) {
          snackBarMsg("❌Failed to send verification email: ${e.toString()}");
        }
      }
     // Get.to(()=>VerifyEmailScreen());


    }  on FirebaseAuthException catch (e)  {
      snackBarMsg(e.message.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout(var context) async {
    await _auth.signOut();
    //ScaffoldMessenger.of(context).showSnackBar(
    //  SnackBar(content: Text("Logged out successfully")),
    //);
    Get.to(() => LoginScreen2());

  }



  void resetPassword(BuildContext context, String email) async {


    if (email.isEmpty) {
      snackBarMsg("Please enter your email");
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      snackBarMsg("Password reset email sent");
    } on FirebaseAuthException catch (e) {
      snackBarMsg(e.message ?? "Error sending reset email");
    }
  }


  bool isValidEmail(String email) {
    return GetUtils.isEmail(email);
  }

  bool isValidPassword(String password) {
    return password.length >= 6;
  }





}