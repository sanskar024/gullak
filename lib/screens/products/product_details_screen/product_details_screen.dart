import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'product_details.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Retrieve arguments passed via Get.to
    final item = Get.arguments;

    // Safety check
    if (item == null) {
      return const Scaffold(
        body: Center(child: Text("Product not found")),
      );
    }

    // Redirect to the new premium ProductDetails widget
    return ProductDetails(product: item);
  }
}
