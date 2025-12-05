import 'package:cluckandegg/screens/login_screen3.dart';
import 'package:cluckandegg/screens/signup_screen_email.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/controllers/cart_controller.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/controllers/payment_controller.dart';
import 'package:cluckandegg/screens/CheckOutScreen.dart';
import 'package:cluckandegg/screens/coupon_screen.dart';
import 'package:cluckandegg/screens/homepage.dart';
import 'package:cluckandegg/utils/snackbar.dart';
import '../models/cart_item.dart';
import '../utils/app_colors.dart';
import 'address_screen.dart';
import 'home_menu.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';

final CartController controller = Get.put<CartController>(CartController());

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController controller = Get.find<CartController>();
  final appcontroller = Get.find<AppScreenController>();

  void _handleRemove(CartItem item) {
    // Handle remove logic
  }

  void _handleMoveToCart(CartItem item) {
    // Handle move to cart logic
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    controller.fetchCartItems();
    controller.fetchFees();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false, // blocks the back button
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          appcontroller.selectedMenu.value = 0;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Cart',
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontSize: 19,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.w500,
                    height: 1),
              ),
              /* Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SvgPicture.asset("assets/images/home/search.svg",color: Colors.black,height: 23,),
              )*/
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0), // height of the divider
            child: Divider(
              color: Colors.black.withOpacity(0.2),
              thickness: 0.7,
            ),
          ),
        ),
        body: user == null
            ? _buildLoginPrompt(
                context) // 🔹 Guest → show login/register prompt
            : Obx(
                () => SafeArea(
                  child: (controller.cartItems.isEmpty)
                      ? Center(
                          child: Container(
                              child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset("assets/images/emptycart.svg"),
                              Text(
                                "Your Cart is empty",
                                style: TextStyle(
                                    fontSize: screenHeight * 0.022,
                                    fontWeight: FontWeight.w800),
                              ),
                              SizedBox(
                                height: screenHeight * 0.005,
                              ),
                              Text(
                                "Add items to get started",
                                style: TextStyle(
                                    fontSize: screenHeight * 0.017,
                                    fontWeight: FontWeight.w300),
                              ),
                              SizedBox(
                                height: screenHeight * 0.02,
                              ),
                              InkWell(
                                onTap: () {
                                  appcontroller.selectedMenu.value = 0;
                                },
                                child: Container(
                                  width: screenWidth * 0.6,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 0, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF0B9061),
                                    borderRadius: BorderRadius.circular(
                                        8), // Rounded corners
                                  ),
                                  child: Center(
                                    child: const Text(
                                      "Discover Products",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          )),
                        )
                      : Column(
                          children: [
                            // Scrollable part: Cart items + Price summary
                            Expanded(
                              child: Obx(() => SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        (controller.cartItems.length >= 2)
                                            ? _buildExpectedDelivery(
                                                screenHeight,
                                                screenWidth,
                                                context)
                                            : SizedBox.shrink(),
                                        _buildcartItemsText(
                                            screenHeight, screenWidth, context),
                                        ...List.generate(
                                            controller.cartItems.length,
                                            (index) {
                                          var item =
                                              controller.cartItems[index];
                                          return ProductCard(
                                              item: item, index: index);
                                        }),
                                        SizedBox(height: 16),
                                        // _Coupon2(screenHeight,screenWidth),
                                        //SizedBox(height: 16),
                                        //  _CouponSection(),
                                        PriceSummary(),
                                        SizedBox(
                                            height: 16), // optional for spacing
                                      ],
                                    ),
                                  )),
                            ),

                            // Fixed bottom button with some padding
                            Container(
                              // margin: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
                              decoration: BoxDecoration(
                                color: Colors.white, // or match your background
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset:
                                        const Offset(0, -4), // shadow upwards
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: ProceedToBuySection(),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              "Your cart is empty!",
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Please login or register to view your cart and continue shopping.",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.to(() => SignUpScreen3Email(),
                      arguments: {"redirect": "cart"});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Register",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Get.to(() => LoginScreen3(), arguments: {"redirect": "cart"});
                },
                style: OutlinedButton.styleFrom(
                  side:
                      const BorderSide(color: AppColors.primaryGreen, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildcartItemsText(height, width, context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 5),
      child: Text("Cart Items  (${controller.cartItems.length})",
          style: TextStyle(
              color: Color.fromRGBO(76, 76, 76, 1),
              // fontFamily: 'regular',
              fontSize: 14,
              letterSpacing:
                  0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.w600,
              height: 1.4)),
    );
  }

  Widget _buildExpectedDelivery(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 9, 0, 15),
      child: Container(
        height: height * 0.07,
        width: width * 0.93,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Color(0xFFE7F9ED),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: SvgPicture.asset("assets/images/vehicle.svg"),
            ),
            SizedBox(
              width: width * 0.04,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      'Expected',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(76, 76, 76, 1),
                          // fontFamily: 'regular',
                          fontSize: height * 0.017,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                    Text(
                      '  multiple delivery ',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color(0XFF2E7D32),
                          fontFamily: 'semibold',
                          fontSize: 13,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                    Text(
                      ' on this order',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(76, 76, 76, 1),
                          fontFamily: 'regular',
                          fontSize: 13,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                  ],
                ),
                Text(
                  'your items will be delivered from differnt stores',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(76, 76, 76, 1),
                      // fontFamily: 'regular',
                      fontSize: height * 0.013,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1.4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _Coupon2(var height, var width) {
    return Center(
      child: Container(
        width: width * 0.93,
        decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.13),
            borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 10, 10),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SvgPicture.asset("assets/images/discount_star.svg"),
                  //SizedBox(width: 12,),
                  SizedBox(
                    width: width * 0.029,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Save ₹50 on  this order  ',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(13, 13, 13, 1),
                            fontFamily: 'Inter',
                            fontSize: height * 0.016,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1.4),
                      ),
                      Text(
                        'Code : STE123',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(109, 109, 109, 1),
                            fontFamily: 'Inter',
                            fontSize: height * 0.014,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                  Spacer(),
                  InkWell(
                    onTap: () {
                      if (!controller.isfirstCoupnApplied.value) {
                        if (controller.totalPrice.value < 500) {
                          snackBarMsg(
                              "Coupon Applicable for ₹500 or more orders");
                        } else {
                          controller.isfirstCoupnApplied.value = true;
                          controller.firstcouponvalue.value = 50;
                          controller.totalcouponvalue.value += 50;
                          //  controller.totalPrice.value=controller.totalPrice.value-50;
                          controller.finaltotalPrice.value =
                              controller.finaltotalPrice.value - 50;
                        }
                      } else {
                        controller.isfirstCoupnApplied.value = false;
                        controller.firstcouponvalue.value = 0;
                        controller.totalcouponvalue.value -= 50;
                        //   controller.totalPrice.value=controller.totalPrice.value+50;
                        controller.finaltotalPrice.value =
                            controller.finaltotalPrice.value + 50;
                      }
                    },
                    child: Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.primaryGreen),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (controller.isfirstCoupnApplied.value)
                              ? 'Remove'
                              : 'Apply',
                          style: TextStyle(
                              color: AppColors.primaryGreen,
                              fontSize: height * 0.016),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: width * 0.85,
                child: Divider(
                  color: Color.fromRGBO(232, 232, 232, 1),
                ),
              ),
              InkWell(
                onTap: () {
                  Get.to(() => CouponsScreen());
                },
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'View  other coupons',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(0, 0, 0, 1),
                            fontFamily: 'Poppins',
                            fontSize: height * 0.015,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Color.fromRGBO(0, 0, 0, 0.5),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final item;
  final bool isWishlist;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveToCart;
  final int index;

  const ProductCard(
      {required this.item,
      this.isWishlist = false,
      this.onRemove,
      this.onMoveToCart,
      required this.index});

  @override
  Widget build(BuildContext context) {
    print(item['free_offer_id']);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Add this line
          children: [
            Row(
              // Changed from Flexible to direct Row
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item['image'] != null && item['image'].isNotEmpty
                          ? item['image']
                          : 'https://via.placeholder.com/100', // fallback image
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${item['title']} (${item['variant']})",
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(context),
                      ),
                      //const SizedBox(height: 4),
                      // _SizeChip(size: '255L'),
                      const SizedBox(height: 8),
                      //  _RatingStars(
                      //  rating: 4.5,
                      //ratingsCount:"1.2k"
                      //),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _PriceDisplay(
                            price: '${item['price'] * item['count']}',
                            originalPrice:
                                '${item['strike_price'] ?? 0 * item['count']}',
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          Spacer(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Row(
                //  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /*_DeliveryInfo(
                    info: 'Delivers on ',
                  //  originalPrice: "₹600",
                    originalPrice: '',
                    productId: item['id'],
                  ),*/

                  Expanded(
                    child: DeliveryInfo(
                      productId: item['id'],
                      callingfromcart: true,
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  (item['price'] == 0 || item['price'] == 'Free')
                      ? SizedBox.shrink()
                      : _QuantitySelector(index, item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  final String size;

  const _SizeChip({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.borderColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        size,
        style: TextStyle(
          color: AppColors.mediumText,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _RatingStars extends StatelessWidget {
  final double rating;
  final String ratingsCount;

  const _RatingStars({
    required this.rating,
    required this.ratingsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          5,
          (index) => Icon(
            index < rating.floor() ? Icons.star : Icons.star_border,
            color: AppColors.ratingStar,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          ratingsCount,
          style: TextStyle(
            color: AppColors.mediumText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _PriceDisplay extends StatelessWidget {
  final String price;
  final String originalPrice;

  const _PriceDisplay({
    required this.price,
    required this.originalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          (price == "0") ? "Free" : "₹${price}",
          style: AppTextStyles.price(context),
        ),
        const SizedBox(width: 8),
        /*  originalPrice==0?
        Text(
          originalPrice,
          style: TextStyle(
            color: AppColors.mediumText,
            decoration: TextDecoration.lineThrough,
            fontSize: 14,
          ),
        ):SizedBox.shrink()*/
      ],
    );
  }
}

class _QuantitySelector extends StatefulWidget {
  final int index;
  final item;

  const _QuantitySelector(this.index, this.item, {Key? key}) : super(key: key);
  @override
  __QuantitySelectorState createState() => __QuantitySelectorState();
}

class __QuantitySelectorState extends State<_QuantitySelector> {
  int _quantity = 1;

  final homecontroller = Get.find<HomePageController>();
  final cartcontroller = Get.find<CartController>();

  void _increment() => setState(() => _quantity++);
  void _decrement() =>
      setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              if (widget.item['count'] >= 2) {
                _decrement();
                await controller.decrementCount(widget.index);
                await controller.fetchCartItems();
                await controller.fetchFees();
                await controller.fetchCartItems();
                await homecontroller.getProductIdsFromCart();
              } else {
                _decrement();
                await controller.deleteItemFromCartByIndex(widget.index);
                await controller.fetchCartItems();
                await controller.fetchFees();
                await controller.fetchCartItems();
                await homecontroller.getProductIdsFromCart();
              }
            },
            child: Icon(
              Icons.remove,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${widget.item['count']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () async {
              _increment();
              await controller.incrementCount(widget.index);
              await controller.fetchCartItems();
              await controller.fetchFees();
              await controller.fetchCartItems();
              await homecontroller.getProductIdsFromCart();
            },
            child: Icon(
              Icons.add,
              color: AppColors.primaryGreen,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryInfo extends StatelessWidget {
  final String productId;
  final bool callingfromcart;

  const DeliveryInfo(
      {super.key, required this.productId, required this.callingfromcart});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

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
        final currentDay = now.weekday % 7; // Sunday = 0, Monday = 1, ...
        String? deliveryMessage;

        // Helper: format time into "08:00 AM"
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

        // Helper: check if current time between order_start and order_end
        bool isWithinTime(String start, String end) {
          final startParts = start.split(':');
          final endParts = end.split(':');
          final startTime = DateTime(now.year, now.month, now.day,
              int.parse(startParts[0]), int.parse(startParts[1]));
          final endTime = DateTime(now.year, now.month, now.day,
              int.parse(endParts[0]), int.parse(endParts[1]));
          return now.isAfter(startTime) && now.isBefore(endTime);
        }

        List<DocumentSnapshot> todayDocs = snapshot.data!.docs
            .where((doc) => (doc['order_day'] ?? -99) == currentDay)
            .where((doc) {
          final List productIds = doc['product_ids'] ?? [];
          return productIds.contains(productId);
        }).toList();

        // if no docs for today, check Any Day (-1)
        if (todayDocs.isEmpty) {
          todayDocs = snapshot.data!.docs
              .where((doc) => (doc['order_day'] ?? -99) == -1)
              .where((doc) {
            final List productIds = doc['product_ids'] ?? [];
            return productIds.contains(productId);
          }).toList();
        }

        if (todayDocs.isEmpty) {
          return const SizedBox.shrink(); // no relevant doc
        }

        // pick the one matching current time window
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

        // 🟩 NEW: handle delivery_time_start & delivery_time_end if present
        String formattedTime;
        if (data.containsKey('delivery_time_start') &&
            data.containsKey('delivery_time_end') &&
            data['delivery_time_start'] != null &&
            data['delivery_time_end'] != null &&
            (data['delivery_time_start'] as String).isNotEmpty &&
            (data['delivery_time_end'] as String).isNotEmpty) {
          formattedTime =
              "${formatTime(data['delivery_time_start'])} - ${formatTime(data['delivery_time_end'])}";
        } else {
          final deliveryTime = data['delivery_time'] ?? "00:00";
          formattedTime = formatTime(deliveryTime);
        }

        final deliveryDate = now.add(Duration(days: offset));
        final weekdayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        final weekday = weekdayNames[deliveryDate.weekday % 7];

        if (offset == 0) {
          // same-day delivery countdown
          final parts = (data['delivery_time'] ?? "00:00").split(':');
          final deliveryDateTime = DateTime(now.year, now.month, now.day,
              int.parse(parts[0]), int.parse(parts[1]));
          final diff = deliveryDateTime.difference(now);
          if (diff.isNegative) {
            deliveryMessage = "Delivering soon";
          } else {
            final h = diff.inHours;
            final m = diff.inMinutes % 60;
            deliveryMessage = "In ${h}h ${m}m";
          }
        } else if (offset == 1) {
          deliveryMessage = "Tomorrow at $formattedTime";
        } else {
          deliveryMessage =
              "Delivery on ${deliveryDate.day}, $weekday at $formattedTime";
        }

        return SizedBox(
          width: screenWidth * 0.53,
          child: Row(
            children: [
              SizedBox(
                height: 12,
                child: SvgPicture.asset(
                  "assets/images/vehicle.svg",
                  color: (callingfromcart ? null : AppColors.primaryGreen),
                ),
              ),
              Text(
                '  $deliveryMessage',
                style: TextStyle(
                  color: (callingfromcart)
                      ? const Color(0xFF666666)
                      : AppColors.primaryGreen,
                  fontSize: 10,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DeliveryInfo extends StatelessWidget {
  final String info;
  final String originalPrice;
  final String productId;

  const _DeliveryInfo(
      {required this.info,
      required this.originalPrice,
      required this.productId});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Expanded(
      // Changed from Flexible to Expanded
      child: Row(
        children: [
          Text(
            info,
            style: // AppTextStyles.body(context)
                TextStyle(color: Color(0xFF666666), fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(width: screenWidth * 0.02),
          Container(
            width: screenWidth * 0.008,
            height: screenWidth * 0.008,
            decoration: BoxDecoration(
              color: AppColors.darkText,
              borderRadius: BorderRadius.circular(screenWidth * 0.008),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistActions extends StatelessWidget {
  final VoidCallback? onRemove;
  final VoidCallback? onMoveToCart;

  const _WishlistActions({
    this.onRemove,
    this.onMoveToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _ActionButton(
            text: 'Remove',
            color: AppColors.mediumText,
            onPressed: onRemove,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: _ActionButton(
            text: 'Move to cart',
            color: AppColors.primaryGreen,
            isBorder: true,
            onPressed: onMoveToCart,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String text;
  final Color color;
  final bool isBorder;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.text,
    required this.color,
    this.isBorder = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: isBorder ? Colors.transparent : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: isBorder ? Border.all(color: color) : null,
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CouponSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.secondaryGreen,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SvgPicture.asset("assets/images/discount_star.svg"),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.body(context),
                    children: [
                      const TextSpan(text: 'Apply coupon '),
                      TextSpan(
                        text: 'SAVE10',
                        style: TextStyle(color: AppColors.primaryGreen),
                      ),
                      const TextSpan(text: ' & save ₹599'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'your items will be delivered from 5 different stores',
                  style: TextStyle(
                    color: AppColors.mediumText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: () {
              Get.to(() => CouponsScreen());
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryGreen),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Apply',
                style: TextStyle(color: AppColors.primaryGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PriceSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("pricing_details")
          .doc("pricing")
          .snapshots(),
      builder: (context, snapshot) {
        print("Data ${snapshot.data}");

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("⚠️ No pricing details found"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;

        // Platform fee (commented intentionally — don’t remove)
        var platformFee = data["platform_fee"]["fee"] ?? 0;
        var platformStatus = data["platform_fee"]["status"] ?? false;
        platformFee = 0;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('shipping_rules')
              .where('is_active', isEqualTo: true)
              .snapshots(),
          builder: (context, shippingSnapshot) {
            if (shippingSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // if (!shippingSnapshot.hasData ||
            //     shippingSnapshot.data!.docs.isEmpty) {
            //   return const Center(child: Text("⚠️ No shipping rules found"));
            // }

            // Determine applicable rule
            final totalPrice = controller.totalPrice;
            num shippingFee = 0;
            num? strikedFee;

            for (var doc in shippingSnapshot.data!.docs) {
              final rule = doc.data() as Map<String, dynamic>;
              final min = rule['min_price'] ?? 0;
              final max = rule['max_price'] ?? 0;
              final charge = rule['shipping_charge'] ?? 0;

              if (totalPrice >= min && totalPrice <= max) {
                shippingFee = charge;
                break;
              }
            }

            // If no rule matched → Free
            final isFree = shippingFee == 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.2),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.fromLTRB(1, 16, 1, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Price Details',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),

                            _buildPriceRow(
                              'Price (${controller.cartItems.length} items)',
                              '₹${controller.totalPrice}',
                              null,
                            ),

                            // ✅ Promo Discount
                            (controller.isfirstCoupnApplied.value ||
                                    controller.issecondCouponApplied.value)
                                ? Column(
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Text(
                                            'Promo Discount',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            controller.totalcouponvalue.value
                                                .toString(),
                                            style: const TextStyle(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),

                            const SizedBox(height: 8),

                            // ✅ Dynamic Shipping Fee from shipping_rules
                            _buildPriceRow(
                              'Shipping fee',
                              isFree ? '' : '₹$shippingFee',
                              isFree ? 'Free' : null,
                              isUnderlined: false,
                            ),

                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),
                            _buildPriceRow(
                              'TOTAL AMOUNT',
                              '₹${controller.finaltotalPrice}',
                              null,
                              isTotal: true,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPriceRow(
    String label,
    String value1,
    String? value2, {
    bool isUnderlined = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : null,
            fontSize: isTotal ? 14 : 12,
          ),
        ),
        Row(
          children: [
            if (value1.isNotEmpty)
              Text(
                value1,
                style: TextStyle(
                  decoration: (label == "Shipping fee") ? null : null,
                  fontWeight: isTotal ? FontWeight.bold : null,
                  fontSize: isTotal ? 16 : 14,
                  color: (label == "Discount" || label == "TOTAL AMOUNT")
                      ? const Color.fromRGBO(11, 144, 97, 1)
                      : Colors.black,
                ),
              ),
            if (value2 != null) ...[
              const SizedBox(width: 8),
              Text(
                value2,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class DashedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            (constraints.constrainWidth() ~/ 10).toInt(),
            (index) => SizedBox(
              width: 5,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.3)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ProceedToBuySection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        color: AppColors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount to pay',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF4C4C4C) /* Black-70 */,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      /* Text(
                        '₹${controller.totalwithDiscount}',
                        style: TextStyle(
                          color: AppColors.mediumText,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 14,
                        ),
                      ),*/
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '₹${controller.finaltotalPrice}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Get.to(() => CheckoutScreen());
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Proceed to Buy',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            //SizedBox(height:80 ,)
          ],
        ),
      ),
    );
  }
}
