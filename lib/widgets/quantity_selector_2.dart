import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/cart_controller.dart';
import '../controllers/homepage_controller.dart';
import '../models/category_model.dart'; // import if needed, or remove if unused
import '../utils/app_colors.dart'; // Ensure this path is correct
import '../screens/home/home_menu.dart';

class QuantitySelector2 extends StatefulWidget {
  final int index;
  final dynamic item;
  final int count;
  final String sku;

  const QuantitySelector2(this.index, this.item, this.sku, this.count,
      {Key? key})
      : super(key: key);

  @override
  QuantitySelectorState2 createState() => QuantitySelectorState2();
}

class QuantitySelectorState2 extends State<QuantitySelector2> {
  int _quantity = 1;
  final homecontroller = Get.find<HomePageController>();
  final cartController = Get.find<CartController>();

  void _increment() => setState(() => _quantity++);
  void _decrement() =>
      setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1);

  @override
  Widget build(BuildContext context) {
    // print('ðŸ”µ Building QuantitySelector2 for item ${widget.item['id']}... product ${widget.sku} with count ${widget.count}');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        border: Border.all(color: AppColors.primaryGreen),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              if (widget.count >= 2) {
                _decrement();
                await _updateQuantity(widget.sku, -1);
              } else {
                _decrement();
                await _removeItem(widget.sku);
              }
              await cartController.fetchCartItems();
              await cartController.fetchFees();
              await cartController.fetchCartItems();
              await homecontroller.getProductIdsFromCart();
            },
            child: const Icon(Icons.remove, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            '${widget.count}',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () async {
              _increment();
              await _updateQuantity(widget.sku, 1);
              await cartController.fetchCartItems();
              await cartController.fetchFees();
              await cartController.fetchCartItems();
              await homecontroller.getProductIdsFromCart();
            },
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  /// ðŸ”¹ Helper: update quantity (+1 or -1)
  Future<void> _updateQuantity(String productId, int change) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      // Guest â†’ update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];
      List items = cartData.map((e) => jsonDecode(e)).toList();

      for (var item in items) {
        if (item['sku'] == productId) {
          item['count'] = (item['count'] ?? 1) + change;
          if (item['count'] < 1) item['count'] = 1;
        }
      }

      await prefs.setStringList(
          'guest_cart', items.map((e) => jsonEncode(e)).toList());
    } else {
      // Logged-in â†’ update Firestore
      if (change > 0) {
        await homecontroller.incrementCountForHome(productId);
      } else {
        await homecontroller.decrementCountForHome(productId);
      }
    }
  }

  /// ðŸ”¹ Helper: remove item completely
  Future<void> _removeItem(String productId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      // ðŸ§­ Guest â†’ remove from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];
      List items = cartData.map((e) => jsonDecode(e)).toList();

      print('ðŸŸ¡ Removing item (guest) => $productId');
      items.removeWhere((item) => item['sku'] == productId);
      guestcartsize.value -= 1;
      // If guestcartsize is global or in a controller, update it. For now leaving it.

      // âœ… Save updated cart
      await prefs.setStringList(
          'guest_cart', items.map((e) => jsonEncode(e)).toList());

      // ðŸ”  Now check for linked free products
      print(
          'ðŸ”  Checking for free offers after removing $productId (guest)...');
      await _removeLinkedFreeOffersGuest(items, prefs);
    } else {
      // ðŸ§­ Logged-in â†’ remove from Firestore
      print('ðŸŸ¡ Removing item (logged-in) => $productId');
      await homecontroller.deleteItemFromCartById(productId);

      // ðŸ”  Now check for linked free products in Firestore cart
      print(
          'ðŸ”  Checking for free offers after removing $productId (logged-in)...');
      await _removeLinkedFreeOffersFirestore(uid);
    }
  }

  /// ðŸ§© For guest carts (SharedPreferences)
  Future<void> _removeLinkedFreeOffersGuest(
      List currentItems, SharedPreferences prefs) async {
    try {
      for (var item in currentItems) {
        if (item['is_free'] == true && item['free_offer_id'] != null) {
          final offerId = item['free_offer_id'];
          print('ðŸŸ  Checking free item linked to offer $offerId (guest)...');

          final offerSnap = await FirebaseFirestore.instance
              .collection('P_FreeOffers')
              .doc(offerId)
              .get();

          if (!offerSnap.exists) continue;

          final offer = offerSnap.data()!;
          final targetType = offer['target_type'];
          final targetProducts =
              (offer['target_product_ids'] ?? []).cast<String>();

          bool shouldRemove = false;

          if (targetType == 'all') {
            shouldRemove = true;
          } else {
            // Remove if no main eligible product remains
            final stillHasMain = currentItems.any((ci) =>
                ci['is_free'] != true && targetProducts.contains(ci['uuid']));
            shouldRemove = !stillHasMain;
          }

          if (shouldRemove) {
            print('ðŸŸ¥ Removing free product (guest) for offer $offerId');
            currentItems.removeWhere((ci) =>
                ci['is_free'] == true && ci['free_offer_id'] == offerId);
            await prefs.setStringList(
                'guest_cart', currentItems.map((e) => jsonEncode(e)).toList());
          }
        }
      }
    } catch (e) {
      print('âš ï¸  Error while checking guest free offers: $e');
    }
  }

  /// ðŸ§© For logged-in Firestore carts
  Future<void> _removeLinkedFreeOffersFirestore(String uid) async {
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(uid);
      final snapshot = await cartRef.get();

      if (!snapshot.exists) return;
      List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

      // Step 1ï¸ âƒ£: Fetch all active free offers
      final offerSnap = await FirebaseFirestore.instance
          .collection('P_FreeOffers')
          .where('active', isEqualTo: true)
          .get();

      print('ðŸ“¦ Checking ${offerSnap.docs.length} active free offers...');

      for (var doc in offerSnap.docs) {
        final offer = doc.data();
        final offerId = offer['id'];
        final targetType = offer['target_type'];
        final targetProducts =
            (offer['target_product_ids'] ?? []).cast<String>();

        bool shouldRemove = false;

        if (targetType == 'all') {
          shouldRemove = true;
        } else {
          // Check if any eligible main product still remains
          final stillHasMain = cartItems.any((ci) =>
              ci['is_free'] != true && targetProducts.contains(ci['id']));
          shouldRemove = !stillHasMain;
        }

        if (shouldRemove) {
          print('ðŸŸ¥ Removing free product(s) linked to offer: $offerId');
          cartItems.removeWhere(
              (ci) => ci['is_free'] == true && ci['free_offer_id'] == offerId);
        }
      }

      // âœ… Update Firestore after all removals
      await cartRef.update({'cart_items': cartItems});
    } catch (e) {
      print(
          'âš ï¸  Error while checking Firestore free offers (array version): $e');
    }
  }
}
