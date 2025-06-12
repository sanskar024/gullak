import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class MyOrdersController extends GetxController
{

  RxList<Map<String, dynamic>> finalProductList = <Map<String, dynamic>>[].obs;
  var myorderslist=[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    //fetchOrderedProducts();
    fetchOrdersWithProductDetails();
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
        Map<String, dynamic> products = Map<String, dynamic>.from(order['products']);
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
              'img':productData['img'],
              'price':productData['price']
            });
          }
        }
      }

      // ✅ Example Output
      for (var item in orderedProductDetails) {
       print('Title: ${item['title']}, Quantity: ${item['quantity']}');
      }
      finalProductList.value=orderedProductDetails;

      // You can also store this in a `RxList` if showing in UI
      // RxList<Map<String, dynamic>> displayList = orderedProductDetails.obs;

    } catch (e) {
      print('Error fetching ordered products: $e');
    }
  }


  void fetchOrdersWithProductDetails() async {
    String uid = _auth.currentUser!.uid;

    DocumentSnapshot doc = await _firestore.collection('p_orders').doc(uid).get();

    if (!doc.exists) {
      print("No order document for user.");
      return;
    }

    List orders = doc['orders'];

    List<Map<String, dynamic>> tempOrders = [];

    for (var order in orders) {
      // Preserve original order structure
      Map<String, dynamic> productsMap = Map<String, dynamic>.from(order['products']);
      List<Map<String, dynamic>> productDetails = [];

      for (String productId in productsMap.keys) {
        int quantity = productsMap[productId];

        DocumentSnapshot productDoc =
        await _firestore.collection('T_products').doc(productId).get();

        if (productDoc.exists) {
          Map<String, dynamic> data = productDoc.data() as Map<String, dynamic>;

          productDetails.add({
            'productId': productId,
            'name': data['title']['en'],
            'img': data['img'],
            'price': data['price'],
            'quantity': quantity,
          });
        }
      }

      // Copy the full original order
      Map<String, dynamic> fullOrder = Map<String, dynamic>.from(order);

      // Add detailed product data in separate field
      fullOrder['productDetails'] = productDetails;


      tempOrders.add(fullOrder);
    }

    myorderslist.value = tempOrders;
    myorderslist.value=myorderslist.reversed.toList();

  }



}