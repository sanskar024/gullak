import 'package:HSCustomerDemo/screens/carts/cart_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/controllers/product_details_cotroller.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details_screen.dart';
import 'package:HSCustomerDemo/widgets/projectDisplay.dart';

import '../../../controllers/category.dart';
import '../../../utils/app_colors.dart';
import '../../home/home_menu.dart';
import '../../home/homepage.dart';
import '../../../widgets/quantity_selector_2.dart';

class CategoryProductScreen extends StatefulWidget {
  final String? categoryName;

  const CategoryProductScreen({Key? key, this.categoryName}) : super(key: key);

  @override
  State<CategoryProductScreen> createState() => _CategoryProductScreenState();
}

class _CategoryProductScreenState extends State<CategoryProductScreen> {
  final homecontroller = Get.find<HomePageController>();
  final productcontroller = Get.find<ProductDetailsCotroller>();
  final appcontroller = Get.find<AppScreenController>();
  final CartController cartcontroller = Get.find<CartController>();
  final categoryController = Get.put(CategoryController());

  int currentIndexCategory = 0;

  @override
  Widget build(BuildContext context) {
    currentIndexCategory = appcontroller.passedIndex.value;
    print(currentIndexCategory);
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.categoryName ?? 'All Categories',
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: Color.fromRGBO(25, 25, 25, 1),
                fontSize: 19,
                fontWeight: FontWeight.w500,
              ),
            ),
            /*   GestureDetector(
              onTap: () => categoryController.toggleSearch(),
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SvgPicture.asset(
                  "assets/images/home/search.svg",
                  color: Colors.black,
                  height: 23,
                ),
              ),
            )*/
          ],
        ),
        /* TextField(
          controller: categoryController.searchController,
          autofocus: true,
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: 'Search categories...',
            hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: Icon(Icons.clear, color: Colors.black),
              onPressed: () => categoryController.toggleSearch(),
            ),
          ),
          onChanged: categoryController.onSearchChanged,
        )*/
      ),
      body: Stack(children: [
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,),
              // Hide category list if we are in a specific theme (like Jewellery)
              if (appcontroller.currentTheme.value == 'all')
                _buildmainthings(context, height, width),
              //   Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,),
              _buildProducts(context, height, width),
              //_buildFreeDelivery(context, height, width)
              // _buildViewCart(context,height,width)
            ],
          ),
        ),
        /* Positioned(
              left: 0,
              right: 0,
              bottom: height * 0.07,
              child: _buildFreeDelivery(context, height, width),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 200,
              child: _buildViewCart(context, height, width),
            ),*/
      ]),
    );
  }

  Widget _buildViewCart(BuildContext context, var height, var width) {
    var size = height * 0.045;
    return Center(
      child: InkWell(
        onTap: () {
          Get.to(CartScreen());
        },
        child: Container(
          width: width * 0.52,
          height: height * 0.06,
          decoration: BoxDecoration(
            color: Color.fromRGBO(11, 144, 97, 1),
            borderRadius: BorderRadius.circular(24), // rounded corners
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: size + 25, // Adjust depending on overlap
                  height: size,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage:
                              AssetImage('assets/images/iron_table.png'),
                        ),
                      ),
                      Positioned(
                        left: size * 0.4,
                        child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage:
                              AssetImage('assets/images/iron_table.png'),
                        ),
                      ),
                      Positioned(
                        left: size * 0.6,
                        child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage:
                              AssetImage('assets/images/iron_table.png'),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'View cart',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(239, 239, 239, 1),
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w600,
                            height: 1.3),
                      ),
                      Text(
                        '6 Items',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(239, 239, 239, 1),
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w600,
                            height: 1.3),
                      ),
                    ],
                  ),
                ),
                Spacer(),
                Container(
                  width: width * 0.07,
                  height: height * 0.034,
                  decoration: BoxDecoration(
                    color: Colors.white, // white background
                    borderRadius:
                        BorderRadius.circular(88), // optional: rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ], // optional: subtle shadow
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.green,
                      size: 28, // size of the icon
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFreeDelivery(BuildContext context, var height, var width) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade400, width: 1),
            left: BorderSide(color: Colors.grey.shade400, width: 1),
            right: BorderSide(color: Colors.grey.shade400, width: 1),
            bottom: BorderSide(color: Colors.grey.shade400, width: 1),

            // no bottom border
          ),
          color: Colors.white,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10), topRight: Radius.circular(10)),
        ),
        padding: const EdgeInsets.all(
            8), // inner padding so content doesn't touch border
        child: Row(
          children: [
            SvgPicture.asset("assets/images/lock.svg", height: 22),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Get free delivery (save ₹200 )',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color.fromRGBO(11, 144, 97, 1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Add item worth ₹200 more',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color.fromRGBO(76, 76, 76, 1),
                  ),
                ),
                SizedBox(height: height * 0.005),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 7,
                    width: 270,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                            color: Color.fromRGBO(11, 144, 97, 1),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            color: Color.fromRGBO(218, 243, 234, 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProducts(BuildContext context, var height, var width) {
    const int count = 16;
    const int itemsPerRow = 2;
    const double ratio = 1 / 1;
    const double horizontalPadding = 0;
    final double calcHeight = ((width / itemsPerRow) - (horizontalPadding)) *
        (count / itemsPerRow).ceil() *
        (1 / ratio);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text('${appcontroller.passedIndex} ${appcontroller.selCategoryKey} c', textAlign: TextAlign.left, style: GoogleFonts.inter(
          //     color: Color.fromRGBO(25, 25, 25, 1),
          //     fontSize: 16,
          //     letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
          //     fontWeight: FontWeight.w600,
          //     height: 1
          // ),),
          // SizedBox(height: height*0.015,),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: appcontroller.currentTheme.value == 'all'
                ? homecontroller
                    .fetchProductsByCategory(appcontroller.selCategoryKey.value)
                : homecontroller.fetchProductsByCategoryAndTheme(
                    appcontroller.selCategoryKey.value,
                    appcontroller.currentTheme.value),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              return Obx(() {
                final query =
                    categoryController.searchText.value.toLowerCase().trim();
                final filteredProducts = query.isEmpty
                    ? snapshot.data ?? []
                    : (snapshot.data ?? []).where((item) {
                        final title = (item['title']['en'] ?? '')
                            .toString()
                            .toLowerCase();
                        return title.contains(query);
                      }).toList();

                if (filteredProducts.isEmpty) {
                  return Center(child: Text("No matching products"));
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics:
                      NeverScrollableScrollPhysics(), // Prevent scroll if inside another scroll
                  itemCount: filteredProducts.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // 3 columns
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.5,
                  ),
                  itemBuilder: (context, index) {
                    var item = filteredProducts[index];
                    return InkWell(
                      onTap: () {
                        // Get.to(() => ProductDetailsScreen(), arguments: item);
                        Get.to(() => ProductDetails(
                              product: item,
                            ));
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: width * 0.3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.15,
                                  width: width * 0.3,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Stack(
                                    children: [
                                      Center(
                                          child: (item['img'] != null &&
                                                  item['img']
                                                      .toString()
                                                      .isNotEmpty)
                                              ? Image.network(
                                                  item['img'],
                                                  fit: BoxFit.cover,
                                                  cacheWidth:
                                                      300, // Optimize memory usage
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                        color: Colors.grey[200],
                                                        child: Icon(
                                                            Icons
                                                                .image_not_supported,
                                                            color:
                                                                Colors.grey));
                                                  },
                                                )
                                              : Container(
                                                  color: Colors.grey[200],
                                                  child: Icon(
                                                      Icons.image_not_supported,
                                                      color: Colors.grey))),
                                      item['discount_percent'] != null &&
                                              item['discount_percent'] >= 1
                                          ? Positioned(
                                              top: 0,
                                              left: 0,
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryGreen,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  10)),
                                                ),
                                                child: Text(
                                                  "${(double.tryParse(item['discount_percent'].toString())?.floor() ?? 0)}%\nOFF",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: height * 0.01,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : SizedBox.shrink(),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Obx(
                                          () => Center(
                                            child: homecontroller
                                                    .isInCart(item['sku'] ?? '')
                                                ? QuantitySelector2(
                                                    index,
                                                    item,
                                                    item['sku'] ?? '',
                                                    homecontroller.getQuantity(
                                                        item['sku'] ?? ''))
                                                : InkWell(
                                                    onTap: () {
                                                      productcontroller
                                                          .addToCart(
                                                              item, context);
                                                      homecontroller
                                                          .getProductIdsFromCart();
                                                    },
                                                    child: Container(
                                                      width: width * 0.15,
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        border: Border.all(
                                                            color: AppColors
                                                                .primaryGreen),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Text(
                                                        "ADD",
                                                        style: TextStyle(
                                                          color: AppColors
                                                              .primaryGreen,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize:
                                                              height * 0.016,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: height * 0.01),
                                Text(
                                  (item['title'] is Map)
                                      ? '${item['title']['en'] ?? "No Name"}'
                                      : '${item['title'] ?? "No Name"}',
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.inter(
                                    color: Color.fromRGBO(25, 25, 25, 1),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    height: 1,
                                  ),
                                ),
                                SizedBox(height: height * 0.006),
                                Row(
                                  children: [
                                    Text(
                                      "₹${item['price'] ?? '0'}",
                                      style: TextStyle(
                                        fontSize: height * 0.016,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(width: width * 0.02),
                                    item['strike_price'] != null &&
                                            item['strike_price'] > item['price']
                                        ? Text(
                                            "₹${((item['strike_price'] ?? 0) + 10)}",
                                            style: TextStyle(
                                              fontSize: height * 0.016,
                                              color:
                                                  Colors.black.withOpacity(0.4),
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          )
                                        : SizedBox.shrink(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildmainthings(BuildContext context, var height, var width) {
    return Obx(() => Container(
          height: height * 0.127,
          padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: homecontroller.categoryList.length,
            itemBuilder: (context, index) {
              var productDetails = homecontroller.categoryList[index];
              String? title = homecontroller.categoryList[index].title;
              String? category_id =
                  homecontroller.categoryList[index].category_id;
              bool isSelected = appcontroller.passedIndex.value == index;

              return InkWell(
                onTap: () {
                  categoryController.toggleSearch();
                  appcontroller.passedIndex.value = index;
                  print('check===> ${productDetails.title}');
                  appcontroller.selCategoryKey.value = category_id;
                  setState(() {});
                  //   homecontroller.selectedCategoryIndex.value = index;
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 06),
                  child: Column(
                    children: [
                      Container(
                        height: height * 0.07,
                        width: height * 0.07,
                        padding: EdgeInsets.all(
                            2), // ðŸ‘ˆ This adds gap between border and image
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryGreen
                                : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            homecontroller.categoryList[index].img,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/refrigerator.png',
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.007),
                      Text(
                        (title.length > 8
                            ? '${title.substring(0, 8)}...'
                            : title),
                        style: GoogleFonts.outfit(
                          fontSize: height * 0.015,
                          color: isSelected
                              ? AppColors.primaryGreen
                              : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ));
  }
}
