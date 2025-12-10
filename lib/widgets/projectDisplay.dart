import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/components/custom_modal_bottom_sheet.dart';
import 'package:cluckandegg/screens/subscription/daily_subscription.dart';
import 'package:cluckandegg/screens/products/add_to_cart_product_options.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/home/homepage.dart';
import 'package:cluckandegg/screens/products/product_details_screen/product_details.dart';
import 'package:cluckandegg/utils/app_colors.dart';

import '../controllers/cart_controller.dart';
import '../controllers/homepage_controller.dart';
import '../controllers/product_details_cotroller.dart';

class HorizontalProductList extends StatefulWidget {
  final List<dynamic> products;
  final double height;
  final double width;
  final void Function(dynamic product)? onProductTap;
  final dynamic homecontroller;
  final dynamic cartController;
  final dynamic controller;

  const HorizontalProductList({
    Key? key,
    required this.products,
    required this.height,
    required this.width,
    this.onProductTap,
    required this.homecontroller,
    this.cartController,
    this.controller,
  }) : super(key: key);

  @override
  State<HorizontalProductList> createState() => _HorizontalProductListState();
}

class _HorizontalProductListState extends State<HorizontalProductList> {
  late List<Map<String, dynamic>> displayProducts;

  @override
  void initState() {
    super.initState();
    _updateDisplayProducts();
  }

  @override
  void didUpdateWidget(covariant HorizontalProductList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 🔥 When category changes, update list
    if (oldWidget.products != widget.products) {
      _updateDisplayProducts();
    }
  }

  void _updateDisplayProducts() {
    displayProducts = [];
    for (var p in widget.products) {
      displayProducts.add(p);
      /*if (p['subscription_enabled'] == true) {
        final copy = Map<String, dynamic>.from(p);
        displayProducts.add(copy);
      }*/
    }
    setState(() {}); // ✅ Refresh UI with new data
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 10),
      itemCount: displayProducts.length,
      itemBuilder: (context, index) {
        final product = displayProducts[index];
        final isSubscription = product['subscription_enabled'] == true;
        print("Subscription Data : ${product['subscription_enabled']}");

        var product1 = product;
        product1['sku'] = (product['sku'] != null &&
                product['sku'].toString().isNotEmpty &&
                product['stocks'].length == 0)
            ? product['sku']
            : (product['stocks']?.isNotEmpty == true
                ? (product['stocks'][0]?['sku'] ?? '')
                : '');
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: ProductCard2(
            product: product1,
            index: index,
            issubscription: isSubscription,
          ),
        );
      },
    );
  }
}

class ProductCard2 extends StatefulWidget {
  final dynamic product;
  final int index;
  final bool issubscription;
  final String? source;

  const ProductCard2(
      {super.key,
      required this.product,
      required this.index,
      required this.issubscription,
      this.source});

  @override
  State<ProductCard2> createState() => _ProductCard2State();
}

class _ProductCard2State extends State<ProductCard2> {
  final homecontroller = Get.find<HomePageController>();

  final CartController cartcontroller = Get.find<CartController>();
  final ProductDetailsCotroller controller =
      Get.find<ProductDetailsCotroller>();

  bool checkIsOutOfStock(product) {
    final stocks = (product['stocks'] as List?) ?? [];
    final productPrice = widget.product['price'];

    // 🔍 Find the stock entry matching product['price']
    final matchingStock = stocks.firstWhere(
      (s) => (s as Map<String, dynamic>)['price'] == productPrice,
      orElse: () => {},
    );

    final isOutOfStock =
        matchingStock.isNotEmpty && (matchingStock['quantity'] ?? 0) == 0;

    return isOutOfStock;
  }

  String? deliveryMessage;

