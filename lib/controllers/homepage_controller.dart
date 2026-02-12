import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import 'package:get/get.dart';
import 'package:HSCustomerDemo/models/category_model.dart';
import 'package:HSCustomerDemo/models/product_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/snackbar.dart';

class HomePageController extends GetxController {
  var house = "".obs;
  var street2 = "".obs;
  var area2 = "".obs;
  var city2 = "".obs;
  var state2 = "".obs;
  var pincode = "".obs;
  var searchText = ''.obs;

  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  var productList = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> firstProductList = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> secondProductList = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> thirdProductList = <Map<String, dynamic>>[].obs;
  var selectedCategoryIndex = 0.obs;
  var userhascart = false.obs;
  RxList<Map<String, dynamic>> cartProductList = <Map<String, dynamic>>[].obs;
  var productsByCategory = <dynamic>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();

    fetchCategories();
    fetchProductsByCategoryHomePage();
    fetchProductsByCategory('57e5fe64-37f3-4308-b07e-0db129c161e6');
    getProductIdsFromCart();
    //getDetailedAddress();
  }

  bool isInCart(String productId) {
    print('product test is ${productId} ${cartProductList}');
    return cartProductList.any((item) => item['sku'] == productId);
  }

  // Future<void> getDetailedAddress() async {
  //       try {
  //     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //     if (!serviceEnabled) {
  //       print("Location services are disabled.");
  //       return;
  //     }

  //     LocationPermission permission = await Geolocator.checkPermission();
  //     if (permission == LocationPermission.denied ||
  //         permission == LocationPermission.deniedForever) {
  //             permission = await Geolocator.requestPermission();
  //   if (permission == LocationPermission.denied) {
  //     return
  //   }
  //       print("Location permission not granted.");
  //       return;
  //     }

  //   Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high);
  //   double lat = position.latitude;
  //   double lng = position.longitude;

  //   final apiKey = 'AIzaSyD7uO6L6we2bXx8zJgdUgXxHcKqwFvW-hE';
  //   final url =
  //       'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey';

  //   final response = await http.get(Uri.parse(url));
  //   final data = json.decode(response.body);
  //   print("API response: ${response.body}");

  //   if (data['status'] == 'OK') {
  //     var components = data['results'][0]['address_components'];

  //     String? houseNumber,
  //         street,
  //         area,
  //         city,
  //         state,
  //         country,
  //         postalCode;

  //     for (var component in components) {
  //       var types = component['types'] as List;

  //       if (types.contains('street_number')) {
  //         houseNumber = component['long_name'];
  //         house.value=houseNumber?? "";
  //       } else if (types.contains('route')) {
  //         street = component['long_name'];
  //         street2.value=street?? "";
  //       } else if (types.contains('sublocality_level_1')) {
  //         area = component['long_name'];
  //         area2.value=area??"";
  //       } else if (types.contains('locality')) {
  //         city = component['long_name'];
  //         city2.value=city??"";
  //       } else if (types.contains('administrative_area_level_1')) {
  //         state = component['long_name'];
  //         state2.value=state??"";
  //       } else if (types.contains('country')) {
  //         country = component['long_name'];
  //       } else if (types.contains('postal_code')) {
  //         postalCode = component['long_name'];
  //         pincode.value=postalCode??"";
  //       }
  //     }

  //     print('ðŸ  House/Flat No: $houseNumber');
  //     print('ðŸ›£ï¸ Street: $street');
  //     print('ðŸ“ Area: $area');
  //     print('ðŸ™ï¸ City: $city');
  //     print('ðŸŒ† State: $state');
  //     print('ðŸ“® Pincode: $postalCode');
  //     print('ðŸŒ Country: $country');
  //   } else {
  //     print('âŒ Failed to get address details ${response.body}');
  //   }

  //     print("Coordinates: ${position.latitude}, ${position.longitude}");
  //   }
  //   catch (e) {
  //     print("Error fetching location/address: $e");
  //   }
  // }

  /* Future<void> getDetailedAddress() async {
  try {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("âŒ Location services are disabled.");
      return;
    }

    // Check permissions
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("âŒ Location permission denied by user.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("ðŸš« Location permissions are permanently denied. "
          "Ask user to enable from Settings.");
      return;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    double lat = position.latitude;
    double lng = position.longitude;

    print("ðŸ“ Coordinates: $lat, $lng");

    // Call Google Geocoding API
    const apiKey = 'AIzaSyD7uO6L6we2bXx8zJgdUgXxHcKqwFvW-hE'; // put in secure storage / env
    final url =
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data['status'] == 'OK') {
      var components = data['results'][0]['address_components'];

      String? houseNumber, street, area, city, state, country, postalCode;

      for (var component in components) {
        var types = List<String>.from(component['types']);

        if (types.contains('street_number')) {
          houseNumber = component['long_name'];
          house.value = houseNumber ?? "";
        } else if (types.contains('route')) {
          street = component['long_name'];
          street2.value = street ?? "";
        } else if (types.contains('sublocality_level_1')) {
          area = component['long_name'];
          area2.value = area ?? "";
        } else if (types.contains('locality')) {
          city = component['long_name'];
          city2.value = city ?? "";
        } else if (types.contains('administrative_area_level_1')) {
          state = component['long_name'];
          state2.value = state ?? "";
        } else if (types.contains('country')) {
          country = component['long_name'];
        } else if (types.contains('postal_code')) {
          postalCode = component['long_name'];
          pincode.value = postalCode ?? "";
        }
      }

      print('ðŸ  House/Flat No: $houseNumber');
      print('ðŸ›£ï¸ Street: $street');
      print('ðŸ“ Area: $area');
      print('ðŸ™ï¸ City: $city');
      print('ðŸŒ† State: $state');
      print('ðŸ“® Pincode: $postalCode');
      print('ðŸŒ Country: $country');
    } else {
      print('âŒ Failed to get address: ${data['status']} - ${response.body}');
    }
  } catch (e) {
    print("âš ï¸ Error fetching location/address: $e");
  }
}*/

  Future<void> incrementCountForHome(String productId) async {
    var userId = FirebaseAuth.instance.currentUser?.uid;
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        int itemIndex =
            cartItems.indexWhere((item) => item['sku'] == productId);

        if (itemIndex != -1) {
          cartItems[itemIndex]['count'] =
              (cartItems[itemIndex]['count'] ?? 1) + 1;

          await cartRef.update({'cart_items': cartItems});
        } else {
          print("Product not found in cart_items");
        }
      }
    } catch (e) {
      print('Error incrementing count: $e');
    }
  }

  Future<void> decrementCountForHome(String productId) async {
    var userId = FirebaseAuth.instance.currentUser?.uid;
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        // Find the index of the product in the cart_items array
        int itemIndex =
            cartItems.indexWhere((item) => item['sku'] == productId);

        if (itemIndex != -1) {
          int currentQty = cartItems[itemIndex]['count'] ?? 1;

          if (currentQty > 1) {
            cartItems[itemIndex]['count'] = currentQty - 1;

            // Update the document with the new cart_items list
            await cartRef.update({'cart_items': cartItems});
          } else {
            print("Quantity is already 1. Not decrementing.");
          }
        } else {
          print("Product not found in cart_items");
        }
      }
    } catch (e) {
      print('Error decrementing count: $e');
    }
  }

  Future<void> deleteItemFromCartById(String productId) async {
    var userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(userId);
      final snapshot = await cartRef.get();

      if (snapshot.exists) {
        List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

        // Filter out the item where id matches the given productId
        cartItems.removeWhere((item) => item['sku'] == productId);

        await cartRef.update({'cart_items': cartItems});
        print("Item with ID $productId removed from cart.");
      }
    } catch (e) {
      print('Error deleting item from cart: $e');
    }
  }

  Future<void> getProductIdsFromCart() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      // ðŸ”¹ Guest user â†’ fetch from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];

      List<Map<String, dynamic>> products = cartData.map((item) {
        final decoded = jsonDecode(item);
        return {
          'id': decoded['id'].toString(),
          'sku': decoded['sku'].toString(),
          'count': decoded['count'] ?? 1,
        };
      }).toList();

      cartProductList.value = products;
      return;
    }

    // ðŸ”¹ Logged-in user â†’ fetch from Firestore
    DocumentSnapshot doc =
        await FirebaseFirestore.instance.collection('cart').doc(uid).get();

    if (!doc.exists) {
      cartProductList.value = [];
      return;
    }

    List<dynamic> cartItems = doc.get('cart_items');

    List<Map<String, dynamic>> products = cartItems.map((item) {
      return {
        'id': item['id'].toString(),
        'sku': item['sku'].toString(),
        'count': item['count'] ?? 1,
      };
    }).toList();

    cartProductList.value = products;
  }

  int getQuantity(String productId) {
    print('Getting quantity for skuiD: $productId');
    final match = cartProductList.firstWhere(
      (item) => item['sku'] == productId,
      orElse: () => {'count': 1},
    );
    return match['count'];
  }

  Stream<List<CategoryModel>> getCategoriesStream() {
    return FirebaseFirestore.instance.collection('p_category').snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromJson(doc.data()))
            .toList());
  }

  void fetchCategories() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('p_category').get();

      final items = querySnapshot.docs
          .map((doc) => CategoryModel.fromJson(doc.data()))
          .toList();
      //print(' Categoty Error fetching items: ${items[0]}');
      categoryList.value = items;
    } catch (e) {
      print(' Categoty Error fetching items: $e');
    }
  }

  Future<void> notifyClick(String productId) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final FirebaseAuth auth = FirebaseAuth.instance;

    final String uid = auth.currentUser!.uid;
    final int timestamp = DateTime.now().millisecondsSinceEpoch;

    final DocumentReference productDoc =
        firestore.collection('notify').doc(productId);

    try {
      await productDoc.set(
        {
          uid: timestamp,
        },
        SetOptions(merge: true),
      );

      snackBarMsg("You Will be notified");

      print("Notification entry saved for product: $productId by user: $uid");
    } catch (e) {
      print("Error updating notify collection: $e");
    }
  }

  void fetchProductsByCategoryHomePage() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('T_products').get();

      final allProducts = querySnapshot.docs.map((doc) => doc.data()).toList();

      print("Total products fetched: ${allProducts.length}");

      // Take only first 15 if more
      // final limitedProducts = allProducts.length > 15 ? allProducts.sublist(0, 15) : allProducts;
      final limitedProducts = allProducts;

      productList.value = limitedProducts;

      // Calculate split
      int total = limitedProducts.length;
      int first = (total / 3).ceil();
      int second = ((total - first) / 2).ceil();
      int third = total - first - second;

      // Assign to the lists
      firstProductList.value = limitedProducts.sublist(0, total);
      secondProductList.value = limitedProducts.sublist(first, first + second);
      thirdProductList.value = limitedProducts.sublist(first + second);

      print("First List: ${firstProductList.length} items");
      print("Second List: ${secondProductList.length} items");
      print("Third List: ${thirdProductList.length} items");
    } catch (e) {
      print('Product Error fetching items: $e');
    }
  }

  Stream<List<Map<String, dynamic>>> fetchProductsByCategory(
      String categoryId) {
    print('ðŸ” Fetching products for category_id: $categoryId');
    return FirebaseFirestore.instance
        .collection('T_products')
        .where('category_id', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
      print(
          'ðŸ“¦ Found ${snapshot.docs.length} products for category: $categoryId');
      final products = snapshot.docs.map((doc) => doc.data()).toList();
      if (products.isNotEmpty) {
        print('âœ… First product: ${products[0]['title']}');
      }
      return products;
    });
  }

  // New method: Fetch products filtered by BOTH theme and category
  Stream<List<Map<String, dynamic>>> fetchProductsByCategoryAndTheme(
      String categoryId, String theme) {
    print('ðŸ” Fetching products for category: $categoryId, theme: $theme');
    return FirebaseFirestore.instance
        .collection('T_products')
        .where('category_id', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
      final allProducts = snapshot.docs.map((doc) => doc.data()).toList();

      if (theme.toLowerCase() == 'all') return allProducts;

      // Robust local filtering
      final filtered = allProducts.where((p) {
        final pTheme = (p['theme'] ?? '').toString().toLowerCase();
        final pStoreType = (p['store_type'] ?? '').toString().toLowerCase();
        final target = theme.toLowerCase();

        return pTheme.contains(target) ||
            target.contains(pTheme) ||
            pStoreType.contains(target) ||
            target.contains(pStoreType);
      }).toList();

      return filtered;
    });
  }

  Stream<List<Map<String, dynamic>>> getAllProductsStream() {
    return FirebaseFirestore.instance
        .collection('T_products')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
