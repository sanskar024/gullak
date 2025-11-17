import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/utils/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class ProfileEditPopup extends StatefulWidget {
  final String profile, name, email, phone;
  const ProfileEditPopup({
    super.key,
    required this.profile,
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  State<ProfileEditPopup> createState() => _ProfileEditPopupState();
}

class _ProfileEditPopupState extends State<ProfileEditPopup> {
  TextEditingController nameCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();

  String? nameError;
  String? emailError;
  String? phoneError;

  @override
  void initState() {
    nameCtrl.text = widget.name;
    emailCtrl.text = widget.email;
    phoneCtrl.text = widget.phone;
    super.initState();
  }

  _validateFields(String name, String email, String phone) {
    setState(() {
      nameError = null;
      emailError = null;
      phoneError = null;
    });

    bool isValid = true;

    if (name.trim().length < 5) {
      nameError = "Name must be at least 5 characters";
      isValid = false;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(email)) {
      emailError = "Enter a valid email";
      isValid = false;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      phoneError = "Phone must be 10 digits";
      isValid = false;
    }

    return isValid;
  }

  _onSave(String name, String email, String phone) async {
    if(
      widget.name==name&&
      widget.email==email&&
      widget.phone==phone
    ){
      print("same");
      return;
    }

    if (!_validateFields(name, email, phone)) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "name": name,
      "email": email,
      "mobile": phone,
      "updatedAt": FieldValue.serverTimestamp(),
      "createdAt": FieldValue.serverTimestamp(), // won't overwrite
    }, SetOptions(merge: true));

    print("Detailes Updated successfully");
    return;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(20),
      content: SingleChildScrollView(
        child: Column(
          children: [

            CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey,
                // ignoring profile pic as requested
                child: SvgPicture.asset(widget.profile,
                    height: 45, width: 45),
              ),

            const SizedBox(height: 20),

            // Name
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: "Name",
                errorText: nameError,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 15),

            // Email
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Email",
                errorText: emailError,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 15),

            // Phone
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Phone Number",
                errorText: phoneError,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      nameCtrl.text = widget.name;
                      emailCtrl.text = widget.email;
                      phoneCtrl.text = widget.phone;
                      nameError = emailError = phoneError = null;
                    });
                  },
                  child: const Text("Reset"),
                ),

                ElevatedButton(
                  onPressed: () async {
                    await _onSave(
                      nameCtrl.text,
                      emailCtrl.text,
                      phoneCtrl.text,
                    );
                    if (nameError == null &&
                        emailError == null &&
                        phoneError == null) {
                      Get.back();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white),
                  child: const Text("Save"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
