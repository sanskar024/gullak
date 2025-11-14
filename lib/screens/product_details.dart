import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/screens/cart_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/controllers/product_details_cotroller.dart';
import 'package:cluckandegg/utils/app_colors.dart';

import 'homepage.dart';
import 'horizontal_option_selector.dart';

class ProductDetails extends StatefulWidget {
  final Map<String, dynamic> product;

  ProductDetails({required this.product});
  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  var imageUrls = [
    'assets/images/meat.png',
    'assets/images/meat.png',
    'assets/images/meat.png',
  ];

  final homecontroller = Get.find<HomePageController>();
  final productcontroller = Get.find<ProductDetailsCotroller>();

  var selectedVariant = ''.obs;
  var selectedPrice = 0.obs;
  var selectedStrikedPrice = 0.obs;
  var newProductPayload = {}.obs;

  @override
  void initState() {
    super.initState();

    // Initialize variables from product map
    selectedVariant.value =
        widget.product['default'] ?? ''; // pick first variant by default
    selectedPrice.value = widget.product['price'] ?? 0;
    selectedStrikedPrice.value = widget.product['strike_price'] ?? 0;

    newProductPayload.value = widget.product;
  }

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

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: Color(0xFFD9D9D9),
        appBar: AppBar(
          backgroundColor: Colors.white,
          titleSpacing: 0,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: Colors.black, size: height * 0.03),
            onPressed: () {
              Get.back();
            },
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Product Details',
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontSize: height * 0.022,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.w500,
                    height: 1),
              ),
              /*Padding(
              padding: const EdgeInsets.only(right: 8),
      child: SvgPicture.asset("assets/images/home/search.svg",color: Colors.black,height: 23,),
    )*/
            ],
          ),
        ),
        body: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ImageCarouselWithIndicator(
              height: height,
              width: width,
              context: context,
              imageUrls: List<String>.from(widget.product['images']),
              product: widget.product,
            ),
            //  SizedBox(height: height*0.006,),
            BuildPrices(height, width, context),

            SizedBox(
              height: height * 0.006,
            ),
            ((widget.product['subscription_enabled'] ?? false) == true)
                ? BuildSubscribe(height, width, context)
                : const SizedBox.shrink(),
            SizedBox(
              height: height * 0.006,
            ),
            BuildProductDescription(height, width, context),
            //  SizedBox(height: height*0.06,),
            /*AddToCartButtonSection(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  price: '₹${widget.product['price']}',
                  mrp: (widget.product['strike_price']!=null) ?
                  '₹${widget.product['strike_price']}' : 'null',
                  buttonText: 'Confirm Order',
                  onTap: () {
                    // Add to cart logic here
                  },
                ),*/
            SizedBox(
              height: height * 0.1,
            )
          ]),
        ));
  }

  Widget BuildProductDescription(height, width, context) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 15, 11, 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product description',
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontFamily: 'Inter',
                  fontSize: height * 0.017,
                  letterSpacing:
                      0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.bold,
                  height: 1.9230769230769231),
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              "${widget.product['translation']['description']} " ?? ' ',
              style: TextStyle(
                color: Color.fromRGBO(25, 25, 25, 1),
                fontFamily: 'Inter',
                fontSize: height * 0.015,
                height: 1.5,
              ),
              // maxLines: 2,          // ✅ Only show 2 lines
              //overflow: TextOverflow.ellipsis, // ✅ Add "..." at the end if text is longer
            )

            /*  Text('Nutritional Information: (Approx Values per 100 g)', textAlign: TextAlign.left, style: TextStyle(
                color: Color.fromRGBO(25, 25, 25, 1),
                fontFamily: 'Inter',
                fontSize: height*0.017,
                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.bold,
                height: 1.9230769230769231
            ),),
            SizedBox(height: height*0.017,),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Energy: 127 Kcal',
                  style: TextStyle(
                    fontSize: height * 0.015,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'Carbohydrate: 0 g',
                  style: TextStyle(
                    fontSize: height * 0.015,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'Fat: 4.5 g',
                  style: TextStyle(
                    fontSize: height * 0.015,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'Protein: 21.6 g',
                  style: TextStyle(
                    fontSize: height * 0.015,
                    color: Colors.black87,
                  ),
                ),
              ],
            )*/
          ],
        ),
      ),
    );
  }

  Widget bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
            ),
          ),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: Color.fromRGBO(76, 76, 76, 1),
                    fontFamily: 'Inter',
                    fontSize: 12,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget BuildSubscribe(height, width, context) {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 15, 11, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: width * 0.4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color.fromRGBO(255, 255, 255, 1),
                    Color.fromRGBO(255, 140, 3, 1),
                  ],
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.012,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    "assets/images/subscriber.svg",
                    height: height * 0.018,
                    width: height * 0.018,
                    color: Color.fromRGBO(0, 11, 208, 1),
                  ),
                  SizedBox(width: width * 0.03),
                  Text(
                    'Subscribe',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: Color.fromRGBO(0, 11, 208, 1),
                      fontFamily: 'Inter',
                      fontSize: height * 0.019,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 16,
            ),
            Text(
              'Select your Subscription type',
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontFamily: 'Inter',
                  fontSize: height * 0.017,
                  letterSpacing:
                      0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.bold,
                  height: 1),
            ),
            SizedBox(
              height: 16,
            ),
            HorizontalOptionSelector(
              options: ['Daily', 'Alternate', 'Every 3 Days', 'Week end'],
              product: widget.product,
              type: ''.obs,
              productvariant: selectedVariant,
              productprice: selectedPrice,
              productstrikedprice: selectedStrikedPrice,
              isInSubscriptionScreen: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget BuildPrices(double height, double width, BuildContext context) {
    final stocks = (widget.product['stocks'] as List?) ?? [];

    if (stocks.isEmpty) {
      // fallback UI if no variants exist
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(11, 15, 11, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.product['title']['en'] ?? ' '}',
                style: TextStyle(
                    fontSize: height * 0.016, fontWeight: FontWeight.w700)),
            SizedBox(height: height * 0.01),
            Text('₹${widget.product['price'] ?? ''}',
                style: TextStyle(
                    fontSize: height * 0.022, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    Future<List<String>> fetchVariantNames() async {
      final names = <String>[];
      for (final stock in stocks) {
        String name = 'Default';
        try {
          final extras = (stock['extras'] as List?) ?? [];
          if (extras.isNotEmpty) {
            final docId = extras[0]?.toString();
            if (docId != null && docId.isNotEmpty) {
              final snap = await FirebaseFirestore.instance
                  .collection('T_extra_values')
                  .doc(docId)
                  .get();
              if (snap.exists) {
                final data = snap.data();
                if (data != null && data['value'] != null) {
                  name = data['value'].toString();
                }
              }
            }
          }
        } catch (e) {
          debugPrint('variant fetch error: $e');
        }
        names.add(name);
      }
      return names;
    }

    return FutureBuilder<List<String>>(
      future:

          /// The above code appears to be a function or method named `fetchVariantNames` in the
          /// Dart programming language. The function is likely intended to retrieve or fetch a list
          /// of variant names. However, without seeing the implementation of the function, it is
          /// not possible to provide more specific details about what it does.
          fetchVariantNames(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(11, 15, 11, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${widget.product['title']['en'] ?? ' '}',
                    style: TextStyle(
                        fontSize: height * 0.016, fontWeight: FontWeight.w700)),
                SizedBox(height: height * 0.01),
                SizedBox(
                    height: height * 0.04,
                    child: Center(child: CircularProgressIndicator())),
              ],
            ),
          );
        }

        final variantNames = snapshot.data ??
            List.generate(stocks.length, (i) => 'Variant ${i + 1}');

        // Pair stock + name so sorting keeps them in sync
        final List<Map<String, dynamic>> stockWithNames = [];
        for (int i = 0; i < stocks.length; i++) {
          final priceValue =
              double.tryParse(stocks[i]['price']?.toString() ?? '') ??
                  double.infinity;
          stockWithNames.add({
            'stock': stocks[i],
            'name': variantNames[i],
            'price': priceValue,
          });
        }

        // Sort by price ascending
        stockWithNames.sort((a, b) => a['price'].compareTo(b['price']));

        // Extract sorted lists
        final sortedStocks = stockWithNames
            .map((e) => e['stock'] as Map<String, dynamic>)
            .toList();
        final sortedVariantNames =
            stockWithNames.map((e) => e['name'].toString()).toList();

        String variant = sortedVariantNames[0];
        int variantprice = sortedStocks[0]['price'];
        // Default to cheapest
        int selectedIdx = 0;

        return StatefulBuilder(builder: (context, setState) {
          final selectedStock = sortedStocks[selectedIdx];
          final price = selectedStock['price'] ?? widget.product['price'];
          final strikePrice = selectedStock['strike_price'];
          final discountPercent = selectedStock['discount_percent'];
          selectedVariant.value = sortedVariantNames[selectedIdx];
          selectedPrice.value = sortedStocks[selectedIdx]['price'];
          selectedStrikedPrice.value =
              sortedStocks[selectedIdx]['strike_price'];
          newProductPayload.value = {
            ...newProductPayload,
            ...{'sku': sortedStocks[selectedIdx]['sku']}
          };
          print("In product detail ${selectedPrice}");

          return Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 15, 11, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    '${widget.product['title']['en'] ?? ' '}',
                    // ${sortedStocks[selectedIdx]['sku']}- ${  homecontroller
                    //                 .getQuantity(sortedStocks[selectedIdx]['sku'])}',
                    style: TextStyle(
                      color: const Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      height: 1,
                    ),
                  ),
                  
                  if (checkIsOutOfStock(widget.product))
                    Text(
                      "Out Of Stock",
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.red,fontWeight: FontWeight.w500),
                    ),
                  SizedBox(height: height * 0.02),

                  // Price Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text('MRP  ',
                                  style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  )),
                              Text('₹${price.toString()}',
                                  style: TextStyle(
                                      color:
                                          const Color.fromRGBO(25, 25, 25, 1),
                                      fontFamily: 'Inter',
                                      fontSize: height * 0.022,
                                      fontWeight: FontWeight.bold,
                                      height: 1.5)),
                              const SizedBox(width: 12),
                              (discountPercent != null &&
                                      (double.tryParse(
                                                  discountPercent.toString()) ??
                                              0) >=
                                          1)
                                  ? Text(
                                      "${(double.tryParse(discountPercent.toString())?.floor() ?? 0)}% OFF",
                                      style: TextStyle(
                                        color: AppColors.primaryGreen,
                                        fontFamily: 'Inter',
                                        fontSize: height * 0.015,
                                        height: 1,
                                      ),
                                    )
                                  : const SizedBox.shrink()
                            ],
                          ),
                          (strikePrice != null && strikePrice > price)
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    //const SizedBox(width: 8),
                                    Text('₹$strikePrice',
                                        style: TextStyle(
                                          color: const Color.fromRGBO(
                                              76, 76, 76, 1),
                                          fontFamily: 'Inter',
                                          fontSize: height * 0.015,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          height: 1.5,
                                        )),
                                  ],
                                )
                              : const SizedBox.shrink()
                        ],
                      ),
                      const Spacer(),
                      if (!checkIsOutOfStock(widget.product))
                        Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Obx(
                            () => Center(
                              child: homecontroller.isInCart(
                                      sortedStocks[selectedIdx]['sku'])
                                  ? QuantitySelector2(
                                      0,
                                      widget.product,
                                      sortedStocks[selectedIdx]['sku'],
                                      homecontroller.getQuantity(
                                          sortedStocks[selectedIdx]['sku']))
                                  : InkWell(
                                      onTap: () {
                                        print(variantprice);
                                        productcontroller.addToCart(
                                            newProductPayload, context,
                                            variantOverride: variant,
                                            variantprice: variantprice);
                                        homecontroller.getProductIdsFromCart();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                              color: AppColors.primaryGreen),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          "ADD",
                                          style: TextStyle(
                                            color: AppColors.primaryGreen,
                                            fontWeight: FontWeight.w600,
                                            fontSize: height * 0.016,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: height * 0.01),

                  // ← REPLACED DROPDOWN: Horizontal chips for variants
                  Container(
                    padding: const EdgeInsets.only(right: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            List.generate(sortedVariantNames.length, (index) {
                          final isSelected = index == selectedIdx;

                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              padding: const EdgeInsets.all(4),
                              showCheckmark: false,
                              label: Text(
                                sortedVariantNames[index],
                                style: TextStyle(
                                  fontSize: height * 0.012,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color.fromRGBO(25, 25, 25, 1),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppColors.primaryGreen,
                              backgroundColor: Colors.grey.shade200,
                              onSelected: (selected) {
                                setState(() {
                                  selectedIdx = index;
                                  variant = sortedVariantNames[index];
                                  variantprice = sortedStocks[index]['price'];
                                });
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}

class QuantitySelector extends StatefulWidget {
  final int initialQuantity;

  const QuantitySelector({
    super.key,
    this.initialQuantity = 1,
  });

  @override
  State<QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<QuantitySelector> {
  late int quantity;

  @override
  void initState() {
    super.initState();
    quantity = widget.initialQuantity; // set from parameter
  }

  void _increment() {
    setState(() {
      quantity++;
    });
  }

  void _decrement() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color.fromRGBO(232, 232, 232, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _decrement,
              child:
                  Icon(Icons.remove, color: Colors.green, size: height * 0.02),
            ),
            SizedBox(width: height * 0.02),
            Text(
              '$quantity',
              style: TextStyle(
                fontSize: height * 0.018,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryGreen,
              ),
            ),
            SizedBox(width: height * 0.02),
            GestureDetector(
              onTap: _increment,
              child: Icon(Icons.add, color: Colors.green, size: height * 0.02),
            ),
          ],
        ),
      ),
    );
  }
}

class ImageCarouselWithIndicator extends StatefulWidget {
  final double height;
  final double width;
  final BuildContext context;
  final List<String> imageUrls;
  final Map<String, dynamic> product;

  const ImageCarouselWithIndicator(
      {super.key,
      required this.height,
      required this.width,
      required this.context,
      required this.imageUrls,
      required this.product});

  @override
  State<ImageCarouselWithIndicator> createState() =>
      _ImageCarouselWithIndicatorState();
}

class _ImageCarouselWithIndicatorState
    extends State<ImageCarouselWithIndicator> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final height = widget.height;
    final width = widget.width;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Container(
        height: height * 0.38,
        width: double.infinity,
        color: Colors.white,
        child: Stack(
          children: [
            // Carousel
            PageView.builder(
              controller: _pageController,
              itemCount: widget.imageUrls.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: width,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          widget.imageUrls[index],
                          width: width,
                          fit: BoxFit
                              .contain, // shows full image without cropping
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return SizedBox(
                              height: height * 0.31,
                              child: const Center(
                                  child: CircularProgressIndicator()),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return SizedBox(
                              height: height * 0.31,
                              child: const Center(
                                  child: Icon(Icons.broken_image, size: 40)),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Top-left: Discount badge
            (widget.product['discount_percent'] != null &&
                    widget.product['discount_percent'] >= 1)
                ? Positioned(
                    top: height * 0.015,
                    left: height * 0.015,
                    child: Container(
                      height: height * 0.05,
                      width: height * 0.05,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "${(double.tryParse(widget.product['discount_percent'].toString())?.floor() ?? 0)}%\nOFF",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: height * 0.012,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ),
                  )
                : SizedBox.shrink(),

            // Top-right: Share icon
            /*  Positioned(
              top: height * 0.015,
              right: height * 0.015,
              child: Container(
                height: height * 0.05,
                width: height * 0.05,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(height * 0.01),
                child: SvgPicture.asset(
                  'assets/images/share.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ),*/

            // Bottom: Page indicators
            (widget.imageUrls.length >= 2)
                ? Positioned(
                    bottom: height * 0.015,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.02,
                            vertical: height * 0.003,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children:
                                List.generate(widget.imageUrls.length, (index) {
                              bool isActive = index == _currentPage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: EdgeInsets.symmetric(
                                    horizontal: width * 0.004),
                                height: height * 0.01,
                                width:
                                    isActive ? height * 0.015 : height * 0.01,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.primaryGreen
                                      : Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              );
                            }),
                          )),
                    ),
                  )
                : SizedBox.shrink()
          ],
        ),
      ),
    );
  }
}

class AddToCartButtonSection extends StatelessWidget {
  final double height;
  final double width;
  final String price;
  final String mrp;
  final String buttonText;
  final VoidCallback? onTap;

  const AddToCartButtonSection({
    Key? key,
    required this.height,
    required this.width,
    required this.price,
    required this.mrp,
    required this.buttonText,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(11.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: 60,
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            //vertical: height * 0.012,
          ),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(11, 144, 97, 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        color: const Color.fromRGBO(249, 249, 249, 1),
                        fontSize: height * 0.017,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: height * 0.004),
                    (mrp != 'null')
                        ? Row(
                            children: [
                              Text(
                                'MRP',
                                style: TextStyle(
                                  color: const Color.fromRGBO(249, 249, 249, 1),
                                  fontSize: height * 0.012,
                                  fontWeight: FontWeight.w400,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(width: width * 0.02),
                              Text(
                                mrp,
                                style: TextStyle(
                                  color: const Color.fromRGBO(249, 249, 249, 1),
                                  fontSize: height * 0.012,
                                  fontWeight: FontWeight.w400,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          )
                        : SizedBox.shrink()
                  ],
                ),
                const Spacer(),
                Text(
                  buttonText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: height * 0.018,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                SizedBox(width: width * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
