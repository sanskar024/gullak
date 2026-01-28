import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/screens/login/login_screen3.dart';
import 'package:HSCustomerDemo/screens/addressing/otp_screen_signup.dart';
import 'package:HSCustomerDemo/utils/snackbar.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var isLoading = false.obs;
  var isOtpSent = false.obs;
  var verificationId = ''.obs;
  var nameUser = "";
  var mobileuser = "";
  var emailUser = "";
  var appontroller = Get.find<AppScreenController>();
  var cartcontroller = Get.find<CartController>();
  final emailError = RxnString();
  final passwordError = RxnString();
  // SIGNUP field errors
  final nameError = RxnString();
  final mobileError = RxnString();
  final signupEmailError = RxnString();
  final signupPasswordError = RxnString();
  final signupConfirmPasswordError = RxnString();

  /* Future<void> askLocationPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      print("Location permission granted.");

    } else {

      print("Location permission denied.");
    }
  }*/
  /* Future<void> sendOTP(String phoneNumber) async {
    isLoading.value = true;
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),

      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-login if instant verification works (Android)
        await _auth.signInWithCredential(credential);
        isLoading.value = false;
        Get.snackbar("Success", "Auto-verified");
        Get.offAll(() => HomeMenu());
      },

      verificationFailed: (FirebaseAuthException e) {
        isLoading.value = false;
        Get.snackbar("Error", e.message ?? "Verification failed");
      },

      codeSent: (String verId, int? resendToken) {
        verificationId.value = verId;
        isOtpSent.value = true;
        isLoading.value = false;

        // âœ… Navigate to OTP screen after code is sent
       // Get.to(() => OtpScreenSignup());

      },

      codeAutoRetrievalTimeout: (String verId) {
        verificationId.value = verId;
      },
    );
  }

  // Called from OtpScreen
  Future<void> verifyOTP(String smsCode) async {
    isLoading.value = true;

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: smsCode,
      );

      await _auth.signInWithCredential(credential);
      isLoading.value = false;

      await askLocationPermission();

      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (!userDoc.exists) {
          // First-time signup â†’ store user details
          await storeUserDetails(
            name: nameUser,
            email: emailUser,
            mobile: mobileuser,
          );
        }
      }

      Get.offAll(() => HomeMenu());
    } catch (e) {
      isLoading.value = false;
      snackBarMsg("Invalid OTP, Please try again");
    }
  }*/

  Future<bool> checkHaveUserDetails() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return false;

      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      final data = doc.data();
      if (doc.exists && data != null) {
        final name = data['name']?.toString() ?? '';
        final mobile = data['mobile']?.toString() ?? '';
        final email = data['email']?.toString() ?? '';

        if (name.isNotEmpty && mobile.isNotEmpty && email.isNotEmpty) {
          return true;
        }
      }
      return false;
    } catch (error) {
      snackBarMsg("Error checking user details: $error");
      return false;
    }
  }

  Future<void> login(String email, String password, BuildContext context,
      String redirect) async {
    // clear previous errors
    emailError.value = null;
    passwordError.value = null;

    if (!isValidEmail(email)) {
      emailError.value = "Enter a valid email address";
      return;
    }

    if (!isValidPassword(password)) {
      passwordError.value = "Password must be at least 6 characters";
      return;
    }

    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      await mergeGuestCartToFirestore();
      await cartcontroller.fetchCartItems();
      saveUserFCMToken();

      if (redirect == "cart") {
        appontroller.selectedMenu.value = 3;
      }
      Get.offAll(() => HomeMenu());
    } on FirebaseAuthException catch (e) {
      // generic auth error shown on both fields
      emailError.value = "Invalid email";
      passwordError.value = "Invalid Password";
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
    // clear previous
    nameError.value = null;
    mobileError.value = null;
    signupEmailError.value = null;
    signupPasswordError.value = null;
    signupConfirmPasswordError.value = null;

    if (name.trim().length < 5) {
      nameError.value = "Name must be at least 5 characters";
      return false;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
      mobileError.value = "Mobile number must be 10 digits";
      return false;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(email)) {
      signupEmailError.value = "Enter a valid email address";
      return false;
    }

    if (password.length < 6) {
      signupPasswordError.value = "Password must be at least 6 characters";
      return false;
    }

    if (password != confirmPassword) {
      signupConfirmPasswordError.value = "Passwords do not match";
      return false;
    }

    return true;
  }

  bool validate2({
    required BuildContext context,
    required String name,
    required String mobile,
    required String email,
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

    return true;
  }

  Future<void> storeUserDetails({
    required String name,
    required String email,
    required String mobile,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        print("User is null in storeUserDetails");
        throw "Error , now User found";
      }

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final token = await FirebaseMessaging.instance.getToken();

      // final token = await FirebaseMessaging.instance.getToken();

      //  final token = await FirebaseMessaging.instance.getToken();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'mobile': mobile,
        'createdAt': FieldValue.serverTimestamp(),
        'fcmToken': token.toString()
      });

      print("âœ… User details stored successfully.");
    } catch (e) {
      print("âŒ Error storing user details: $e");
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

  Future<void> signup(
      String email, String password, String name, String mobile) async {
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
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      // await  askLocationPermission();

      //  Get.snackbar("Success", "Signup Successful");
      await storeUserDetails(name: name, email: email, mobile: mobile);
      User? user = FirebaseAuth.instance.currentUser;
      //Get.offAll(()=>HomeMenu());

      //  if (user != null && !user.emailVerified) {
      //  await user.sendEmailVerification();
      //snackBarMsg("Verification email sent. Please check your inbox.");
      //}
      // Get.to(()=>VerifyEmailScreen());
      Get.offAll(() => HomeMenu());
    } on FirebaseAuthException catch (e) {
      snackBarMsg(e.message.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout(var context) async {
    appontroller.selectedMenu.value = 0;
    await _auth.signOut();
    //ScaffoldMessenger.of(context).showSnackBar(
    //  SnackBar(content: Text("Logged out successfully")),
    //);
    Get.offAll(() => LoginScreen3());
    //  Get.to(() => LoginScreen3());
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

  Future<void> signUpWithEmailAndPassword(String email, String password,
      String phoneNumber, String name, String redirect) async {
    try {
      isLoading.value = true;

      // Step 1: Create email account
      UserCredential emailUser = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print("âœ… Email account created: ${emailUser.user?.uid}");
      await storeUserDetails(name: name, email: email, mobile: phoneNumber);
      await mergeGuestCartToFirestore();
      await cartcontroller.fetchCartItems();

      //    bool allDetailsStored = await checkHaveUserDetails();
      // if (!allDetailsStored) {
      //     Get.to(MissingDetailsEntryPopup());
      // }

      if (redirect == "cart") {
        // Navigate to CartScreen after login
        appontroller.selectedMenu.value = 3;

        Get.offAll(() => HomeMenu());
      } else {
        Get.offAll(() => HomeMenu());
      }

      // Step 2: Send OTP for phone verification
      //  await sendOTP(phoneNumber, isLogin: false, emailUser: emailUser);
    }
    //catch (e) {
    //snackBarMsg("âŒ Error in email sign up: ${e.}");
    //print("âŒ Error in email sign up: $e");
    //}
    on FirebaseAuthException catch (e) {
      snackBarMsg("${e.message ?? ''}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> mergeGuestCartToFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return; // safety check

    final prefs = await SharedPreferences.getInstance();
    final guestCartData = prefs.getStringList('guest_cart') ?? [];

    if (guestCartData.isEmpty) return; // nothing to merge

    final cartRef = FirebaseFirestore.instance.collection('cart').doc(uid);

    try {
      // Convert JSON strings to Map
      final cartItems = guestCartData.map((e) => jsonDecode(e)).toList();

      // Add all items to Firestore
      await cartRef.set({
        'cart_items': FieldValue.arrayUnion(cartItems),
      }, SetOptions(merge: true));

      // Clear guest cart from SharedPreferences
      await prefs.remove('guest_cart');

      // Optional: update reactive variable for badge
      guestcartsize.value = 0;

      // Optional: fetch updated cart for UI
      // cartcontroller.fetchCartItems();

      print("Guest cart merged successfully!");
    } catch (e) {
      print("Error merging guest cart: $e");
    }
  }

// ==================== PHONE LOGIN ====================
  Future<void> loginWithPhone(String phoneNumber) async {
    try {
      isLoading.value = true;
      await sendOTP(phoneNumber, isLogin: true);
    } catch (e) {
      print("âŒ Error sending OTP for login: $e");
    } finally {
      isLoading.value = false;
    }
  }

// ==================== COMMON SEND OTP ====================
  Future<void> sendOTP(String phoneNumber,
      {required bool isLogin, UserCredential? emailUser}) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: "+91${phoneNumber}",
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        await handleVerification(credential, isLogin, emailUser);
      },
      verificationFailed: (FirebaseAuthException e) {
        print("âŒ Phone verification failed: ${e.message}");
        if (FirebaseAuth.instance.currentUser != null) {
          Get.offAll(() => HomeMenu());
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        print("ðŸ“© OTP sent to $phoneNumber");
        // Pass isLogin and emailUser to OTP screen
        Get.to(() => OtpScreenSignUp(
              verificationId: verificationId,
              isLogin: isLogin,
              emailUser: emailUser,
            ));
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        print("âŒ› Auto retrieval timeout");
      },
    );
  }

// ==================== VERIFY OTP ====================
  Future<void> verifyOTP(String verificationId, String smsCode, bool isLogin,
      UserCredential? emailUser) async {
    try {
      PhoneAuthCredential phoneCredential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      await handleVerification(phoneCredential, isLogin, emailUser);
    } catch (e) {
      print("âŒ Error verifying OTP: $e");
    }
  }

// ==================== HANDLE VERIFICATION ====================
  Future<void> handleVerification(PhoneAuthCredential phoneCredential,
      bool isLogin, UserCredential? emailUser) async {
    try {
      if (isLogin) {
        // LOGIN FLOW
        await _auth.signInWithCredential(phoneCredential);
        print("âœ… Logged in with phone");
      } else {
        // SIGN-UP FLOW: Link phone to email account
        User? currentUser = _auth.currentUser;
        if (currentUser != null) {
          await currentUser.linkWithCredential(phoneCredential);
          print("âœ… Phone linked to: ${currentUser.uid}");
        } else {
          print("âš  No user signed in to link");
        }
      }
      Get.offAll(() => HomeMenu());
    } catch (e) {
      print("âŒ Error in handleVerification: $e");
    }
  }
}
