import 'package:flutter/material.dart';

import '../../controllers/homepage_controller.dart';
import '../home/home_menu.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/controllers/auth_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/controllers/product_details_cotroller.dart';

import 'package:HSCustomerDemo/screens/products/product_details_screen/category_product.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/category_screen.dart';
// import 'package:HSCustomerDemo/screens/login_screen2.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details_screen.dart';
import 'package:HSCustomerDemo/screens/profile/profile_screen.dart';
import 'package:HSCustomerDemo/screens/profile/profile_screen2.dart';
import 'package:HSCustomerDemo/widgets/projectDisplay.dart';

import '../../controllers/cart_controller.dart';
import '../../models/category_model.dart';
import '../../utils/app_colors.dart';
import '../home/home_menu.dart';

import 'package:HSCustomerDemo/screens/login/login_screen.dart';

import '../home/homepage.dart';

class HomePageSubscription extends StatefulWidget {
  @override
  State<HomePageSubscription> createState() => _HomePageSubscriptionState();
}

class _HomePageSubscriptionState extends State<HomePageSubscription> {
  final authcontroller = Get.find<AuthController>();
  final homecontroller = Get.put(HomePageController());
  final appcontroller = Get.find<AppScreenController>();

  final CartController cartcontroller = Get.find<CartController>();
  final ProductDetailsCotroller controller =
      Get.put<ProductDetailsCotroller>(ProductDetailsCotroller());

  @override
  Widget build(BuildContext context) {
    // homecontroller.getCurrentLocation();
    homecontroller.fetchCategories();
    homecontroller
        .fetchProductsByCategory('57e5fe64-37f3-4308-b07e-0db129c161e6');
    homecontroller.fetchProductsByCategoryHomePage();
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(top: 0),
        child: CustomScrollView(
          slivers: [
            // Sticky Header
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyHeaderDelegate(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.white],
                    ),
                  ),
                  child: _buildAppBar(context, height, width),
                ),

