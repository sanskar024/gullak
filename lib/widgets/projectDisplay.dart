import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/homepage.dart';
import 'package:cluckandegg/screens/product_details.dart';
import 'package:cluckandegg/screens/product_details_screen.dart';
import 'package:cluckandegg/utils/app_colors.dart';
import 'package:cluckandegg/utils/snackbar.dart';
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
    displayProducts = [];

    for (var p in widget.products) {
      displayProducts.add(p);
      if (p['subscription_enabled'] == true) {
        // duplicate entry with a marker
        final copy = Map<String, dynamic>.from(p);
        copy['__isSubscription'] = true;
        displayProducts.add(copy);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(), // ✅ no scroll
      padding: const EdgeInsets.all(8),
      itemCount: displayProducts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // ✅ 2 products per row
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72, // adjust card shape
      ),
      itemBuilder: (context, index) {
        bool isoutofstock=false;
        final product = displayProducts[index];
        final isSubscription = product['__isSubscription'] == true;

        return InkWell(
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
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Image.asset('assets/refrigerator.png',
                                  fit: BoxFit.cover),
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
                        child: Obx(() => widget.homecontroller.isInCart(product['id'])
                            ? QuantitySelector2(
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
                        )),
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
        );
      },
    );
  }
}
