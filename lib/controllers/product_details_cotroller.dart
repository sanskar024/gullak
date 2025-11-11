

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/screens/home_menu.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_colors.dart';
import 'cart_controller.dart';

class ProductDetailsCotroller {
  final cartcontroller=Get.find<CartController>();



  Future<void> addToCart(
      Map<String, dynamic> item,
      BuildContext context, {
        String? variantOverride,
        int? variantprice,
      }) async
  {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    final cartItem = {
      'id': item['uuid'],
      'sku': item['sku'],
      'title': item['title']?['en'] ?? 'No Name',
      'price': variantprice ?? item['price'] ?? 0,
      'image': item['img'],
      'count': 1,
      'variant': variantOverride ?? item['default'] ?? '',
    };

    if (uid == null) {
      // 🔹 Guest user → save in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];

      cartData.add(jsonEncode(cartItem)); // store as JSON string
      await prefs.setStringList('guest_cart', cartData);
      guestcartsize.value += 1;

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
    } else {
      // 🔹 Logged in user → save in Firestore
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(uid);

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

       await cartcontroller.fetchCartItems();
        await cartcontroller.fetchFees();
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

    // ------------------ 🎁 Free Offer Logic ------------------
    try {
      print('🎁 [FREE OFFER] → Checking for free offers...');
      final now = DateTime.now().millisecondsSinceEpoch;

      final offerSnap = await FirebaseFirestore.instance
          .collection('P_FreeOffers')
          .where('active', isEqualTo: true)
          .get();

      print('📊 [FREE OFFER] Active offers found: ${offerSnap.docs.length}');

      for (final offer in offerSnap.docs) {
        final data = offer.data();
        final start = (data['start_date'] ?? 0) as num;
        final end = (data['end_date'] ?? 0) as num;
        final usedOrders = (data['used_orders'] ?? []) as List;
        final maxOrders = (data['max_orders'] ?? 0) as num;
        final targetType = (data['target_type'] ?? 'multiple') as String;

        print('🔍 [FREE OFFER] Checking offer ID: ${offer.id}');

        if (now < start || now > end) {
          print('⏰ [FREE OFFER] Offer not in valid date range');
          continue;
        }
        if (usedOrders.length >= maxOrders) {
          print('🚫 [FREE OFFER] Offer usage limit reached');
          continue;
        }

        bool isApplicable = false;

        if (targetType == 'all') {
          print('🌍 [FREE OFFER] Offer applies to ALL products.');
          isApplicable = true;
        } else if (targetType == 'multiple') {
          final targetProducts = (data['target_product_ids'] ?? []).cast<String>();
          if (targetProducts.contains(item['uuid'])) {
            print('🎯 [FREE OFFER] Product is in target list → offer applies.');
            isApplicable = true;
          } else {
            print('❌ [FREE OFFER] Product not eligible for this offer.');
          }
        } else if (targetType == 'single') {
          final targetProductId = data['target_product_id'];
          if (targetProductId == item['uuid']) {
            print('🎯 [FREE OFFER] Single target matched → odffer applies.');
            isApplicable = true;
          } else {
            print('❌ [FREE OFFER] Single target did not match → skipping.');
          }
        }


        if (!isApplicable) continue;

        print('🎉 [FREE OFFER] Offer applicable! Fetching free product...');

        final freeProductId = data['free_product_id'];
        final freeVariantId = data['free_variant_id'];
        final freeQuantity = data['free_quantity'] ?? 1;

        final freeProductSnap = await FirebaseFirestore.instance
            .collection('T_products')
            .doc(freeProductId)
            .get();

        if (!freeProductSnap.exists) {
          print('⚠️ [FREE OFFER] Free product not found: $freeProductId');
          continue;
        }

        final freeProduct = freeProductSnap.data()!;
        String freeTitle = freeProduct['title']?['en'] ?? 'Free Item';
        String freeImage = freeProduct['img'] ?? '';
        String freeVariantName = freeProduct['default'] ?? '';

        print('📦 [FREE OFFER] Free product fetched: $freeTitle');

        if (freeVariantId != null) {
          print('🧩 [FREE OFFER] Checking free variant: $freeVariantId');
          final variantSnap = await FirebaseFirestore.instance
              .collection('T_stocks')
              .doc(freeVariantId)
              .get();
          if (variantSnap.exists) {
            final vdata = variantSnap.data()!;
            freeVariantName = vdata['sku'] ?? freeVariantName;
            print('✅ [FREE OFFER] Free variant resolved: $freeVariantName');
          } else {
            print('⚠️ [FREE OFFER] Variant document missing for $freeVariantId');
          }
        }

        final freeItem = {
          'id': freeProductId,
          'title': freeTitle,
          'price': 0,
          'image': freeImage,
          'count': freeQuantity,
          'variant': freeVariantName,
          'free_offer_id': offer.id,
          'is_free': true,
        };

        print('🎁 [FREE OFFER] Prepared free item object: $freeItem');

        // ---------------- Add Free Item ----------------
        if (uid == null) {
          print('👤 [FREE OFFER] Guest user → Adding free item to SharedPreferences cart');
          final prefs = await SharedPreferences.getInstance();
          final cartData = prefs.getStringList('guest_cart') ?? [];
          List<Map<String, dynamic>> decodedCart =
          cartData.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();

          final index = decodedCart.indexWhere(
                  (p) => p['id'] == freeItem['id'] && p['is_free'] == true);

          if (index >= 0) {
            decodedCart[index]['count'] += freeQuantity;
            print('🟡 [FREE OFFER] Free item already exists → increased count to ${decodedCart[index]['count']}');
          } else {
            decodedCart.add(freeItem);
            guestcartsize.value += 1;
            print('🟢 [FREE OFFER] Added new free item to guest cart.');
          }

          await prefs.setStringList(
              'guest_cart', decodedCart.map((e) => jsonEncode(e)).toList());
          print('✅ [FREE OFFER] Guest cart updated successfully.');
        } else {
          print('👤 [FREE OFFER] Logged-in user → Adding free item to Firestore cart');
          final cartRef =
          FirebaseFirestore.instance.collection('cart').doc(uid);
          final cartSnap = await cartRef.get();
          List existing =
          (cartSnap.data()?['cart_items'] ?? []) as List<dynamic>;

          final index = existing.indexWhere(
                  (p) => p['id'] == freeItem['id'] && p['is_free'] == true);

          if (index >= 0) {
            existing[index]['count'] += freeQuantity;
            print('🟡 [FREE OFFER] Free item already exists → increased count to ${existing[index]['count']}');
          } else {
            existing.add(freeItem);
            print('🟢 [FREE OFFER] Added new free item to Firestore cart.');
          }

          await cartRef.set({'cart_items': existing}, SetOptions(merge: true));
          print('✅ [FREE OFFER] Firestore cart updated successfully.');
          cartcontroller.fetchCartItems();
          print('📲 [FREE OFFER] cartcontroller.fetchCartItems() called');
        }
      }

      print('🏁 [FREE OFFER] Offer loop finished.');
    } catch (e) {
      print('❌ [FREE OFFER] Exception: $e');
    }



  }










}