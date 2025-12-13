import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  // Observing cart items as an RxList
  RxList<Map<String, dynamic>> cartItems = <Map<String, dynamic>>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  RxInt totalPrice = 0.obs;
  RxInt discount = 300.obs;
  RxInt platformFee = 0.obs;
  RxInt ShippingFee = 0.obs;
  RxInt ShippingStrikedFee = 0.obs;
  RxInt finaltotalPrice = 0.obs;
  RxInt totalwithDiscount = 0.obs;
  RxInt cartitemslength = 0.obs;
  var isfirstCoupnApplied = false.obs;
  var issecondCouponApplied = false.obs;
  var firstcouponvalue = 0.obs;
  var secondcouponvalue = 0.obs;
  var totalcouponvalue = 0.obs;

  @override
  Future<void> onInit() async {
    // TODO: implement onInit
    super.onInit();
    await fetchCartItems();
    fetchFees();
  }

  Future<void> fetchFees() async {
    try {
      // ---- PLATFORM FEE LOGIC (unchanged) ----
      /* final querySnapshot = await FirebaseFirestore.instance
          .collection('pricing_details')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        platformFee.value = (data['platform_fee']?['fee'] ?? 0) as int;
      }*/
      platformFee.value = 0;

      // ---- SHIPPING FEE LOGIC (updated) ----
      final shippingSnapshot = await FirebaseFirestore.instance
          .collection('shipping_rules')
          .where('is_active', isEqualTo: true)
          .get();

      if (shippingSnapshot.docs.isNotEmpty) {
        int? matchedShippingFee;

        for (var doc in shippingSnapshot.docs) {
          final rule = doc.data();

          final double minPrice = (rule['min_price'] ?? 0).toDouble();
          final double maxPrice =
              (rule['max_price'] ?? double.infinity).toDouble();
          final bool isFree = rule['is_free_shipping'] ?? false;
          final int shippingCharge = (rule['shipping_charge'] ?? 0).toInt();

          // Check if finaltotalPrice falls in range
          if (finaltotalPrice.value >= minPrice &&
              finaltotalPrice.value <= maxPrice) {
            matchedShippingFee = isFree ? 0 : shippingCharge;
            break;
          }
        }

        if (matchedShippingFee != null) {
          ShippingFee.value = matchedShippingFee;
          ShippingStrikedFee.value =
              matchedShippingFee; // or custom logic if you have one
          print("Shipping fee : ${ShippingFee.value}");
        } else {
          // If no rule matched, make shipping free
          ShippingFee.value = 0;
          ShippingStrikedFee.value = 0;
        }
      } else {
        // No rules found → make shipping free
        ShippingFee.value = 0;
        ShippingStrikedFee.value = 0;
      }
    } catch (e) {
      print("Error fetching pricing details or shipping rules: $e");
      // fallback to free shipping on error
      ShippingFee.value = 0;
      ShippingStrikedFee.value = 0;
    }
  }

  Future<void> deleteAllCartItems() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        print('User is not logged in');
        return;
      }

      await FirebaseFirestore.instance.collection('cart').doc(uid).delete();
      print('Cart items deleted successfully for user $uid');
      cartitemslength.value = 0;
    } catch (e) {
      print('Error deleting cart items: $e');
    }
  }

  Future<void> fetchCartItems() async {
    // ✅ Step 1: Get current user
    final user = FirebaseAuth.instance.currentUser;

    // ✅ Step 2: Check if user is null
    if (user == null) {
      // print("User not logged in. Skipping fetchCartItems.");
      return;
    }

    final userId = user.uid;

    try {
      var cartRef = _firestore.collection('cart').doc(userId);
      var docSnapshot = await cartRef.get();

      if (docSnapshot.exists) {
        var cartData =
            docSnapshot.data()?['cart_items'] as List<dynamic>? ?? [];

        totalPrice.value = 0;

        cartItems.value = cartData.map((item) {
          int price = item['price'];
          int count = item['count'];

          String variant = item['variant'] ?? ' ';
          bool is_free = item['is_free'] ?? false;
          String free_offer_id = item['free_offer_id'] ?? '';

          totalPrice.value += price * count;

          return {
            "image": item['image'],
            "title": item['title'],
            "id": item['id'],
            "sku": item['sku'],
            "price": price,
            "count": count,
            "variant": variant,
            "is_free": is_free,
            "free_offer_id": free_offer_id,
          };
        }).toList();

        finaltotalPrice.value =
            totalPrice.value + platformFee.value + ShippingFee.value;
        cartitemslength.value = cartItems.length;
      } else {
        throw Exception("Cart data not found for user: $userId");
      }
    } catch (e) {
      print("Failed to fetch cart data: $e");
      // Optionally: show a toast or alert
    }
  }

  Future<void> incrementCount(int index) async {
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        if (cartItems.isNotEmpty) {
          int currentCount = cartItems[index]['count'] ?? 1;
          cartItems[index]['count'] = currentCount + 1;

          await cartRef.update({'cart_items': cartItems});
          print('Count incremented .');
        }
      }
    } catch (e) {
      print('Error incrementing count: $e');
    }
  }

  Future<void> decrementCount(int index) async {
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        if (cartItems.isNotEmpty) {
          int currentCount = cartItems[index]['count'] ?? 1;
          cartItems[index]['count'] = currentCount - 1;

          await cartRef.update({'cart_items': cartItems});
          print('Count incremented .');
        }
      }
    } catch (e) {
      print('Error incrementing count: $e');
    }
  }

  Future<void> deleteItemFromCartByIndex(int index) async {
    var userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()!['cart_items'] ?? [];

        if (index >= 0 && index < cartItems.length) {
          final removedItem = cartItems[index];
          cartItems.removeAt(index);

          await cartRef.update({'cart_items': cartItems});
          print("🟡 Item removed from cart at index $index, productId: ${removedItem['id']}");

          // 🔍 After removing the item, check for free offers
          print('🔍 Checking for linked free offers after removal (Firestore index mode)...');
          await _removeLinkedFreeOffersFirestoreByList(userId, cartItems, removedItem);

        } else {
          print("⚠️ Invalid index: $index");
        }
      }
    } catch (e) {
      print('❌ Error deleting item from cart: $e');
    }
  }

  /// 🧩 Removes free products linked to an offer if the main product is deleted
  Future<void> _removeLinkedFreeOffersFirestoreByList(String uid,
      List<dynamic> cartItems, Map<String, dynamic> removedItem) async {
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(uid);

      // Step 1️⃣: Fetch all active free offers
      final offerSnap = await FirebaseFirestore.instance
          .collection('P_FreeOffers')
          .where('active', isEqualTo: true)
          .get();

      print('📦 Checking ${offerSnap.docs.length} active free offers...');

      for (var doc in offerSnap.docs) {
        final offer = doc.data();
        final offerId = offer['id'];
        final targetType = offer['target_type'];
        final targetProducts =
            (offer['target_product_ids'] ?? []).cast<String>();

        bool shouldRemove = false;

        // Step 2️⃣: Check if removed product was linked to this offer
        if (targetType == 'all') {
          shouldRemove = true;
          print(
              '🟣 Offer "$offerId" is global (target_type=all), will remove free item.');
        } else if (targetProducts.contains(removedItem['id'])) {
          print(
              '🟢 Removed product ${removedItem['id']} is part of offer $offerId target list.');
          // Step 3️⃣: Check if any eligible main product still in cart
          final stillHasMain = cartItems.any((ci) =>
              ci['is_free'] != true && targetProducts.contains(ci['id']));
          shouldRemove = !stillHasMain;
        }

        if (shouldRemove) {
          // Step 4️⃣: Identify and remove linked free product(s)
          cartItems.removeWhere(
              (ci) => ci['is_free'] == true && ci['free_offer_id'] == offerId);

          await cartRef.update({'cart_items': cartItems});
          print('🟥 Removed free product(s) linked to offer: $offerId');
        }
      }
    } catch (e) {
      print('⚠️ Error removing linked free products (index version): $e');
    }
  }
}
