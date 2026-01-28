import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/services/fcm_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address_model.dart';
import 'homepage_controller.dart';
import 'myorders_controller.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';

class PaymentController extends GetxController {
  final myorderscontroller = Get.find<MyOrdersController>();
  final homecontroller = Get.find<HomePageController>();

  var addressList = <AddressModel>[].obs;
  final defaultAddress = Rxn<AddressModel>();
  var defaultAddressIndex = 0.obs;
  var paymentType = "Pay Online";

  final cartcontroller = Get.find<CartController>();
  double longitude = 0;
  double latitide = 0;
  String deliverydate = "";
  String deliverydatetime = "";
  String currentdate = "";
  String currenttime = "";
  String currentdatetime = "";
  var orderId = "".obs;
  Map<String, int> productsMap = {};
  String status = "";
  String substatus = "";
  RxDouble walletBalance = 0.0.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    //getCurrentLatitudeLongitude();
    _listenToWallet();
    printDefaultStatusData();
    initializeproducts();
    deliverydate = getDeliveryDate();
    deliverydatetime = getDeliveryDate() + "17:11:00Z";
    currentdatetime = getCurrentDateTime();
    getAddressesFromFirestore();
    getDefaultAddress();
  }

  void _listenToWallet() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    FirebaseFirestore.instance
        .collection('wallets')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        final balance = (data?['balance'] ?? 0).toDouble();
        walletBalance.value = balance;
      } else {
        walletBalance.value = 0.0;
      }
    });
  }

  /// ðŸ’³ Make Payment Through Wallet

  Future<void> printDefaultStatusData() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('T_Status')
          .where('default_key', isEqualTo: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        print('âŒ No document found with default_key == true');
        return;
      }

      final doc = querySnapshot.docs.first;
      final data = doc.data();

      // 3ï¸âƒ£ Extract values
      final label = data['value'];
      final orderReceived = data['groups']?['Order received'];
      final defaultValue = orderReceived?['default_value'];
      status = label;
      substatus = defaultValue;

      // print('âœ… Label: $label');
      //print('ðŸ“¦ Order Received default_value: $defaultValue');
    } catch (e) {
      print('âš ï¸ Error fetching T_status document: $e');
    }
  }

  Future<void> setDefaultAddress(int selectedIndex) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final uid = user.uid;
    final docRef = FirebaseFirestore.instance.collection('address').doc(uid);

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists || snapshot.data() == null) return;

      List<dynamic> existingAddresses =
          List.from(snapshot.data()!['addresses'] ?? []);

      // Update defaultaddress flags
      for (var i = 0; i < existingAddresses.length; i++) {
        existingAddresses[i]['defaultaddress'] = (i == selectedIndex);
      }

      // Save updated addresses back to Firestore
      await docRef
          .set({'addresses': existingAddresses}, SetOptions(merge: true));

      // Update local controller list to reflect the change immediately (optional but recommended)
      addressList.value = existingAddresses
          .map((item) => AddressModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("Error updating default address: $e");
    }
  }

  Future<void> getDefaultAddress() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        defaultAddress.value = null;
        defaultAddressIndex.value = -1;
        return;
      }
      final uid = user.uid;
      final docRef = FirebaseFirestore.instance.collection('address').doc(uid);
      final snapshot = await docRef.get();

      if (snapshot.exists &&
          snapshot.data() != null &&
          snapshot.data()!['addresses'] != null) {
        List<dynamic> addressList = snapshot.data()!['addresses'];

        // Find index of first address with defaultaddress == true
        int defaultIndex =
            addressList.indexWhere((e) => e['defaultaddress'] == true);

        if (defaultIndex != -1) {
          final defaultMap = addressList[defaultIndex];
          defaultAddress.value =
              AddressModel.fromMap(defaultMap as Map<String, dynamic>);
          defaultAddressIndex.value =
              defaultIndex; // Save the index in an observable or variable
        } else {
          defaultAddress.value = null;
          defaultAddressIndex.value = -1; // or -1
        }
      } else {
        defaultAddress.value = null;
        defaultAddressIndex.value = -1;
      }
    } catch (e) {
      print("Error fetching default address: $e");
      defaultAddress.value = null;
      defaultAddressIndex.value = -1;
    }
  }

  Future<void> getAddressesFromFirestore() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        addressList.clear();
        return;
      }
      final uid = user.uid;
      final docRef = FirebaseFirestore.instance.collection('address').doc(uid);
      final snapshot = await docRef.get();

      if (snapshot.exists &&
          snapshot.data() != null &&
          snapshot.data()!['addresses'] != null) {
        List<dynamic> addressData = snapshot.data()!['addresses'];

        // Convert each map to AddressModel
        addressList.value = addressData
            .map((item) => AddressModel.fromMap(item as Map<String, dynamic>))
            .toList();
      } else {
        addressList.clear();
      }
    } catch (e) {
      print("Error fetching addresses: $e");
    }
  }

  void initializeproducts() {
    for (var product in cartcontroller.cartItems) {
      String id = product['id'];
      int qty = product['count'];
      productsMap[id] = qty;
    }
  }

  /* Future<void> getCurrentLatitudeLongitude() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("Location services are disabled.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print("Location permission not granted.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      longitude = position.longitude;
      latitide = position.latitude;

      print("Coordinates: ${position.latitude}, ${position.longitude}");
    }
    catch (e) {
      print("Error fetching location/address: $e");
    }
  }*/

  String getDeliveryDate() {
    final now = DateTime.now();
    final deliveryDate = now.add(Duration(days: 3));
    final formattedDate = DateFormat('yyyy-MM-dd').format(deliveryDate);
    return '';
  }

  String getCurrentDateTime() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
  }

  Future<Map<String, dynamic>?> placeOrder(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    if (uid == null) return null;

    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = doc.data();
      final name = data?['name'] ?? '';
      final email = data?['email'] ?? '';

      if (defaultAddress.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please select a delivery address")),
        );
        return null;
      }

      // ðŸ”¹ STEP 1: Generate incremental order ID
      final orderId = await _generateNextOrderId();

      final currentdatetime = DateTime.now().toIso8601String();
      final address = defaultAddress.value!;

      final order = {
        'id': orderId,
        'is_subscription': false,
        'user_id': uid,
        "products_price": cartcontroller.finaltotalPrice.value -
            cartcontroller.ShippingFee.value -
            cartcontroller.platformFee.value,
        "other_charges":
            cartcontroller.platformFee.value + cartcontroller.ShippingFee.value,
        "total_price": cartcontroller.finaltotalPrice.value,
        "order_details_count": cartcontroller.cartItems.length,
        "location": {
          "latitude": latitide,
          "longitude": longitude,
        },
        "address": {
          "flat_no": address.houseNo,
          "name": address.name,
          "landmark": address.landmark,
          "appartment": address.street,
          "city": address.city,
          "state": address.state,
          "email": email,
          "pincode": address.pincode,
          "street": address.street,
          "house": address.houseNo,
          "phone": address.phone,
        },
        "delivery_type": "delivery",
        "created_at": currentdatetime,
        "updated_at": currentdatetime,
        "order_status": status == "" ? 'orderRecevied' : status,
        "subStatus": substatus == "" ? 'Order Recevied' : substatus,
        "deliveryman": null,
        "user": {
          "id": uid,
          "firstname": name,
          "lastname": null,
          "email": email,
          "active": null,
          "role": "user",
        },
        "payment_type": paymentType.toString()
      };

      final transactionData = {
        "id": orderId,
        "userid": uid,
        "status": "deducted",
        "price": cartcontroller.finaltotalPrice.value,
        "perform_time": currentdatetime,
        "status_description": "Transaction for Orderr #$orderId",
      };

    

      // ðŸ”¹ Step 2: Create main order
      await FirebaseFirestore.instance
          .collection('p_orders')
          .doc(orderId)
          .set(order);
      print('Order created successfully: $orderId');

      // ðŸ”¹ Step 3: Create transaction
      await FirebaseFirestore.instance
          .collection('p_transactions')
          .add(transactionData);

      // ðŸ”¹ Step 4: Get starting item number and reserve IDs
      int currentItemNum =
          await _getAndReserveOrderItemNumbers(cartcontroller.cartItems.length);
      List<Map<String, dynamic>> deliveryDatesArray = [];

      for (var product in cartcontroller.cartItems) {
        try {
          DateTime? deliveryDate;
          String? deliveryTimeStart;
          String? deliveryTimeEnd;

          final now = DateTime.now();
          final currentDay = now.weekday % 7;

          final deliverySnapshot = await FirebaseFirestore.instance
              .collection('delivery_schedules')
              .get();

          List<QueryDocumentSnapshot> todayDocs = deliverySnapshot.docs
              .where((doc) => (doc['order_day'] ?? -99) == currentDay)
              .where((doc) {
            final List productIds = doc['product_ids'] ?? [];
            return productIds.contains(product['id']);
          }).toList();

          if (todayDocs.isEmpty) {
            todayDocs = deliverySnapshot.docs
                .where((doc) => (doc['order_day'] ?? -99) == -1)
                .where((doc) {
              final List productIds = doc['product_ids'] ?? [];
              return productIds.contains(product['id']);
            }).toList();
          }

          bool isWithinTime(String start, String end) {
            final startParts = start.split(':');
            final endParts = end.split(':');
            final startTime = DateTime(
              now.year,
              now.month,
              now.day,
              int.parse(startParts[0]),
              int.parse(startParts[1]),
            );
            final endTime = DateTime(
              now.year,
              now.month,
              now.day,
              int.parse(endParts[0]),
              int.parse(endParts[1]),
            );
            return now.isAfter(startTime) && now.isBefore(endTime);
          }

          QueryDocumentSnapshot? activeDoc;
          for (var doc in todayDocs) {
            final data = doc.data() as Map<String, dynamic>;
            if (isWithinTime(data['order_start'], data['order_end'])) {
              activeDoc = doc;
              break;
            }
          }

          if (activeDoc != null) {
            final data = activeDoc.data() as Map<String, dynamic>;
            final offset = data['delivery_day_offset'] ?? 0;
            deliveryDate = now.add(Duration(days: offset));

            // ðŸŸ© NEW: Check for time range first, fallback to single time
            if (data.containsKey('delivery_time_start') &&
                data.containsKey('delivery_time_end') &&
                data['delivery_time_start'] != null &&
                data['delivery_time_end'] != null &&
                (data['delivery_time_start'] as String).isNotEmpty &&
                (data['delivery_time_end'] as String).isNotEmpty) {
              deliveryTimeStart = data['delivery_time_start'];
              deliveryTimeEnd = data['delivery_time_end'];
            } else {
              // Fallback to single delivery_time field
              final deliveryTime = data['delivery_time'] ?? "00:00";
              deliveryTimeStart = deliveryTime;
              deliveryTimeEnd = null; // No end time available
            }
          }

          // âœ… Generate next item ID locally
          final itemId = 'ITM$currentItemNum';
          currentItemNum++; // Increment for next iteration

          final itemData = {
            'order_id': orderId,
            'order_item_id': itemId,
            'product_id': product['id'],
            'status': 'active',
            'quantity': product['count'],
            'name': product['title'],
            'is_free': product['is_free'] ?? false,
            'free_offer_id': product['free_offer_id'] ?? '',
            'subtotal': product['count'] * product['price'],
            'updated_at': currentdatetime,
            'delivery_date': deliveryDate != null
                ? DateTime(
                        deliveryDate.year, deliveryDate.month, deliveryDate.day)
                    .millisecondsSinceEpoch
                : null,
            'delivery_time_start': deliveryTimeStart,
            'delivery_time_end': deliveryTimeEnd,
            'order_item_status': status == "" ? 'orderRecevied' : status,
            'order_item_substatus':
                substatus == "" ? 'Order Recevied' : substatus,
          };

          await FirebaseFirestore.instance
              .collection('p_order_items')
              .doc(itemId)
              .set(itemData);

          deliveryDatesArray.add({
            'order_item_id': itemId,
            'delivery_date': deliveryDate != null
                ? DateTime(
                        deliveryDate.year, deliveryDate.month, deliveryDate.day)
                    .millisecondsSinceEpoch
                : null,
            'delivery_time_start': deliveryTimeStart,
            'delivery_time_end': deliveryTimeEnd,
          });

          await updateProductStock(
            product['id'].toString(),
            product['count'],
            product['variant'],
          );
        } catch (e) {
          print('Error processing product ${product['id']}: $e');
        }
      }

      // âœ… Step 5: Update p_orders with all delivery dates
      if (deliveryDatesArray.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('p_orders')
            .doc(orderId)
            .update({'delivery_dates': deliveryDatesArray});
        print('âœ… Added delivery_dates to p_orders');
      }

      // ðŸ”¹ Step 6: Clear cart
      await FirebaseFirestore.instance.collection('cart').doc(uid).delete();
      cartcontroller.cartItems.clear();
      homecontroller.cartProductList.clear();
      cartcontroller.cartitemslength.value = 0;

      // ðŸ”¹ Step 7: Refresh orders & update stats
      myorderscontroller.fetchOrdersWithProductDetails();
      await updateAllStats(
        supabase: Supabase.instance.client,
        orderValue: cartcontroller.finaltotalPrice.value,
      );

      print('âœ… Order placed successfully with ID: $orderId');

      // ðŸ”¹ Step 8: send notification to the admin
      //   final adminfcmdoc = await FirebaseFirestore.instance
      //     .collection("packed_fcmtoken")
      //     .doc("singleton")
      //     .get();

      // String adminToken = adminfcmdoc.data()?["token"] ?? "";

      // // ðŸŸ§ PREPARE MESSAGE TEXT
      // String message = "$name  placed an order.";

      // // ðŸš€ CALL NOTIFICATION SERVICE
      // if (adminToken.isNotEmpty) {
      //   await FCMService.sendNotificationToAdmin(
      //     token: adminToken,
      //     orderId: orderId,
      //     message: message,
      //   );
      // }

      return order;
    } catch (e) {
      print('Error in placeOrder: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to place order. Please try again.")),
      );
      return null;
    }
  }

  /// âœ… Get last item number from actual collection and reserve batch
  Future<int> _getAndReserveOrderItemNumbers(int count) async {
    final itemsRef = FirebaseFirestore.instance.collection('p_order_items');

    try {
      // Get all document IDs starting with 'ITM'
      final snapshot = await itemsRef.get();

      int maxNumber = 1000000000; // Default starting number

      if (snapshot.docs.isNotEmpty) {
        // Find the highest ITM number from all documents
        for (var doc in snapshot.docs) {
          final docId = doc.id;
          if (docId.startsWith('ITM')) {
            final numStr = docId.replaceAll('ITM', '');
            final num = int.tryParse(numStr);
            if (num != null && num > maxNumber) {
              maxNumber = num;
            }
          }
        }
      }

      // Return the next number after the max found
      return maxNumber + 1;
    } catch (e) {
      print('Error getting order item numbers: $e');
      // Fallback: use timestamp-based ID
      return DateTime.now().millisecondsSinceEpoch % 1000000000 + 1000000000;
    }
  }

  Future<String> _generateNextOrderId() async {
    final ordersRef = FirebaseFirestore.instance.collection('p_orders');

    // Get latest order sorted by ID desc
    final querySnapshot =
        await ordersRef.orderBy('id', descending: true).limit(1).get();

    if (querySnapshot.docs.isEmpty) {
      // First order
      return 'ORD1000000001';
    } else {
      final lastId = querySnapshot.docs.first.id; // Example: ORD1000000001
      final lastNum = int.tryParse(lastId.replaceAll('ORD', '')) ?? 1000000000;
      final nextNum = lastNum + 1;
      return 'ORD$nextNum';
    }
  }

  Future<void> updateProductStock(
    String productId,
    int quantityToReduce,
    String variant,
  ) async {
    try {
      final productDoc = await FirebaseFirestore.instance
          .collection('T_products')
          .doc(productId)
          .get();

      if (!productDoc.exists) {
        print('Product $productId not found');
        return;
      }

      final data = productDoc.data();
      if (data == null) {
        print('Product $productId has no data');
        return;
      }

      final stocks = data['stocks'];
      if (stocks == null || stocks is! List || stocks.isEmpty) {
        print('Product $productId has no valid stocks array');
        return;
      }

      bool stockUpdated = false;
      final updatedStocks = List<dynamic>.from(stocks);

      for (int i = 0; i < stocks.length; i++) {
        final stock = stocks[i];
        if (stock is! Map<String, dynamic>) continue;

        final extras = stock['extras'];
        if (extras == null || extras is! List || extras.isEmpty) continue;

        final extraId = extras[0];
        if (extraId is! String) continue;

        final extraDoc = await FirebaseFirestore.instance
            .collection('T_extra_values')
            .doc(extraId)
            .get();

        if (!extraDoc.exists) continue;

        final extraData = extraDoc.data();
        if (extraData == null) continue;

        final extraValue = extraData['value'];
        if (extraValue is! String) continue;

        if (extraValue == variant) {
          final currentQuantity = stock['quantity'];
          if (currentQuantity is! int) continue;

          final newQuantity =
              (currentQuantity - quantityToReduce).clamp(0, currentQuantity);

          final updatedStock = Map<String, dynamic>.from(stock);
          updatedStock['quantity'] = newQuantity;
          updatedStocks[i] = updatedStock;

          // Update in T_products
          await FirebaseFirestore.instance
              .collection('T_products')
              .doc(productId)
              .update({'stocks': updatedStocks});

          // ðŸ”¹ Update in T_stocks
          final variantId = stock['id']; // <-- this is the key you mentioned
          if (variantId is String && variantId.isNotEmpty) {
            final stockDoc = await FirebaseFirestore.instance
                .collection('T_stocks')
                .doc(variantId)
                .get();

            if (stockDoc.exists) {
              final stockData = stockDoc.data();
              if (stockData != null && stockData['quantity'] is int) {
                final currentStockQty = stockData['quantity'];
                final newStockQty = (currentStockQty - quantityToReduce)
                    .clamp(0, currentStockQty);

                await FirebaseFirestore.instance
                    .collection('T_stocks')
                    .doc(variantId)
                    .update({'quantity': newStockQty});

                print(
                    'Also updated T_stocks doc $variantId: $currentStockQty -> $newStockQty');
              }
            }
          }

          print(
              'Stock updated for variant "$variant" in product $productId: $currentQuantity -> $newQuantity');
          stockUpdated = true;
          break;
        }
      }

      if (!stockUpdated) {
        print('No matching variant "$variant" found for product $productId');
      }
    } catch (e) {
      print('Error updating stock for product $productId: $e');
    }
  }

  Future<Map<String, dynamic>?> getOrderWithProducts(String orderId) async {
    // Get the specific order document by ID
    final orderDoc = await FirebaseFirestore.instance
        .collection('p_orders')
        .doc(orderId)
        .get();

    if (!orderDoc.exists) throw Exception("Order not found");

    final orderData = orderDoc.data();
    if (orderData == null) throw Exception("Order data is null");

    List<Map<String, dynamic>> productDetailsList = [];

    // Get all product items linked to this order
    final orderItemsSnapshot = await FirebaseFirestore.instance
        .collection('p_order_items')
        .where('order_id', isEqualTo: orderId)
        .get();

    for (final itemDoc in orderItemsSnapshot.docs) {
      final itemData = itemDoc.data();
      final productId = itemData['product_id'];
      final quantity = itemData['quantity'];
      final subtotal = itemData['subtotal'];

      // Fetch product info from T_products
      final productDoc = await FirebaseFirestore.instance
          .collection('T_products')
          .doc(productId)
          .get();

      if (productDoc.exists) {
        final productData = productDoc.data()!;
        productDetailsList.add({
          'productId': productId,
          'name': productData['title']['en'],
          'price': productData['price'],
          'img': productData['img'],
          'description': productData['description'],
          'quantity': quantity,
          'subtotal': subtotal,
        });
      }
    }

    // Combine order and product details
    final fullOrder = Map<String, dynamic>.from(orderData);
    fullOrder['productDetails'] = productDetailsList;

    return fullOrder;
  }

  Future<void> sendOtpToEmail({
    required String email,
    required String passcode,
    required String expiryTime,
  }) async {
    const serviceId = 'service_mrr60uw';
    const templateId = 'template_l4m49iq';
    const userId = '5UN9ESDPNXfA-WTmx'; // NOT secret key

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': userId,
        'template_params': {
          'email': email,
          'passcode': passcode,
          'time': expiryTime,
        }
      }),
    );

    if (response.statusCode == 200) {
      print('âœ… OTP Email Sent Successfully');
    } else {
      print('âŒ Failed to send OTP: ${response.body}');
    }
  }

  String generateOTP() {
    final random = Random();
    return (1000 + random.nextInt(9000)).toString(); // 1000 to 9999
  }

  DateTime getExpiryTime() {
    return DateTime.now().add(Duration(minutes: 5));
  }

  Future<void> storeOtp(String uid, String otp, DateTime expiryTime) async {
    final firestore = FirebaseFirestore.instance;

    await firestore.collection('otps').doc(uid).set({
      'otp': otp,
      'expiry': expiryTime,
      'createdAt': DateTime.now(),
    });
  }

  Future<bool> verifyOtp(String uid, String enteredOtp) async {
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('otps').doc(uid).get();

    if (!doc.exists) return false;

    final data = doc.data()!;
    final storedOtp = data['otp'];
    final expiry = DateTime.parse(data['expiry']);

    if (DateTime.now().isAfter(expiry)) {
      print('âŒ OTP expired');
      return false;
    }

    if (storedOtp != enteredOtp) {
      print('âŒ Incorrect OTP');
      return false;
    }

    print('âœ… OTP Verified!');
    return true;
  }

  Future<void> updateProductQuantities() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    for (String productId in productsMap.keys) {
      int orderedQty = productsMap[productId] ?? 0;

      DocumentReference productRef =
          firestore.collection('T_products').doc(productId);

      await firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(productRef);

        if (!snapshot.exists) {
          throw Exception("Product $productId does not exist!");
        }

        int currentQty = snapshot['max_qty'] ?? 0;
        int updatedQty = currentQty - orderedQty;

        if (updatedQty < 0) updatedQty = 0;

        transaction.update(productRef, {'max_qty': updatedQty});
      });
    }
  }

  Future<void> updateAllStats({
    required SupabaseClient supabase,
    required int orderValue,
  }) async {
    final now = DateTime.now();
    final dayKey = DateFormat('yyyy-MM-dd').format(now); // 2025-08-06
    final weekKey =
        '${now.year}-W${getIsoWeekNumber(now).toString().padLeft(2, '0')}'; // 2025-W32
    final monthKey = DateFormat('yyyy-MM').format(now); // 2025-08
    final yearKey = now.year; // 2025

    final dayOfMonth = now.day;
    final weekOfMonth = ((now.day - 1) / 7).ceil() + 1;
    final weekOfYear = getIsoWeekNumber(now);
    final monthOfYear = now.month;
    final orderedMonth = DateFormat('MMM').format(now); // Aug
    final createdAt = now.toUtc().toIso8601String(); // UTC ISO format

    // === 1. Update day_stats ===
    final existingDay = await supabase
        .from('day_stats')
        .select()
        .eq('day_key', dayKey)
        .maybeSingle();

    if (existingDay != null) {
      await supabase.from('day_stats').update({
        'orders_count': (existingDay['orders_count'] ?? 0) + 1,
        'orders_value':
            (double.tryParse(existingDay['orders_value'].toString()) ?? 0) +
                orderValue,
        'created_at': createdAt,
      }).eq('day_key', dayKey);
    } else {
      await supabase.from('day_stats').insert({
        'day_key': dayKey,
        'orders_count': 1,
        'orders_value': orderValue,
        'orders_cancelled': 0,
        'orders_returned_from_this_date': 0,
        'cancelled_value': 0,
        'created_at': createdAt,
        'day_of_month': dayOfMonth,
        'week_of_month': weekOfMonth,
        'week_of_year': weekOfYear,
        'month_of_year': monthOfYear,
        'ordered_month': orderedMonth,
        'cancelled_month': null,
      });
    }

    // === 2. Update week_stats ===
    final existingWeek = await supabase
        .from('week_stats')
        .select()
        .eq('week_key', weekKey)
        .maybeSingle();

    if (existingWeek != null) {
      await supabase.from('week_stats').update({
        'orders_count': (existingWeek['orders_count'] ?? 0) + 1,
        'orders_value':
            (double.tryParse(existingWeek['orders_value'].toString()) ?? 0) +
                orderValue,
        'created_at': createdAt,
      }).eq('week_key', weekKey);
    } else {
      await supabase.from('week_stats').insert({
        'week_key': weekKey,
        'week_no': weekOfYear,
        'year': yearKey,
        'orders_count': 1,
        'orders_value': orderValue,
        'orders_cancelled': 0,
        'orders_returned_from_this_date': 0,
        'cancelled_value': 0,
        'created_at': createdAt,
        'ordered_month': orderedMonth,
        'cancelled_month': null,
      });
    }

    // === 3. Update month_stats ===
    final existingMonth = await supabase
        .from('month_stats')
        .select()
        .eq('month_key', monthKey)
        .maybeSingle();

    if (existingMonth != null) {
      await supabase.from('month_stats').update({
        'orders_count': (existingMonth['orders_count'] ?? 0) + 1,
        'orders_value':
            (double.tryParse(existingMonth['orders_value'].toString()) ?? 0) +
                orderValue,
        'created_at': createdAt,
      }).eq('month_key', monthKey);
    } else {
      await supabase.from('month_stats').insert({
        'month_key': monthKey,
        'month_no': monthOfYear,
        'year': yearKey,
        'orders_count': 1,
        'orders_value': orderValue,
        'orders_cancelled': 0,
        'orders_returned_from_this_date': 0,
        'cancelled_value': 0,
        'created_at': createdAt,
        'ordered_month': orderedMonth,
        'cancelled_month': null,
      });
    }

    // === 4. Update year_stats ===
    final existingYear = await supabase
        .from('year_stats')
        .select()
        .eq('year', yearKey)
        .maybeSingle();

    if (existingYear != null) {
      await supabase.from('year_stats').update({
        'orders_count': (existingYear['orders_count'] ?? 0) + 1,
        'orders_value':
            (double.tryParse(existingYear['orders_value'].toString()) ?? 0) +
                orderValue,
        'created_at': createdAt,
      }).eq('year', yearKey);
    } else {
      await supabase.from('year_stats').insert({
        'year': yearKey,
        'orders_count': 1,
        'orders_value': orderValue,
        'orders_cancelled': 0,
        'orders_returned_from_this_date': 0,
        'cancelled_value': 0,
        'created_at': createdAt,
        'ordered_month': orderedMonth,
        'cancelled_month': null,
      });
    }
  }

  int getIsoWeekNumber(DateTime date) {
    final dayOfYear = int.parse(DateFormat("D").format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}
