import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class MyOrdersController extends GetxController
{

  RxList<Map<String, dynamic>> finalProductList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    fetchOrderedProducts();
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

}