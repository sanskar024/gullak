

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';

import '../utils/app_colors.dart';
import 'cart_controller.dart';

class ProductDetailsCotroller {
  final cartcontroller=Get.find<CartController>();
  void addToCart(
      Map<String, dynamic> item,
      BuildContext context, {
        String? variantOverride,
       int? variantprice, // ✅ added comma
      })async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final cartItem = {
      'id': item['uuid'],
      'title': item['title']?['en'] ?? 'No Name',
      'price': variantprice ??  item['price'] ?? 0,
      'image': item['img'],
      'count': 1,
      'variant': variantOverride ?? item['default'] ?? '',
    };

    final cartRef =
    FirebaseFirestore.instance.collection('cart').doc(uid);

    try {
      await cartRef.set({
        'cart_items': FieldValue.arrayUnion([cartItem])
      }, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Item added to cart',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primaryGreen,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );

      cartcontroller.fetchCartItems();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add to cart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }






}