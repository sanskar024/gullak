import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/payment_controller.dart';
import 'package:HSCustomerDemo/screens/payment/checkoutscreen.dart';

import '../models/address_model.dart';
import '../utils/snackbar.dart';
import 'homepage_controller.dart';

class AddressController extends GetxController {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController houseController = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController pincodeController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController landmarkController = TextEditingController();

  final paymentController = Get.find<PaymentController>();
  final homecontroller = Get.find<HomePageController>();

  var isChecked = false;
  String selectedAddressType = "House";

  final nameError = RxnString();
  final phoneError = RxnString();
  final streetError = RxnString();
  final houseError = RxnString();
  final pincodeError = RxnString();
  final stateError = RxnString();
  final cityError = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchAndPrintUserDetails();
  }

  Future<void> fillTextswithLoction() async {
    // homecontroller.getDetailedAddress();
    stateController.text = homecontroller.state2.value ?? "";
    pincodeController.text = homecontroller.pincode.value ?? "";
    cityController.text = homecontroller.city2.value ?? "";
    streetController.text = homecontroller.street2.value ?? "";
    houseController.text = homecontroller.house.value ?? "";
  }

  Future<Map<String, dynamic>?> getUserDetails() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final docSnapshot =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (docSnapshot.exists) {
        return docSnapshot.data(); // Returns Map<String, dynamic>
      } else {
        print("âš ï¸ User document does not exist.");
        return null;
      }
    } catch (e) {
      print("âŒ Error retrieving user details: $e");
      return null;
    }
  }

  void fetchAndPrintUserDetails() async {
    final userData = await getUserDetails();

    if (userData != null) {
      nameController.text = userData['name'] ?? "";
      phoneController.text = userData['mobile'] ?? "";
      print("ðŸ‘¤ Name: ${userData['name']}");
      print("ðŸ“§ Email: ${userData['email']}");
      print("ðŸ“± Mobile: ${userData['mobile']}");
    } else {
      print("âš ï¸ Failed to fetch user details.");
    }
  }

  Future<void> updateAddressAtIndex(int index) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      final snapshot = await docRef.get();

      if (snapshot.exists &&
          snapshot.data() != null &&
          snapshot.data()!['addresses'] != null) {
        List<dynamic> addresses = List.from(snapshot.data()!['addresses']);

        if (index < 0 || index >= addresses.length) {
          print("Invalid index");
          return;
        }

        // Determine if this should be the default address
        bool shouldBeDefault = isChecked || addresses.isEmpty;

        // If this is to be default, make others non-default
        if (shouldBeDefault) {
          for (var i = 0; i < addresses.length; i++) {
            addresses[i]['defaultaddress'] = false;
          }
        }
        // Build updated address Map from controllers
        Map<String, dynamic> updatedAddress = {
          'name': nameController.text,
          'phone': phoneController.text,
          'house': houseController.text,
          'street': streetController.text,
          'city': cityController.text,
          'pincode': pincodeController.text,
          'state': stateController.text,
          'landmark': landmarkController.text,
          'defaultaddress': shouldBeDefault
          // add other fields if any (like defaultaddress etc.)
        };

        // Update the address at given index
        addresses[index] = updatedAddress;

        // Update Firestore document
        await docRef.update({'addresses': addresses});

        snackBarMsg("Address updated successfully");
      } else {
        print("No addresses found");
      }
    } catch (e) {
      print("Error updating address: $e");
    }
  }

  Future<void> addAddressToFirestore(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      // Fetch existing addresses
      final snapshot = await docRef.get();
      List<dynamic> existingAddresses = [];

      if (snapshot.exists && snapshot.data()?['addresses'] != null) {
        existingAddresses = List.from(snapshot.data()!['addresses']);
      }

      // Determine if this should be the default address
      bool shouldBeDefault = isChecked || existingAddresses.isEmpty;

      // If this is to be default, make others non-default
      if (shouldBeDefault) {
        for (var i = 0; i < existingAddresses.length; i++) {
          existingAddresses[i]['defaultaddress'] = false;
        }
      }

      // Create new address object
      final address = AddressModel(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        houseNo: houseController.text.trim(),
        street: streetController.text.trim(),
        city: cityController.text.trim(),
        pincode: pincodeController.text.trim(),
        state: stateController.text.trim(),
        landmark: landmarkController.text.trim().isEmpty
            ? ""
            : landmarkController.text.trim(),
        addresstype: selectedAddressType.trim(),
        defaultaddress: shouldBeDefault,
      );

      // Add new address to the list
      existingAddresses.add(address.toMap());

      // Overwrite the Firestore array
      await docRef
          .set({'addresses': existingAddresses}, SetOptions(merge: true));

      snackBarMsg("Address Saved Successfully");

      await paymentController.getAddressesFromFirestore();
    } catch (e) {
      print("Error adding address: $e");
    }
  }

  Future<void> deleteAddressByIndex(int index) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // get document
    final doc =
        await FirebaseFirestore.instance.collection('address').doc(uid).get();

    List<dynamic> list = doc.data()?['addresses'] ?? [];

    // remove the item at that index
    list.removeAt(index);

    // update firestore
    await FirebaseFirestore.instance
        .collection('address')
        .doc(uid)
        .update({'addresses': list});
  }

  

}
