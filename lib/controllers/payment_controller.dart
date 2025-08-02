import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/cart_controller.dart';
import 'package:intl/intl.dart';

import '../models/address_model.dart';
import 'homepage_controller.dart';
import 'myorders_controller.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';

class PaymentController extends GetxController {

  final myorderscontroller = Get.find<MyOrdersController>();
  final homecontroller = Get.find<HomePageController>();

  var addressList = <AddressModel>[].obs;
  final defaultAddress = Rxn<AddressModel>();
  var defaultAddressIndex = 0.obs;


  final cartcontroller = Get.find<CartController>();
  double longitude = 0;
  double latitide = 0;
  String deliverydate = "";
  String deliverydatetime = "";
  String currentdate = "";
  String currenttime = "";
  String currentdatetime = "";
  var orderId = "".obs;
  Map<String, int> productsMap = {};


  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getCurrentLatitudeLongitude();
    initializeproducts();
    deliverydate = getDeliveryDate();
    deliverydatetime = getDeliveryDate() + "17:11:00Z";
    currentdatetime = getCurrentDateTime();
    getAddressesFromFirestore();
    getDefaultAddress();
  }


  Future<void> setDefaultAddress(int selectedIndex) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists || snapshot.data() == null) return;

      List<dynamic> existingAddresses = List.from(
          snapshot.data()!['addresses'] ?? []);

      // Update defaultaddress flags
      for (var i = 0; i < existingAddresses.length; i++) {
        existingAddresses[i]['defaultaddress'] = (i == selectedIndex);
      }

      // Save updated addresses back to Firestore
      await docRef.set({
        'addresses': existingAddresses
      }, SetOptions(merge: true));

      // Update local controller list to reflect the change immediately (optional but recommended)
      addressList.value = existingAddresses
          .map((item) => AddressModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("Error updating default address: $e");
    }
  }


  Future<void> getDefaultAddress() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      final snapshot = await docRef.get();

      if (snapshot.exists && snapshot.data() != null &&
          snapshot.data()!['addresses'] != null) {
        List<dynamic> addressList = snapshot.data()!['addresses'];

        // Find index of first address with defaultaddress == true
        int defaultIndex = addressList.indexWhere((e) =>
        e['defaultaddress'] == true);

        if (defaultIndex != -1) {
          final defaultMap = addressList[defaultIndex];
          defaultAddress.value =
              AddressModel.fromMap(defaultMap as Map<String, dynamic>);
          defaultAddressIndex.value =
              defaultIndex; // Save the index in an observable or variable
        } else {
          defaultAddress.value = null;
          defaultAddressIndex.value = -1; // or -1
        }
      } else {
        defaultAddress.value = null;
        defaultAddressIndex.value = -1;
      }
    } catch (e) {
      print("Error fetching default address: $e");
      defaultAddress.value = null;
      defaultAddressIndex.value = -1;
    }
  }


  Future<void> getAddressesFromFirestore() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      final snapshot = await docRef.get();

      if (snapshot.exists && snapshot.data() != null &&
          snapshot.data()!['addresses'] != null) {
        List<dynamic> addressData = snapshot.data()!['addresses'];

        // Convert each map to AddressModel
        addressList.value = addressData
            .map((item) => AddressModel.fromMap(item as Map<String, dynamic>))
            .toList();
      } else {
        addressList.clear();
      }
    } catch (e) {
      print("Error fetching addresses: $e");
    }
  }


  void initializeproducts() {
    for (var product in cartcontroller.cartItems) {
      String id = product['id'];
      int qty = product['count'];
      productsMap[id] = qty;
    }
  }


  Future<void> getCurrentLatitudeLongitude() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("Location services are disabled.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print("Location permission not granted.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      longitude = position.longitude;
      latitide = position.latitude;

      print("Coordinates: ${position.latitude}, ${position.longitude}");
    }
    catch (e) {
      print("Error fetching location/address: $e");
    }
  }

  String getDeliveryDate() {
    final now = DateTime.now();
    final deliveryDate = now.add(Duration(days: 3));
    final formattedDate = DateFormat('yyyy-MM-dd').format(deliveryDate);
    return formattedDate;
  }

  String getCurrentDateTime() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
  }



  Future<Map<String, dynamic>?> placeOrder(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    if (uid == null) return null;

    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();

    final name = data?['name'] ?? '';
    final email = data?['email'] ?? '';

    if (defaultAddress.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a delivery address")),
      );
      return null;
    }

    final address = defaultAddress.value!;
    final orderid = DateTime.now().millisecondsSinceEpoch.toString();
    orderId.value = orderid;

    final currentdatetime = DateTime.now().toIso8601String();

    final order = {
      'id': orderid,
      'user_id': uid,
      "total_price": cartcontroller.finaltotalPrice.value,
      "origin_price":cartcontroller.finaltotalPrice.value,
      "order_details_count": cartcontroller.cartItems.length,
      "tax": 0,
      "commission_fee": 10,
      "location": {
        "latitude": latitide,
        "longitude": longitude,
      },
      'order_status': 'Order received',
      'subStatus': 'Pending Confirmation',
      "address": {
        "house": address.houseNo,
        "name": address.name,
        "landmark": address.landmark,
        "street": address.street,
        "city": address.city,
        "state": address.state,
        "pincode": address.pincode,
        "phone": address.phone,
      },
      "delivery_type": "delivery",
      "delivery_date": getDeliveryDate(),
      "delivery_time": "17:11",
      "delivery_date_time": deliverydatetime,
      "created_at": currentdatetime,
      "updated_at": currentdatetime,
      "deliveryman": null,
      "shop": {
        "id": 501,
        "tax": null,
        "open": false,
        "visibility": null,
        "logo_img":
        "https://foodyman.s3.amazonaws.com/public/images/shops/logo/103-07638671-ccef-4822-806f-74a0a4985021.webp",
        "avg_rate": 1,
        "invite_link": "/shop/invitation//link",
        "translation": {
          "id": 52,
          "locale": "en",
          "title": "Noma Haus",
        },
        "locales": [],
      },
      "currency": {
        "id": 2,
        "symbol": "₹",
        "title": "RUP",
        "rate": 1,
        "default": true,
        "position": "before",
        "active": true,
        "updated_at": currentdatetime,
      },
      "user": {
        "id": uid,
        "firstname": name,
        "lastname": null,
        "email": email,
        "active": null,
        "role": "user",
      },
     // "payment_type": paymentType.toString()
    };

    final transactionData = {
      "id": orderid,
      "userid": uid,
      "payable_id": 1233,
      "price": cartcontroller.finaltotalPrice.value,
      "note": "1233",
      "perform_time": currentdatetime,
      "status": "progress",
      "status_description": "Transaction for Order #$orderid",
    };

    final orderRef = FirebaseFirestore.instance.collection('p_orders').doc(orderid);
    final transactionRef = FirebaseFirestore.instance.collection('p_transactions');
    final itemsCollection = FirebaseFirestore.instance.collection('p_order_items');
    final uuid = Uuid();

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      // Save order document
      transaction.set(orderRef, order);

      // Save transaction
      transaction.set(transactionRef.doc(), transactionData);

      // Save individual product items
      for (var product in cartcontroller.cartItems) {
        final itemId = uuid.v4();
        final itemData = {
          'order_id': orderid,
          'order_item_id': itemId,
          'product_id': product['id'],
          'status': 'active',
          'quantity': product['count'],
          'subtotal': product['count'] * product['price'],
          'updated_at': currentdatetime,
        };
        transaction.set(itemsCollection.doc(itemId), itemData);
      }

      // Clear cart and update UI
      await FirebaseFirestore.instance.collection('cart').doc(uid).delete();

      cartcontroller.cartItems.clear();
      homecontroller.cartProductList.clear();
      cartcontroller.cartitemslength.value = 0;

      myorderscontroller.fetchOrdersWithProductDetails();
    });

    return order;
  }


  Future<Map<String, dynamic>?> getOrderWithProducts(String orderId) async {
    // Get the specific order document by ID
    final orderDoc = await FirebaseFirestore.instance
        .collection('p_orders')
        .doc(orderId)
        .get();

    if (!orderDoc.exists) throw Exception("Order not found");

    final orderData = orderDoc.data();
    if (orderData == null) throw Exception("Order data is null");

    List<Map<String, dynamic>> productDetailsList = [];

    // Get all product items linked to this order
    final orderItemsSnapshot = await FirebaseFirestore.instance
        .collection('p_order_items')
        .where('order_id', isEqualTo: orderId)
        .get();

    for (final itemDoc in orderItemsSnapshot.docs) {
      final itemData = itemDoc.data();
      final productId = itemData['product_id'];
      final quantity = itemData['quantity'];
      final subtotal = itemData['subtotal'];

      // Fetch product info from T_products
      final productDoc = await FirebaseFirestore.instance
          .collection('T_products')
          .doc(productId)
          .get();

      if (productDoc.exists) {
        final productData = productDoc.data()!;
        productDetailsList.add({
          'productId': productId,
          'name': productData['title']['en'],
          'price': productData['price'],
          'img': productData['img'],
          'description': productData['description'],
          'quantity': quantity,
          'subtotal': subtotal,
        });
      }
    }

    // Combine order and product details
    final fullOrder = Map<String, dynamic>.from(orderData);
    fullOrder['productDetails'] = productDetailsList;

    return fullOrder;
  }


  Future<void> sendOtpToEmail({
    required String email,
    required String passcode,
    required String expiryTime,
  }) async {
    const serviceId = 'service_ku59cf9';
    const templateId = 'template_o1ophvj';
    const userId = 'w4fxK9l60f-gksKRG'; // NOT secret key

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': userId,
        'template_params': {
          'email': email,
          'passcode': passcode,
          'time': expiryTime,
        }
      }),
    );

    if (response.statusCode == 200) {
      print('✅ OTP Email Sent Successfully');
    } else {
      print('❌ Failed to send OTP: ${response.body}');
    }
  }
  String generateOTP() {
    final random = Random();
    return (1000 + random.nextInt(9000)).toString(); // 1000 to 9999
  }
  DateTime getExpiryTime() {
    return DateTime.now().add(Duration(minutes: 5));
  }

  Future<void> storeOtp(String uid, String otp, DateTime expiryTime) async {
    final firestore = FirebaseFirestore.instance;

    await firestore.collection('otps').doc(uid).collection('user_otps').add({
      'otp': otp,
      'expiry': expiryTime,
      'createdAt': DateTime.now(),
    });
  }
  Future<bool> verifyOtp(String uid, String enteredOtp) async {
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('otps').doc(uid).get();

    if (!doc.exists) return false;

    final data = doc.data()!;
    final storedOtp = data['otp'];
    final expiry = DateTime.parse(data['expiry']);

    if (DateTime.now().isAfter(expiry)) {
      print('❌ OTP expired');
      return false;
    }

    if (storedOtp != enteredOtp) {
      print('❌ Incorrect OTP');
      return false;
    }

    print('✅ OTP Verified!');
    return true;
  }
  Future<void> updateProductQuantities() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    for (String productId in productsMap.keys) {
      int orderedQty = productsMap[productId] ?? 0;

      DocumentReference productRef = firestore.collection('T_products').doc(productId);

      await firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(productRef);

        if (!snapshot.exists) {
          throw Exception("Product $productId does not exist!");
        }

        int currentQty = snapshot['max_qty'] ?? 0;
        int updatedQty = currentQty - orderedQty;

        if (updatedQty < 0) updatedQty = 0;

        transaction.update(productRef, {'max_qty': updatedQty});
      });
    }
  }


}