                height:
                    height * 0.19, // Combined height of both previous headers
              ),
            ),
            // SliverToBoxAdapter(child: buildStealDealsSection(context, height, width)),
            //    SliverToBoxAdapter(child: _buildmainthings(context, height, width)),
            SliverToBoxAdapter(
                child: _buildTodaysOffers(context, height, width)),
            // SliverToBoxAdapter(child: Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,)),
            ...[
              {
                'categoryLabel': 'Vegetables',
                'cateId': '10a4d1e8-e27d-4c98-b54f-5dd3ba8fbd49'
              },
              {
                'categoryLabel': 'Fruits',
                'cateId': 'ea9e87c7-bd54-4682-9a7d-41447b083ca1'
              },
              {
                'categoryLabel': 'Sauses & Seasoning',
                'cateId': 'dab3818e-2568-410f-97bc-ae298e7abb07'
              },
              {
                'categoryLabel': 'Packeing Materials',
                'cateId': 'db5a59e9-4716-4249-9e66-1425fa11a043'
              },
              {
                'categoryLabel': 'Frozen & Bakery',
                'cateId': '833319f3-4707-4a7b-bc85-7e65e17716b0'
              },
              {
                'categoryLabel': 'Grocery',
                'cateId': '13423892-aaaa-4af6-9242-b1b6ded151a7'
              },
            ].map((data) => SliverToBoxAdapter(
                child: _buildFruits(context, height, width, data))),

            // SliverToBoxAdapter(child: _buildVegetables(context, height, width)),
            // SliverToBoxAdapter(child: Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,)),
            // SliverToBoxAdapter(child: _buildFruits(context, height, width)),
            // SliverToBoxAdapter(child: Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,)),

            //   SliverToBoxAdapter(child: previouslyBoughtSection(context, height, width),),
            //  SliverToBoxAdapter(child: bestsellerSection(context, height, width),),
            //SliverToBoxAdapter(child: buildUtensilsAndCookwareSection()),
            //SliverToBoxAdapter(child: buildGroceryAndKitchenSection()),
            // SliverToBoxAdapter(child: shopByStore(context, height, width)),
            //SliverToBoxAdapter(child: buildStealDealsHappyCulturesSection()),
            //SliverToBoxAdapter(child: buildStealDealsFootwearSection()),
            //SliverToBoxAdapter(child: buildStealDealsProtronicsSection()),
            //SliverToBoxAdapter(child: todaysEditSection(context)),
            //  SliverToBoxAdapter(child: mostLovedBrandsSection(context)),
            //SliverToBoxAdapter(child: _buildElectronics(context,height,width)),
            // SliverToBoxAdapter(child: buildmostLovedBrandsSection2()),
            //SliverToBoxAdapter(child: gadgetCentralSection()),
            /*SliverToBoxAdapter(child: SizedBox(height: height * 0.04)),
            SliverToBoxAdapter(child: buildmostLovedBrandsSection2()),
            SliverToBoxAdapter(child: SizedBox(height: height * 0.04)),
            SliverToBoxAdapter(child: buildpinkBannerSection()),
            SliverToBoxAdapter(child: SizedBox(height: height * 0.04)),
            SliverToBoxAdapter(child: buildsavingsBannerSection()),
            SliverToBoxAdapter(child: SizedBox(height: height * 0.04)),
            SliverToBoxAdapter(child: recommendedSection(context)),
            SliverToBoxAdapter(child: recommendedSection2(context)),*/

            SliverToBoxAdapter(child: SizedBox(height: height * 0.15)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, var height, var width) {
    GlobalKey _buttonKey = GlobalKey();
    return Column(
      children: [
        // Header Section
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 33, 12, 8),
          child: Container(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "HELLO ",
                          style: GoogleFonts.outfit(
                            color: Color(0xFF0118BAB),
                            fontSize: height * 0.024,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "STORES",
                          style: GoogleFonts.outfit(
                            color: Color(0xFFF15A29),
                            fontSize: height * 0.024,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.009),
                    Row(
                      children: [
                        Obx(
                          () => Text(
                            '${homecontroller.house} ${homecontroller.street2} ${homecontroller.area2} ${homecontroller.city2}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                              color: Color.fromRGBO(61, 61, 61, 1),
                              fontSize: height * 0.015,
                              letterSpacing: 0,
                              fontWeight: FontWeight.normal,
                              height: 1,
                            ),
                          ),
                        ),
                        SizedBox(width: width * 0.01),
                        SvgPicture.asset("assets/images/chevron_down.svg"),
                      ],
                    ),
                  ],
                ),
                Spacer(),
                GestureDetector(
                  key: _buttonKey,
                  onTap: () {
                    Get.to(() => ProfileScreen2());
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: Icon(
                          Icons.person_outline,
                          color: Colors.black,
                          size: height * 0.04,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Search Bar Section
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: TextField(
            style: GoogleFonts.outfit(fontSize: height * 0.017),
            decoration: InputDecoration(
              hintText: 'Search "pooja needs"',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset('assets/images/home/search.svg'),
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 8, 4),
                child: SvgPicture.asset(
                  'assets/images/home/Frame 1321314348.svg',
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.grey, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.black, width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTodaysOffers(BuildContext context, var height, var width) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 0, bottom: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Todayâ€™s offer',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                      color: Color.fromRGBO(51, 51, 51, 1),
                      fontSize: 17,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.bold,
                      height: 1.1428571428571428),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    Get.to(() => CategoryProductScreen());
                  },
                  child: Text(
                    "View all",
                    style: GoogleFonts.inter(
                      fontSize: height * 0.017,
                      color: Color(0xff666666),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final productList = homecontroller.firstProductList;

            if (productList.isEmpty) {
              return Center(child: Text('No products found'));
            }

            return HorizontalProductList(
              products: productList,
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              homecontroller: homecontroller,
              cartController: cartcontroller,
              controller: controller,
              onProductTap: (product) {
                Get.to(() => ProductDetailsScreen(), arguments: product);
              },
            );
          })
        ],
      ),
    );
  }

  Widget _buildFruits(
      BuildContext context, var height, var width, var categoryDetails) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 15, 12, 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 0, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  '${categoryDetails['categoryLabel']}',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                      color: Color.fromRGBO(51, 51, 51, 1),
                      fontSize: 17,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.bold,
                      height: 1.1428571428571428),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    Get.to(() => CategoryProductScreen());
                  },
                  child: Text(
                    "View all",
                    style: GoogleFonts.inter(
                      fontSize: height * 0.017,
                      color: Color(0xff666666),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: homecontroller
                .fetchProductsByCategory(categoryDetails['cateId']),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final productList = snapshot.data ?? [];

              if (productList.isEmpty) {
                return Center(child: Text('No products found'));
              }

              return HorizontalProductList(
                products: productList,
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                homecontroller: homecontroller,
                cartController: cartcontroller,
                controller: controller,
                onProductTap: (product) {
                  Get.to(() => ProductDetailsScreen(), arguments: product);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildmainthings(BuildContext context, var height, var width) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Text(
                    "Category",
                    style: GoogleFonts.inter(
                      fontSize: height * 0.02,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff333333),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Container(
            // height: height * 0.29,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: homecontroller.categoryList.isEmpty
                ? Center(
                    child: Text("No categories found"),
                  )
                : SizedBox(
                    child: StreamBuilder<List<CategoryModel>>(
                    stream: homecontroller.getCategoriesStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final categories = snapshot.data ?? [];

                      return GridView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.only(top: 9, bottom: 0),
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: categories.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 5,
                          crossAxisSpacing: 5,
                          childAspectRatio: 0.8,
                        ),
                        itemBuilder: (context, index) {
                          String? title = categories[index].title;
                          return InkWell(
                            onTap: () {
                              appcontroller.selectedMenu.value = 1;
                              appcontroller.passedIndex.value = index;
                            },
                            child: Column(
                              children: [
                                Container(
                                  height: height * 0.09,
                                  width: height * 0.09,
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Image.network(
                                    categories[index].img,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/refrigerator.png',
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: height * 0.007),
                                Text(
                                  (title.length > 10
                                      ? '${title.substring(0, 10)}...'
                                      : title),
                                  style: GoogleFonts.outfit(
                                      fontSize: height * 0.015),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  )),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyHeaderDelegate({required this.child, required this.height});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: height, child: child);
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}
