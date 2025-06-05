import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hello_store/controllers/cart_controller.dart';
import 'package:intl/intl.dart';

import 'myorders_controller.dart';

class PaymentController extends GetxController
{

  final myorderscontroller=Get.find<MyOrdersController>();



  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getCurrentLatitudeLongitude();
    initializeproducts();
    deliverydate=getDeliveryDate();
    deliverydatetime=getDeliveryDate()+"17:11:00Z";
    currentdatetime=getCurrentDateTime();
  }



  final cartcontroller=Get.find<CartController>();
  double longitude=0;
  double latitide=0;
  String deliverydate="";
  String deliverydatetime="";
  String currentdate="";
  String currenttime="";
  String currentdatetime="";
  String orderid= DateTime.now().millisecondsSinceEpoch.toString();
  Map<String, int> productsMap = {};

  void initializeproducts()
  {

    for (var product in cartcontroller.cartItems) {
      String id = product['id'];
      int qty = product['count'];
      productsMap[id] = qty;
    }
  }




  Future<void> getCurrentLatitudeLongitude()
  async {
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
      longitude=position.longitude;
      latitide=position.latitude;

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

  Future<void> placeOrder(BuildContext context) async {
    final inst=FirebaseAuth.instance.currentUser;
    final uid = inst?.uid;
    final name=inst?.displayName;
    final email=inst?.email;

     orderid = DateTime.now().millisecondsSinceEpoch.toString(); // or use a UUID
    final order = {
      'id': orderid,
      'user_id': uid,
      "total_price": cartcontroller.finaltotalPrice.value+300,
      "origin_price": cartcontroller.finaltotalPrice.value,
      "order_details_count": cartcontroller.cartItems.length,
      "tax": 0,
      "commission_fee": 0,
      "status": "new",
      "location": {
        "latitude":latitide,
        "longitude": longitude
      },

      "address": {
        "floor": 3,
        "house": "2-103",
        "area": "LB Nagar",
        "city":"Hyderabad",
        "address" :" Instance of 'AddressInformation",
      },

      "delivery_type": "delivery",
      "delivery_fee": 6.95,
      "delivery_date": getDeliveryDate(),
      "delivery_time": "17:11",
      "delivery_date_time": deliverydatetime,
      "current": false,
      "split": 1,
      "paid_by_split": true,
      "otp": 4426,
      "created_at": currentdatetime,
      "updated_at": currentdatetime,
      "deliveryman": null,

      "shop": {
        "id": 501,
        "tax": null,
        "open": false,
        "visibility": null,
        "logo_img": "https://foodyman.s3.amazonaws.com/public/images/shops/logo/103-07638671-ccef-4822-806f-74a0a4985021.webp",
        "avg_rate": 1,
        "invite_link": "/shop/invitation//link",
        "products_count": 0,
        "translation": {
          "id": 52,
          "locale": "en",
          "title": "Noma Haus"
        },
        "locales": []
      },

      "currency": {
        "id": 2,
        "symbol": "₹",
        "title": "RUP",
        "rate": 1,
        "default": true,
        "position": "before",
        "active": true,
        "updated_at": currentdatetime
      },

      "user": {
        "id": uid,
        "firstname": name??"",
        "lastname": null,
        "empty_p": true,
        "email": email??"",
        "active": null,
        "role": "user"
      },


      "products":productsMap,

    };

    final transcationdata= {
      "id": orderid,
      "userid":uid,
      "payable_id": 1233,
      "price": cartcontroller.finaltotalPrice.value,
      "note": "1233",
      "perform_time": currentdatetime,
      "status": "progress",
      "status_description": "Transaction for Order #1233",
    };

    final orderRef = FirebaseFirestore.instance.collection('p_orders').doc(uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(orderRef);
     await FirebaseFirestore.instance.collection('p_transactions').add(transcationdata);

      if (snapshot.exists) {
        // If user already has some orders
        List<dynamic> existingOrders = snapshot.data()!['orders'] ?? [];
        existingOrders.add(order);
        print("Order created");
        transaction.update(orderRef, {'orders': existingOrders});
      } else {
        // First order
        transaction.set(orderRef, {'orders': [order]});
        print("Order created");
      }
      myorderscontroller.fetchOrderedProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        content: Text(
        'Order Placed',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Color.fromRGBO(11, 144, 97, 1),
      duration: Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      ),
        ));
      await FirebaseFirestore.instance.collection('cart').doc(uid).delete();
      cartcontroller.cartItems.clear();
    });
  }
}