import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  // Observing cart items as an RxList
  RxList<Map<String, dynamic>> cartItems = <Map<String, dynamic>>[].obs;


  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  RxInt totalPrice=0.obs;
  RxInt discount=300.obs;
  RxInt platformFee=0.obs;
  RxInt finaltotalPrice=0.obs;
  RxInt totalwithDiscount=0.obs;
  RxInt cartitemslength=0.obs;
  var isfirstCoupnApplied=false.obs;
  var issecondCouponApplied=false.obs;
  var firstcouponvalue=0.obs;
  var secondcouponvalue=0.obs;
  var totalcouponvalue=0.obs;




  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
   fetchCartItems();
  fetchFees();
  }

  Future<void> fetchFees() async {
    try {
      // Get all documents in the collection (assuming only one)
      final querySnapshot = await FirebaseFirestore.instance
          .collection('pricing_details')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();

        // Extract platform_fee details
        platformFee.value = (data['platform_fee']?['fee'] ?? 0) as int;
      //  platformStatus.value = (data['platform_fee']?['status'] ?? false) as bool;

        // Extract shipping_fee details
        //shippingFee.value = (data['shipping_fee']?['fee'] ?? 0) as int;
        //strikedFee.value = (data['shipping_fee']?['striked_fee'] ?? 0) as int;
      }
    } catch (e) {
      print("Error fetching pricing details: $e");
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
      cartitemslength.value=0;
    } catch (e) {
      print('Error deleting cart items: $e');
    }
  }

  Future<void> fetchCartItems() async {
    // ✅ Step 1: Get current user
    final user = FirebaseAuth.instance.currentUser;

    // ✅ Step 2: Check if user is null
    if (user == null) {
      print("User not logged in. Skipping fetchCartItems.");
      return;
    }

    final userId = user.uid;

    try {
      var cartRef = _firestore.collection('cart').doc(userId);
      var docSnapshot = await cartRef.get();

      if (docSnapshot.exists) {
        var cartData = docSnapshot.data()?['cart_items'] as List<dynamic>? ?? [];

        totalPrice.value = 0;

        cartItems.value = cartData.map((item) {
          int price = item['price'];
          int count = item['count'];
          String variant=item['variant']?? ' ';

          totalPrice.value += price * count;

          return {
            "image": item['image'],
            "title": item['title'],
            "id": item['id'],
            "price": price,
            "count": count,
            "variant":variant
          };
        }).toList();

        finaltotalPrice.value = totalPrice.value + platformFee.value;
        totalwithDiscount.value = finaltotalPrice.value + discount.value;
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
          cartItems[index]['count'] = currentCount -1;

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
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        if (index >= 0 && index < cartItems.length) {
          cartItems.removeAt(index);

          await cartRef.update({'cart_items': cartItems});
          print("Item removed from cart at index $index");

        } else {
          print("Invalid index");
        }
      }
    } catch (e) {
      print('Error deleting item from cart: $e');
    }
  }



}
