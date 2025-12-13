import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class MyOrdersController extends GetxController {
  RxList<Map<String, dynamic>> finalProductList = <Map<String, dynamic>>[].obs;
  var myorderslist = [].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    //fetchOrderedProducts();
    fetchOrdersWithProductDetails();
  }

  void sortOrdersByDateDesc() {
    myorderslist.sort((a, b) {
      // Prefer updated_at; if missing, fall back to created_at
      final aDateString = a['updated_at'] ?? a['created_at'];
      final bDateString = b['updated_at'] ?? b['created_at'];

      // Parse to DateTime
      final aDate = DateTime.parse(aDateString);
      final bDate = DateTime.parse(bDateString);

      // Newest first
      return bDate.compareTo(aDate);
    });

    myorderslist.refresh(); // because it's RxList
  }

  Future<void> fetchOrderedProducts() async {
    finalProductList.clear();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final docSnapshot = await FirebaseFirestore.instance
          .collection('p_orders')
          .doc(uid)
          .get();

      final data = docSnapshot.data();
      if (data == null || data['orders'] == null) return;

      List orders = data['orders'];

      // Map to hold all productId -> quantity summed across all orders
      Map<String, int> allProductsMap = {};

      for (var order in orders) {
        Map<String, dynamic> products =
            Map<String, dynamic>.from(order['products']);
        products.forEach((productId, qty) {
          allProductsMap[productId] =
              (allProductsMap[productId] ?? 0) + (qty as num).toInt();
        });
      }

      // Fetch all product details from T_products
      List<Map<String, dynamic>> orderedProductDetails = [];

      for (String productId in allProductsMap.keys) {
        final productDoc = await FirebaseFirestore.instance
            .collection('T_products')
            .doc(productId)
            .get();

        if (productDoc.exists) {
          final productData = productDoc.data();

          if (productData != null) {
            orderedProductDetails.add({
              'title': productData['title'] ?? 'No Title',
              'quantity': allProductsMap[productId],
              'img': productData['img'],
              'price': productData['price']
            });
          }
        }
      }

      // ✅ Example Output
      for (var item in orderedProductDetails) {
        print('Title: ${item['title']}, Quantity: ${item['quantity']}');
      }
      finalProductList.value = orderedProductDetails;

      // You can also store this in a `RxList` if showing in UI
      // RxList<Map<String, dynamic>> displayList = orderedProductDetails.obs;
    } catch (e) {
      print('Error fetching ordered products: $e');
    }
  }

  void fetchOrdersWithProductDetails() async {
    final user = _auth.currentUser;

    // 🛑 Check if user is null
    if (user == null) {
      print("User not logged in. Skipping fetchOrdersWithProductDetails.");
      return;
    }

    String uid = user.uid;

    try {
      // Fetch all orders of the current user
      QuerySnapshot snapshot = await _firestore
          .collection('p_orders')
          .where('user_id', isEqualTo: uid)
          .get();

      if (snapshot.docs.isEmpty) {
        print("No orders found for user.");
        return;
      }

      List<Map<String, dynamic>> tempOrders = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> order = doc.data() as Map<String, dynamic>;
        String orderId = order['id'];

        // Fetch all items in p_order_items for this order
        QuerySnapshot itemsSnapshot = await _firestore
            .collection('p_order_items')
            .where('order_id', isEqualTo: orderId)
            .get();

        List<Map<String, dynamic>> productDetails = [];

        for (var itemDoc in itemsSnapshot.docs) {
          Map<String, dynamic> item = itemDoc.data() as Map<String, dynamic>;
          String productId = item['product_id'];
          int quantity = item['quantity'];
          double subtotal = (item['subtotal'] ?? 0).toDouble();

          // Fetch product info
          DocumentSnapshot productDoc =
              await _firestore.collection('T_products').doc(productId).get();

          if (productDoc.exists) {
            Map<String, dynamic> productData =
                productDoc.data() as Map<String, dynamic>;

            productDetails.add({
              'productId': productId,
              'name': productData['title']['en'],
              'img': productData['img'],
              'price': productData['price'],
              'quantity': quantity,
              'subtotal': subtotal,
            });
          }
        }

        // Add full order with its product details
        order['productDetails'] = productDetails;
        tempOrders.add(order);
      }

      myorderslist.value = tempOrders.reversed.toList();
    } catch (e) {
      print("Error while fetching orders: $e");
    }

    sortOrdersByDateDesc();
  }
}