  @override
  Widget build(BuildContext context) {
    print(
        'Building ProductCard2 for ${widget.source == 'bottomSheet' ? widget.product : ''}=>${widget.product['price']}');
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;
    RxString productvariant = (widget.product['default'] ?? '').toString().obs;

    return InkWell(
      onTap: () {
        Get.to(() => ProductDetails(product: widget.product));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 4,
              offset: const Offset(0, 0),
            ),
          ],
          border: Border.all(
            color: const Color(0xFFF2F2F2),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              width: width * 0.24,
              height: height * 0.12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.hardEdge,
              child: CachedNetworkImage(
                imageUrl: widget.product['img'] ?? '',
                fit: BoxFit.contain, // ✅ shows full image without cropping
                errorWidget: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Product Info
            Expanded(
              child: SizedBox(
                height: height * 0.12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left Section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tag

                          // Product Name + Reviews
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.product['title']?['en'] ?? 'No name',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A),
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 0),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.38),
                                      offset: const Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '${widget.product['default'] ?? ''}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              // const SizedBox(height: 10),

                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  if (widget.product['strike_price'] != null &&
                                      widget.product['strike_price'] >
                                          widget.product['price'])
                                    Text(
                                      '₹${widget.product['strike_price']}',
                                      style: GoogleFonts.lexendDeca(
                                        fontSize: 12,
                                        color: Color(0xFF999999),
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  if (widget.product['strike_price'] != null &&
                                      widget.product['strike_price'] >
                                          widget.product['price'])
                                    const SizedBox(width: 4),
                                  Text(
                                    '₹${widget.product['price'] ?? ''}',
                                    style: GoogleFonts.lexendDeca(
                                      fontSize: 14,
                                      color: Color(0xFF1A1A1A),
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              Builder(
                                builder: (context) {
                                  if (checkIsOutOfStock(widget.product)) {
                                    return Text(
                                      "Out Of Stock",
                                      style: GoogleFonts.inter(
                                          fontSize: 11, color: Colors.red),
                                    );
                                  }

                                  // ✅ Stock available → show delivery info
                                  return StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('delivery_schedules')
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SizedBox.shrink();
                                      }
                                      if (!snapshot.hasData ||
                                          snapshot.data!.docs.isEmpty) {
                                        return const SizedBox.shrink();
                                      }

                                      final now = DateTime.now();
                                      final currentDay = now.weekday %
                                          7; // Sunday=0, Monday=1, ...

                                      // helper to format time like 08:00 AM
                                      String formatTime(String time) {
                                        final parts = time.split(':');
                                        int hour = int.parse(parts[0]);
                                        int minute = int.parse(parts[1]);
                                        final isPM = hour >= 12;
                                        final displayHour =
                                            (hour % 12 == 0) ? 12 : hour % 12;
                                        final displayMinute =
                                            minute.toString().padLeft(2, '0');
                                        final suffix = isPM ? "PM" : "AM";
                                        return "$displayHour:$displayMinute $suffix";
                                      }

                                      // helper to check if current time within range
                                      bool isWithinTime(
                                          String start, String end) {
                                        final startParts = start.split(':');
                                        final endParts = end.split(':');
                                        final startTime = DateTime(
                                            now.year,
                                            now.month,
                                            now.day,
                                            int.parse(startParts[0]),
                                            int.parse(startParts[1]));
                                        final endTime = DateTime(
                                            now.year,
                                            now.month,
                                            now.day,
                                            int.parse(endParts[0]),
                                            int.parse(endParts[1]));
                                        return now.isAfter(startTime) &&
                                            now.isBefore(endTime);
                                      }

                                      // filter by today’s day
                                      List<DocumentSnapshot> todayDocs =
                                          snapshot.data!.docs
                                              .where((doc) =>
                                                  (doc['order_day'] ?? -99) ==
                                                  currentDay)
                                              .where((doc) {
                                        final List productIds =
                                            doc['product_ids'] ?? [];
                                        return productIds
                                            .contains(widget.product['id']);
                                      }).toList();

                                      // fallback to Any Day (-1)
                                      if (todayDocs.isEmpty) {
                                        todayDocs = snapshot.data!.docs
                                            .where((doc) =>
                                                (doc['order_day'] ?? -99) == -1)
                                            .where((doc) {
                                          final List productIds =
                                              doc['product_ids'] ?? [];
                                          return productIds
                                              .contains(widget.product['id']);
                                        }).toList();
                                      }

                                      if (todayDocs.isEmpty) {
                                        return const SizedBox
                                            .shrink(); // no schedule
                                      }

                                      // pick active document based on current time range
                                      DocumentSnapshot? activeDoc;
                                      for (var doc in todayDocs) {
                                        final data =
                                            doc.data() as Map<String, dynamic>;
                                        if (isWithinTime(data['order_start'],
                                            data['order_end'])) {
                                          activeDoc = doc;
                                          break;
                                        }
                                      }

                                      if (activeDoc == null) {
                                        return const SizedBox
                                            .shrink(); // no active schedule
                                      }

                                      final data = activeDoc.data()
                                          as Map<String, dynamic>;
                                      final offset =
                                          data['delivery_day_offset'] ?? 0;

                                      // 🟩 NEW: handle delivery_time_start & delivery_time_end if present
                                      String formattedTime;
                                      if (data.containsKey(
                                              'delivery_time_start') &&
                                          data.containsKey(
                                              'delivery_time_end') &&
                                          data['delivery_time_start'] != null &&
                                          data['delivery_time_end'] != null &&
                                          (data['delivery_time_start']
                                                  as String)
                                              .isNotEmpty &&
                                          (data['delivery_time_end'] as String)
                                              .isNotEmpty) {
                                        formattedTime =
                                            "${formatTime(data['delivery_time_start'])} - ${formatTime(data['delivery_time_end'])}";
                                      } else {
                                        formattedTime = formatTime(
                                            data['delivery_time'] ?? "00:00");
                                      }

                                      final deliveryDate =
                                          now.add(Duration(days: offset));
                                      const monthNames = [
                                        "Jan",
                                        "Feb",
                                        "Mar",
                                        "Apr",
                                        "May",
                                        "Jun",
                                        "Jul",
                                        "Aug",
                                        "Sep",
                                        "Oct",
                                        "Nov",
                                        "Dec"
                                      ];
                                      const weekdayNames = [
                                        "Mon",
                                        "Tue",
                                        "Wed",
                                        "Thu",
                                        "Fri",
                                        "Sat",
                                        "Sun"
                                      ];
                                      final weekday = weekdayNames[
                                          deliveryDate.weekday - 1];
                                      final month =
                                          monthNames[deliveryDate.month - 1];

                                      if (offset == 0) {
                                        final deliveryParts =
                                            (data['delivery_time'] ?? "00:00")
                                                .split(':');
                                        final deliveryDateTime = DateTime(
                                          now.year,
                                          now.month,
                                          now.day,
                                          int.parse(deliveryParts[0]),
                                          int.parse(deliveryParts[1]),
                                        );

                                        final diff =
                                            deliveryDateTime.difference(now);
                                        if (diff.isNegative) {
                                          deliveryMessage = "Delivering soon";
                                        } else {
                                          final hours = diff.inHours;
                                          final minutes = diff.inMinutes % 60;
                                          deliveryMessage =
                                              "${hours}h ${minutes}m";
                                        }
                                      } else if (offset == 1) {
                                        deliveryMessage =
                                            "Tomorrow $formattedTime";
                                      } else {
                                        deliveryMessage =
                                            "${deliveryDate.day} $month, $weekday  $formattedTime";
                                      }

                                      return Text(
                                        deliveryMessage ?? "",
                                        style: const TextStyle(
                                          color:
                                              Color.fromARGB(255, 11, 104, 71),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Right Section
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Price + Strike Price

                        // Add button (with cart check)
                        if (!checkIsOutOfStock(widget.product))
                          Obx(() => homecontroller
                                  .isInCart(widget.product['sku'])
                              ? QuantitySelector2(
                                  widget.index,
                                  widget.product,
                                  widget.product['sku'],
                                  homecontroller
                                      .getQuantity(widget.product['sku']),
                                )
                              : InkWell(
                                  onTap: () {
                                    print(
                                        'Add to cart clicked ${widget.product['stocks'].length} ${widget.product}');
                                    if (widget.product['stocks'].length > 1 &&
                                        widget.source != 'bottomSheet') {
                                      customModalBottomSheet(
                                        context,
                                        isDismissible: true,
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.55,
                                        child: AddedToCartMessageScreen(
                                            product: widget.product,
                                            deliveryMessage: deliveryMessage),
                                      );
                                    } else {
                                      controller.addToCart(
                                          widget.product, context);
                                      homecontroller.getProductIdsFromCart();
                                    }
                                  },
                                  child: Container(
                                    width: 68,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryGreen,
                                          AppColors.primaryGreen,
                                        ],
                                        begin: Alignment.centerRight,
                                        end: Alignment.centerLeft,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'ADD',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                )),
                        SizedBox(
                          height: 6,
                        ),
                        if (widget.issubscription)
                          InkWell(
                              onTap: () {
                                if (widget.product['stocks'].length > 1 &&
                                    widget.source != 'bottomSheet') {
                                  customModalBottomSheet(
                                    context,
                                    isDismissible: true,
                                    height: MediaQuery.of(context).size.height *
                                        0.55,
                                    child: AddedToCartMessageScreen(
                                        product: widget.product,
                                        deliveryMessage: deliveryMessage),
                                  );
                                } else {
                                  final variant = widget.product['default'] ??
                                      widget.product['varient'];
                                  Get.to(() => DailySubscription(
                                        product: widget.product,
                                        type: "Daily".obs,
                                        productvariant:
                                            (variant).toString().obs,
                                        productprice: RxInt(
                                          widget.product['price'] is int
                                              ? widget.product['price']
                                              : int.tryParse(widget
                                                      .product['price']
                                                      .toString()) ??
                                                  0,
                                        ),
                                        productstrikedprice: RxInt(
                                          widget.product['strike_price'] is int
                                              ? widget.product['strike_price']
                                              : int.tryParse(widget
                                                      .product['strike_price']
                                                      .toString()) ??
                                                  0,
                                        ),
                                      ));
                                }
                              },
                              child: Container(
                                width: 68,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: AppColors.primaryGreen),
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.secondaryGreen,
                                      AppColors.secondaryGreen,
                                    ],
                                    begin: Alignment.centerRight,
                                    end: Alignment.centerLeft,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Subscribe',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors
                                        .primaryGreen, // or AppColors.primaryGreen for outlined style
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*return InkWell(
            onTap: () => Get.to(() => ProductDetails(product: product)),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 27,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image + Discount + Add
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            product['img'],
                            width: double.infinity,
                         ///   height: 120, // you can adjust or make dynamic
                            fit: BoxFit.contain, // shows the full image without cropping
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/refrigerator.png',
                              fit: BoxFit.contain,
                            //  height: 120,
                              width: double.infinity,
                            ),
                          ),
                        ),

                        // Discount Badge
                        if (product['discount_percent'] != null &&
                            product['discount_percent'] >= 1)
                          Positioned(
                            left: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              color: AppColors.primaryGreen,
                              child: Text(
                                "${(double.tryParse(product['discount_percent'].toString())?.floor() ?? 0)}%\nOFF",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.height * 0.012,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                        // ADD / Quantity
                        // ADD / Quantity
                        Positioned(
                          bottom: 0, // small inset from bottom
                          right: 0,  // small inset from right
                          child: Obx(() => widget.homecontroller.isInCart(product['id']) ?
                                QuantitySelector2(
                            index,
                            product,
                            widget.homecontroller.getQuantity(product['id']),
                          )
                              : InkWell(
                            onTap: () {
                              (isoutofstock)?
                                  snackBarMsg("Cannot Add Now"):
                              (isSubscription)?
                                  Get.to(()=>ProductDetails(product: product)):
                              widget.controller.addToCart(product, context);
                              widget.homecontroller.getProductIdsFromCart();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color:
                                (isSubscription)?
                                    Colors.red :
                                AppColors.primaryGreen,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                (isSubscription)?
                                    "Subscribe" :
                                "ADD",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.height * 0.014,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          ),
                        ),

                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Title
                  Text(
                    product['title']['en'] ?? 'NA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:GoogleFonts.lexendDeca(
                      color: const Color(0xFF333333) /* Black-80 */,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.20,
                    ),
                  ),
                  const SizedBox(height: 0),
                  Text(
                    '${product['default']}',
                    style: TextStyle(
                      color: const Color(0xFF7F7F7F) /* Black-50 */,
                      fontSize: 10,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.20,
                    ),
                  ),
                  const SizedBox(height: 3),

                  // Instead of directly showing StreamBuilder (delivery info), wrap with stock check

                  Builder(
                    builder: (context) {
                      final productPrice = product['price'];
                      final stocks = (product['stocks'] as List?) ?? [];

                      // 🔍 Find the stock entry matching product['price']
                      final matchingStock = stocks.firstWhere(
                            (s) => (s as Map<String, dynamic>)['price'] == productPrice,
                        orElse: () => {},
                      );

                      final isOutOfStock = matchingStock.isNotEmpty &&
                          (matchingStock['quantity'] ?? 0) == 0;
                      isoutofstock=isOutOfStock;

                     if (isOutOfStock)
                       {
                         return Text(
                           "Out Of Stock",
                           style: GoogleFonts.inter(
                             fontSize: 11,
                             color: Colors.red

                           ),
                         );
                      }



                      // ✅ Stock available → show delivery info
                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('delivery_schedules')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const SizedBox.shrink();
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          final now = DateTime.now();
                          final currentDay = now.weekday % 7; // Sunday=0, Monday=1, ...
                          String? deliveryMessage;

                          // helper to format time like 08:00 AM
                          String formatTime(String time) {
                            final parts = time.split(':');
                            int hour = int.parse(parts[0]);
                            int minute = int.parse(parts[1]);
                            final isPM = hour >= 12;
                            final displayHour = (hour % 12 == 0) ? 12 : hour % 12;
                            final displayMinute = minute.toString().padLeft(2, '0');
                            final suffix = isPM ? "PM" : "AM";
                            return "$displayHour:$displayMinute $suffix";
                          }

                          // helper to check if current time within range
                          bool isWithinTime(String start, String end) {
                            final startParts = start.split(':');
                            final endParts = end.split(':');
                            final startTime = DateTime(
                                now.year, now.month, now.day, int.parse(startParts[0]), int.parse(startParts[1]));
                            final endTime = DateTime(
                                now.year, now.month, now.day, int.parse(endParts[0]), int.parse(endParts[1]));
                            return now.isAfter(startTime) && now.isBefore(endTime);
                          }

                          // filter by today’s day
                          List<DocumentSnapshot> todayDocs = snapshot.data!.docs
                              .where((doc) => (doc['order_day'] ?? -99) == currentDay)
                              .where((doc) {
                            final List productIds = doc['product_ids'] ?? [];
                            return productIds.contains(product['id']);
                          }).toList();

                          // fallback to Any Day (-1)
                          if (todayDocs.isEmpty) {
                            todayDocs = snapshot.data!.docs
                                .where((doc) => (doc['order_day'] ?? -99) == -1)
                                .where((doc) {
                              final List productIds = doc['product_ids'] ?? [];
                              return productIds.contains(product['id']);
                            }).toList();
                          }

                          if (todayDocs.isEmpty) {
                            return const SizedBox.shrink(); // no schedule
                          }

                          // pick active document based on current time range
                          DocumentSnapshot? activeDoc;
                          for (var doc in todayDocs) {
                            final data = doc.data() as Map<String, dynamic>;
                            if (isWithinTime(data['order_start'], data['order_end'])) {
                              activeDoc = doc;
                              break;
                            }
                          }

                          if (activeDoc == null) {
                            return const SizedBox.shrink(); // no active schedule
                          }

                          final data = activeDoc.data() as Map<String, dynamic>;
                          final offset = data['delivery_day_offset'] ?? 0;
                          final deliveryTime = data['delivery_time'] ?? "00:00";
                          final formattedTime = formatTime(deliveryTime);

                          final deliveryDate = now.add(Duration(days: offset));
                          const monthNames = [
                            "Jan", "Feb", "Mar", "Apr", "May", "Jun",
                            "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
                          ];
                          const weekdayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
                          final weekday = weekdayNames[deliveryDate.weekday - 1];
                          final month = monthNames[deliveryDate.month - 1];

                          if (offset == 0) {
                            final deliveryParts = deliveryTime.split(':');
                            final deliveryDateTime = DateTime(
                              now.year,
                              now.month,
                              now.day,
                              int.parse(deliveryParts[0]),
                              int.parse(deliveryParts[1]),
                            );

                            final diff = deliveryDateTime.difference(now);
                            if (diff.isNegative) {
                              deliveryMessage = "Delivering soon";
                            } else {
                              final hours = diff.inHours;
                              final minutes = diff.inMinutes % 60;
                              deliveryMessage = "${hours}h ${minutes}m";
                            }
                          } else if (offset == 1) {
                            deliveryMessage = "Tomorrow $formattedTime";
                          } else {
                            deliveryMessage = "${deliveryDate.day} $month, $weekday  $formattedTime";
                          }

                          return Text(
                            deliveryMessage ?? "",
                            style: const TextStyle(
                              color: Color(0xFF0B9061),
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      );

                    },
                  ),




                  const SizedBox(height: 6),

                  // Price Row
                  Row(
                    children: [
                      Text(
                        "₹ ${product['price'] ?? ''}",
                        style: TextStyle(
                          fontSize: widget.height * 0.018,
                        //  fontFamily: 'Gilroy',
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF191919),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (product['strike_price'] != null &&
                          product['strike_price'] > product['price'])
                        Text(
                          "₹${product['strike_price']}",
                          style: TextStyle(
                            fontSize: widget.height * 0.015,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );*/
