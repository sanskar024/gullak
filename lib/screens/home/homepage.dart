import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/components/offers_carousel.dart';
import 'package:cluckandegg/screens/carts/cart_screen.dart';
import 'package:cluckandegg/screens/products/product_details_screen/product_details.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/controllers/auth_controller.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/controllers/product_details_cotroller.dart';

import 'package:cluckandegg/screens/products/product_details_screen/category_product.dart';
import 'package:cluckandegg/screens/products/product_details_screen/category_screen.dart';
// import 'package:cluckandegg/screens/login_screen2.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:cluckandegg/screens/products/product_details_screen/product_details_screen.dart';
import 'package:cluckandegg/screens/profile/profile_screen.dart';
import 'package:cluckandegg/screens/profile/profile_screen2.dart';
import 'package:cluckandegg/widgets/projectDisplay.dart';
import 'package:ionicons/ionicons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/cart_controller.dart';
import '../../models/category_model.dart';
import '../../utils/app_colors.dart';
import 'home_menu.dart';

import 'package:cluckandegg/screens/login/login_screen.dart';

var cartitems = 0.obs;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final authcontroller = Get.find<AuthController>();
  final homecontroller = Get.find<HomePageController>();
  final appcontroller = Get.find<AppScreenController>();
  bool _isCollapsed = false;
  final CartController cartcontroller = Get.find<CartController>();
  final ProductDetailsCotroller controller =
      Get.put<ProductDetailsCotroller>(ProductDetailsCotroller());

  @override
  void initState() {
    super.initState();
    // Set status bar color
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Color(0xFFFFFF), // Your dark blue color
        statusBarIconBrightness:
            Brightness.light, // Light icons for dark background
        statusBarBrightness: Brightness.dark, // For iOS
      ),
    );
    AppUpdateChecker.checkForUpdate(
      context,
      androidUrl:
          'https://play.google.com/store/apps/details?id=com.customer.cluckandegg',
      iosUrl:
          'https://apps.apple.com/in/app/cluck-and-egg/id6752256821', // replace with your App Store link
    );
  }

  String get _sliverBackgroundImage {
    final value = appcontroller.selectedCategoryText.value;

    if (value == 'Fashion and apparel') {
      return 'assets/header image 01.png';
    } else if (value == 'Food and beverages (specialty/food gifts)') {
      return 'assets/header image 02.png';
    } else if (value == 'Electronics and tech accessories') {
      return 'assets/header image 03.png';
    } else if (value == 'Jewellery and gold') {
      return 'assets/header image 04.png';
    }

    // default fallback
    return 'assets/app_bar.png';
  }

  @override
  Widget build(BuildContext context) {
    /*  AppUpdateChecker.checkForUpdate(
      context,
      androidUrl: 'https://play.google.com/store/apps/details?id=com.customer.cluckandegg',
      iosUrl: 'https://apps.apple.com/in/app/cluck-and-egg/id6752256821', // replace with your App Store link
    );*/
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Color(0xFFFFFF), // Your dark blue color
        statusBarIconBrightness:
            Brightness.light, // Light icons for dark background
        statusBarBrightness: Brightness.dark, // For iOS
      ),
    );
    // homecontroller.getCurrentLocation();
    //homecontroller.fetchCategories();
    //homecontroller.getDetailedAddress();
    print(FirebaseAuth.instance.currentUser?.uid);
    homecontroller.fetchCategories();
    homecontroller.fetchProductsByCategory('all');
    homecontroller.fetchProductsByCategoryHomePage();
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: EdgeInsets.only(top: height * 0.0),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                surfaceTintColor: Colors.transparent,
                backgroundColor: Colors.white,
                elevation: 10,
                pinned: true,
                expandedHeight: 180,
                title: RichText(
                  text: TextSpan(
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.storescolor),
                      text: "Cluck",
                      children: [
                        TextSpan(
                          text: " And Egg",
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall!
                              .copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.hellocolor),
                        )
                      ]),
                ),
                // title: Container(
                //   child: SizedBox(
                //     height: 50,
                //     width: 90,
                //     child: Image.asset(
                //       "assets/app_logo/app_logo.png",
                //       fit: BoxFit.cover,
                //     ),
                //   ),
                // ),
                actionsPadding: EdgeInsets.fromLTRB(0, 0, 10, 0),
                actions: [
                  IconButton(
                    onPressed: () {
                      appcontroller.selectedMenu.value = 3;
                    },
                    icon: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Icon(
                        Ionicons.person,
                        color: Colors.black45,
                      ),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    ),
                  )
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxHeight = 180.0;
                      final collapsedHeight =
                          MediaQuery.of(context).padding.top + kToolbarHeight;
                      final currentHeight = constraints.biggest.height;

                      final t = (currentHeight - collapsedHeight) /
                          (maxHeight - collapsedHeight);
                      double opacity = t.clamp(0.0, 1.0);

                      // Extra safety: if we are basically collapsed, hide completely

                      final collapsed = currentHeight <= collapsedHeight + 1;
                      if (_isCollapsed != collapsed) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          setState(() => _isCollapsed = collapsed);
                        });
                      }
                      if (collapsed) opacity = 0;

                      return Obx(() {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                                fit: BoxFit.fill, _sliverBackgroundImage),
                            if (_isCollapsed)
                              ClipRect(
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 8,
                                    sigmaY: 8,
                                  ),
                                  child: Container(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Opacity(
                                opacity: opacity,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 20),
                                  child: TextField(
                                    onChanged: (value) {
                                      homecontroller.searchText.value =
                                          value.toLowerCase().trim();
                                    },
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color.fromARGB(
                                          255, 255, 255, 255),
                                      contentPadding: EdgeInsets.all(0),
                                      focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              width: 0,
                                              color: Colors.transparent),
                                          borderRadius:
                                              BorderRadius.circular(25)),
                                      enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              width: 0,
                                              color: Colors.transparent),
                                          borderRadius:
                                              BorderRadius.circular(25)),
                                      hintText: 'Search',
                                      hintStyle:
                                          Theme.of(context).textTheme.bodyLarge,
                                      prefixIcon: Icon(Icons.search),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        );
                      });
                    },
                  ),
                ),
              ),
              // SliverPersistentHeader(
              //   pinned: true,
              //   delegate: _StickyHeaderDelegate(
              //     child: Container(
              //       decoration: BoxDecoration(
              //         gradient: LinearGradient(
              //           begin: Alignment.topCenter,
              //           end: Alignment.bottomCenter,
              //           colors: [Colors.white, Colors.white],
              //         ),
              //       ),
              //       child: _buildAppBar(context, height, width),
              //     ),

              //     height:
              //         height * 0.15, // Combined height of both previous headers
              //   ),
              // ),
              Obx(() {
                return homecontroller.searchText.value.isEmpty
                    ? SliverToBoxAdapter(
                        child: buildStealDealsSection(context, height, width))
                    : SliverToBoxAdapter(child: SizedBox.shrink());
              }),
              Obx(() {
                return homecontroller.searchText.value.isEmpty
                    ? SliverToBoxAdapter(
                        child: _buildmainthings(context, height, width))
                    : SliverToBoxAdapter(child: SizedBox.shrink());
              }),
              /*  Obx(() {
                return homecontroller.searchText.value.isEmpty
                    ? SliverToBoxAdapter(child: _buildTodaysOffers(context, height, width))
                    : SliverToBoxAdapter(child: SizedBox.shrink());
              }),*/

              Obx(() {
                final search = homecontroller.searchText.value;

                if (search.isEmpty) {
                  // 🔹 User is NOT searching → return category blocks as a SliverList
                  return SliverToBoxAdapter(
                      child: _buildTodaysOffers(context, height, width));
                } else {
                  // 🔹 User IS searching → return single SliverToBoxAdapter with search results
                  return SliverToBoxAdapter(
                      child: _buildSearchResults(context, height, width));
                }
              }),

              // SliverToBoxAdapter(child: Divider(color: Colors.black.withOpacity(0.2),thickness: 0.7,)),
              /*   Obx(() {
                final search = homecontroller.searchText.value;
          
                if (search.isEmpty) {
                  // 🔹 User is NOT searching → return category blocks as a SliverList
                  return SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        {'categoryLabel': 'Meat', 'cateId': '57e5fe64-37f3-4308-b07e-0db129c161e6'},
                        {'categoryLabel': 'Vegetables', 'cateId': '10a4d1e8-e27d-4c98-b54f-5dd3ba8fbd49'},
                        {'categoryLabel': 'Fruits', 'cateId': 'ea9e87c7-bd54-4682-9a7d-41447b083ca1'},
          
                        {'categoryLabel': 'Sauses & Seasoning', 'cateId': 'dab3818e-2568-410f-97bc-ae298e7abb07'},
                        {'categoryLabel': 'Packeing Materials', 'cateId': 'db5a59e9-4716-4249-9e66-1425fa11a043'},
                        {'categoryLabel': 'Frozen & Bakery', 'cateId': '833319f3-4707-4a7b-bc85-7e65e17716b0'},
                        {'categoryLabel': 'Grocery', 'cateId': '13423892-aaaa-4af6-9242-b1b6ded151a7'},
                      ].map((data) => _buildFruits(context, height, width, data)).toList(),
                    ),
                  );
                } else {
                  // 🔹 User IS searching → return single SliverToBoxAdapter with search results
                  return SliverToBoxAdapter(child: _buildSearchResults(context, height, width));
                }
              }),*/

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
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, double height, double width) {
    GlobalKey _buttonKey = GlobalKey();
    return Container(
      width: width,
      padding: EdgeInsets.only(bottom: height * 0.0), // responsive
      decoration: ShapeDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(height * 0.03),
            bottomRight: Radius.circular(height * 0.03),
          ),
        ),
      ),
      child: Column(
        // mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Container(color: Colors.black,height: height*0.035,),
          // Header Section
          Container(
            width: double.infinity,
            height: height * 0.082, // responsive height
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.012,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: width * 0.6,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'CLUCK & ',
                              style: GoogleFonts.lexendDeca(
                                color: const Color(0xFF1EBDE7),
                                fontSize: height * 0.024,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: 'EGG',
                              style: GoogleFonts.lexendDeca(
                                color: const Color(0xFFFD8319),
                                fontSize: height * 0.024,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // SizedBox(height: height*0.005,),
                    // SizedBox(
                    //   width: width * 0.6,
                    //   child: Row(
                    //     children: [
                    //       Text(
                    //         'No Location',
                    //         style: TextStyle(
                    //           color: Colors.white,
                    //           fontSize: height * 0.016,
                    //           fontFamily: 'Gilroy',
                    //           fontWeight: FontWeight.w400,
                    //         ),
                    //         overflow: TextOverflow.ellipsis,
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
                GestureDetector(
                  key: _buttonKey,
                  onTap: () {
                    appcontroller.selectedMenu.value = 3;
                  },
                  child: Container(
                    width: height * 0.055,
                    height: height * 0.055,
                    padding: EdgeInsets.all(height * 0.007),
                    decoration: ShapeDecoration(
                      color: const Color.fromARGB(255, 239, 239, 239),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(height * 0.027),
                      ),
                    ),
                    child: Icon(
                      Icons.person_outline,
                      color: Colors.black,
                      size: height * 0.025,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar Section
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0,
            ),
            child: Container(
              width: width,
              height: height * 0.055,
              padding: EdgeInsets.symmetric(horizontal: width * 0.02),
              decoration: ShapeDecoration(
                color: const Color.fromARGB(255, 239, 239, 239),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(height * 0.015),
                ),
              ),
              child: Row(
                children: [
                  // Search icon
                  Padding(
                    padding: EdgeInsets.only(right: width * 0.02),
                    child: SvgPicture.asset(
                      'assets/images/home/search.svg',
                      width: height * 0.022,
                      height: height * 0.022,
                    ),
                  ),

                  // Search text field
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        homecontroller.searchText.value =
                            value.toLowerCase().trim();
                        print(homecontroller.searchText.value);
                      },
                      style: TextStyle(
                        fontSize: height * 0.017,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search "meat"',
                        hintStyle: TextStyle(
                          color: const Color(0xFF6D6D6D),
                          fontSize: height * 0.017,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        isCollapsed:
                            true, // <-- important for vertical alignment
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAppBarNew(BuildContext context, double height, double width) {
    GlobalKey _buttonKey = GlobalKey();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0xFF020F1D),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        width: width,
        decoration: ShapeDecoration(
          color: const Color(0xFF020F1D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(height * 0.03),
              bottomRight: Radius.circular(height * 0.03),
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          // 👇 Use this trick to slightly pull content upward
          minimum: EdgeInsets.only(top: height * 0.005),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: height * 0.012, // slightly reduced
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  height: height * 0.08, // was 0.09, reduced to pull content up
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.04,
                    vertical: height * 0.008, // reduced from 0.012
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // App name
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'CLUCK & ',
                              style: GoogleFonts.lexendDeca(
                                color: const Color(0xFF1EBDE7),
                                fontSize: height * 0.024,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: 'EGG',
                              style: GoogleFonts.lexendDeca(
                                color: const Color(0xFFFD8319),
                                fontSize: height * 0.024,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Profile button
                      GestureDetector(
                        key: _buttonKey,
                        onTap: () {
                          appcontroller.selectedMenu.value = 3;
                        },
                        child: Container(
                          width: height * 0.052,
                          height: height * 0.052,
                          padding: EdgeInsets.all(height * 0.007),
                          decoration: ShapeDecoration(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(height * 0.027),
                            ),
                          ),
                          child: Icon(
                            Icons.person_outline,
                            color: Colors.black,
                            size: height * 0.024,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Bar Section
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.04,
                    vertical: height * 0.010, // reduced gap below
                  ),
                  child: Container(
                    width: width,
                    height: height * 0.055,
                    padding: EdgeInsets.symmetric(horizontal: width * 0.02),
                    decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(height * 0.015),
                      ),
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: width * 0.02),
                          child: SvgPicture.asset(
                            'assets/images/home/search.svg',
                            width: height * 0.022,
                            height: height * 0.022,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              homecontroller.searchText.value =
                                  value.toLowerCase().trim();
                            },
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search "meat"',
                              hintStyle: TextStyle(
                                color: const Color(0xFF6D6D6D),
                                fontSize: height * 0.017,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildElectronics(BuildContext context, var height, var width) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 24, 8, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 0, bottom: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Electronics',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                      color: Color.fromRGBO(51, 51, 51, 1),
                      fontSize: 17,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.bold,
                      height: 1.1428571428571428),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: height * 0.016,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: height * 0.016,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  width: width * 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: height * 0.19,
                        width: width * 0.44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                child:
                                    Image.asset("assets/images/doughmixer.png"),
                                height: height * 0.13,
                                width: width * 0.29,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "10%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.green),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "ADD",
                                    style: TextStyle(
                                      color: Color.fromRGBO(11, 144, 97, 1),
                                      fontWeight: FontWeight.w600,
                                      fontSize: height * 0.016,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      Text(
                        'Stainless Steel Dough Mixer',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 11,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      /* Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('1kg', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),),
                            Spacer(),
                            Text('Option', textAlign: TextAlign.left, style: GoogleFonts.inter(
                                color: Color.fromRGBO(31, 121, 211, 1),

                                fontSize: 10,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                      ),
                      SizedBox(height: height*0.006,),*/
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '4.4',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                color: Color.fromRGBO(25, 25, 25, 1),
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          SvgPicture.asset(
                            "assets/images/Star_light.svg",
                            height: 13,
                          ),
                          SizedBox(
                            width: width * 0.01,
                          ),
                          Text(
                            '(21,002)',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.w300,
                                height: 1),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Row(
                        children: [
                          Text(
                            "₹3189",
                            style: TextStyle(
                              fontSize: height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: width * 0.02),
                          Text(
                            "₹4199",
                            style: TextStyle(
                              fontSize: height * 0.014,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: height * 0.006,
                      ),
                      Text(
                        '20k+ bought in past month',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            fontSize: 12,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: height * 0.016,
          ),
        ],
      ),
    );
  }

  Widget _buildTodaysOffers(BuildContext context, var height, var width) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('All Products',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),

          // observe both product list and selected category
          Obx(() {
            final productList = homecontroller.firstProductList;
            final selectedCategory = appcontroller.selCategoryKey.value;

            // filter by category if not "all"
            final filteredList = selectedCategory == "all"
                ? productList
                : productList
                    .where(
                        (product) => product['category_id'] == selectedCategory)
                    .toList();
            print(filteredList.length);

            if (filteredList.isEmpty) {
              return Center(
                child: Text(
                  'No products found',
                  style: GoogleFonts.lexendDeca(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              );
            }

            return HorizontalProductList(
              products: filteredList,
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              homecontroller: homecontroller,
              cartController: cartcontroller,
              controller: controller,
              onProductTap: (product) {
                Get.to(() => ProductDetailsScreen(), arguments: product);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSearchResults(
      BuildContext context, double height, double width) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Search Results",
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold, fontSize: height * 0.022)),
          SizedBox(height: 12),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream:
                homecontroller.getAllProductsStream(), // fetches all products
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text("No products found"));
              }

              final query = homecontroller.searchText.value.toLowerCase();
              final filtered = snapshot.data!.where((product) {
                final name =
                    (product['title']['en'] ?? '').toString().toLowerCase();
                return name.contains(query);
              }).toList();

              if (filtered.isEmpty) {
                return Center(child: Text("No matching products"));
              }

              return GridView.builder(
                itemCount: filtered.length,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  final product = filtered[index];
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
                                    errorBuilder: (_, __, ___) => Image.asset(
                                        'assets/refrigerator.png',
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
                                          fontSize: height * 0.012,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                // ADD / Quantity
                                // ADD / Quantity
                                Positioned(
                                  bottom: 0, // small inset from bottom
                                  right: 0, // small inset from right
                                  child: Obx(() => homecontroller.isInCart(
                                          product['sku']?.toString() ?? '')
                                      ? QuantitySelector2(
                                          index,
                                          product,
                                          product['sku']?.toString() ?? '',
                                          homecontroller.getQuantity(
                                              product['sku']?.toString() ?? ''),
                                        )
                                      : InkWell(
                                          onTap: () {
                                            // (isoutofstock)?
                                            //snackBarMsg("Cannot Add Now"):
                                            controller.addToCart(
                                                product, context);
                                            homecontroller
                                                .getProductIdsFromCart();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryGreen,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              "ADD",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: height * 0.014,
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
                            style: GoogleFonts.lexendDeca(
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
                                (s) =>
                                    (s as Map<String, dynamic>)['price'] ==
                                    productPrice,
                                orElse: () => {},
                              );

                              /*   final isOutOfStock = matchingStock.isNotEmpty &&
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
*/

                              // ✅ Stock available → show delivery info
                              return StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('delivery_schedules')
                                    .where('product_ids',
                                        arrayContains: product['id'])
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
                                  String? deliveryMessage;

                                  for (var doc in snapshot.data!.docs) {
                                    final data =
                                        doc.data() as Map<String, dynamic>;

                                    final orderStart =
                                        data['order_start'] as String;
                                    final orderEnd =
                                        data['order_end'] as String;
                                    final deliveryTime =
                                        (data['delivery_time'] ?? "") as String;
                                    final offset =
                                        data['delivery_day_offset'] as int;

                                    final startParts = orderStart.split(':');
                                    final endParts = orderEnd.split(':');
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

                                    if (now.isAfter(startTime) &&
                                        now.isBefore(endTime)) {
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

                                      String formatTime(String time) {
                                        try {
                                          if (time.isEmpty) return "";
                                          final parts = time.split(':');
                                          if (parts.length < 2) return time;
                                          int hour = int.parse(parts[0].trim());
                                          int minute =
                                              int.parse(parts[1].trim());
                                          final isPM = hour >= 12;
                                          final displayHour =
                                              (hour % 12 == 0) ? 12 : hour % 12;
                                          final displayMinute =
                                              minute.toString().padLeft(2, '0');
                                          final suffix = isPM ? "PM" : "AM";
                                          return "$displayHour:$displayMinute $suffix";
                                        } catch (e) {
                                          return time;
                                        }
                                      }

                                      final formattedTime =
                                          formatTime(deliveryTime);

                                      if (offset == 0) {
                                        try {
                                          final deliveryParts =
                                              deliveryTime.split(':');
                                          if (deliveryParts.length >= 2) {
                                            final deliveryDateTime = DateTime(
                                              now.year,
                                              now.month,
                                              now.day,
                                              int.parse(
                                                  deliveryParts[0].trim()),
                                              int.parse(
                                                  deliveryParts[1].trim()),
                                            );

                                            final diff = deliveryDateTime
                                                .difference(now);
                                            if (diff.isNegative) {
                                              deliveryMessage =
                                                  "Delivering soon";
                                            } else {
                                              final hours = diff.inHours;
                                              final minutes =
                                                  diff.inMinutes % 60;
                                              deliveryMessage =
                                                  "${hours}h ${minutes}m";
                                            }
                                          }
                                        } catch (e) {
                                          // Handle parsing error silently
                                        }
                                      } else if (offset == 1) {
                                        deliveryMessage =
                                            "Tomorrow $formattedTime";
                                      } else {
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
                                        deliveryMessage =
                                            "${deliveryDate.day} $month, $weekday  $formattedTime";
                                      }
                                      break;
                                    }
                                  }

                                  if (deliveryMessage == null) {
                                    return const SizedBox.shrink();
                                  }

                                  return Text(
                                    deliveryMessage,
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
                                  fontSize: height * 0.018,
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
                                    fontSize: height * 0.015,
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
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFruits(
      BuildContext context, var height, var width, var categoryDetails) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: homecontroller.fetchProductsByCategory(categoryDetails['cateId']),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final allProducts = snapshot.data ?? [];

        // No products → no padding, no gap
        if (allProducts.isEmpty) {
          return SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Obx(() {
                return homecontroller.searchText.value.isEmpty
                    ? Padding(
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
                                fontWeight: FontWeight.bold,
                                height: 1.14,
                              ),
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
                      )
                    : SizedBox.shrink();
              }),
              Obx(() {
                final query = homecontroller.searchText.value;
                final filteredProducts = query.isEmpty
                    ? allProducts
                    : allProducts.where((product) {
                        final name = (product['title']['en'] ?? '')
                            .toString()
                            .toLowerCase();
                        return name.contains(query);
                      }).toList();

                if (filteredProducts.isEmpty && query.isNotEmpty) {
                  return SizedBox.shrink();
                }

                return HorizontalProductList(
                  products: filteredProducts,
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  homecontroller: homecontroller,
                  cartController: cartcontroller,
                  controller: controller,
                  onProductTap: (product) {
                    //   Get.to(() => ProductDetailsScreen(), arguments: product);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  String get _selectAllItemImage {
    final value = appcontroller.selectedCategoryText.value;

    if (value == 'Fashion and apparel') {
      return 'assets/icons/all_items.png';
    } else if (value == 'Food and beverages (specialty/food gifts)') {
      return 'assets/icons/all_items3.png';
    } else if (value == 'Electronics and tech accessories') {
      return 'assets/icons/all_items2.png';
    }

    // default fallback
    return 'assets/icons/all_items4.png';
  }

  Widget _buildmainthings(BuildContext context, var height, var width) {
    return Obx(() {
      // +1 for "All"
      final totalCategories = homecontroller.categoryList.length + 1;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 8, 8, 0),
                  child: Text("Category",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Horizontal scroll section
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: List.generate(totalCategories, (index) {
                  bool isAll = index == 0;
                  String? title = isAll
                      ? "All"
                      : homecontroller.categoryList[index - 1].title;
                  String? categoryId = isAll
                      ? "all"
                      : homecontroller.categoryList[index - 1].category_id;
                  String imgUrl = isAll
                      ? _selectAllItemImage // ✅ Local asset for "All"
                      : homecontroller.categoryList[index - 1].img;

                  bool isSelected = appcontroller.selCategoryKey.value ==
                          categoryId ||
                      (isAll && appcontroller.selCategoryKey.value == "all");

                  return GestureDetector(
                    onTap: () {
                      appcontroller.selCategoryKey.value = categoryId ?? "all";
                      print(appcontroller.selCategoryKey.value);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        children: [
                          Container(
                            width: height * 0.09,
                            height: height * 0.09,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? Theme.of(context)
                                      .primaryColor
                                      .withValues(alpha: 0.2)
                                  : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: isAll
                                  ? Image.asset(
                                      // ✅ Local image for first category
                                      imgUrl,
                                      fit: BoxFit.cover,
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: imgUrl,
                                      fit: BoxFit.cover,
                                      errorWidget:
                                          (context, error, stackTrace) {
                                        return Image.asset(
                                          'assets/refrigerator.png',
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                            ),
                          ),
                          SizedBox(height: height * 0.007),
                          title != 'All'
                              ? Text(
                                  title.length > 10
                                      ? '${title.substring(0, 10)}...'
                                      : title,
                                  style: GoogleFonts.lexendDeca(
                                    fontSize: height * 0.015,
                                    color: isSelected
                                        ? AppColors.primaryGreen
                                        : Colors.black,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                  textAlign: TextAlign.center,
                                )
                              : const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  );
                }),
              )),
        ],
      );
    });
  }

  // PREVIOUSLY BOUGHT SECTION
  Widget previouslyBoughtSection(BuildContext context, var height, var width) {
    var productData = [
      {
        "img": "assets/images/home/frame4.png",
        "brand": "HAPPY CULTURES",
        "name": "great sleep awaits",
        "currentPrice": "₹189",
        "originalPrice": "₹199",
        "discount": "53% off",
        "purchaseCount": "20+ bought in past month",
        "rating": "4.3",
      },
      {
        "img": "assets/images/home/stove.png",
        "brand": "HAPPY CULTURES",
        "name": "great sleep awaits",
        "currentPrice": "₹189",
        "originalPrice": "₹199",
        "discount": "53% off",
        "purchaseCount": "20+ bought in past month",
        "rating": "4.3",
      },
      {
        "img": "assets/images/home/frame4.png",
        "brand": "HAPPY CULTURES",
        "name": "great sleep awaits",
        "currentPrice": "₹189",
        "originalPrice": "₹199",
        "discount": "53% off",
        "purchaseCount": "20+ bought in past month",
        "rating": "4.3",
      },
      {
        "img": "assets/images/home/stove.png",
        "brand": "HAPPY CULTURES",
        "name": "great sleep awaits",
        "currentPrice": "₹189",
        "originalPrice": "₹199",
        "discount": "53% off",
        "purchaseCount": "20+ bought in past month",
        "rating": "4.3",
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "PREVIOUSLY BOUGHT",
                style: GoogleFonts.inter(
                  fontSize: height * 0.018,
                  fontWeight: FontWeight.w500,
                  color: Color(0xff333333),
                ),
              ),
              Text(
                "VIEW ALL",
                style: GoogleFonts.inter(
                  fontSize: height * 0.014,
                  color: Color(0xff666666),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: height * 0.32,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: 12),
            itemCount: productData.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Container(
                  width: width * 0.45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product image with rating and add button overlay
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              height: 135,
                              width: 135,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                                child: Image.asset(
                                  "${productData[index]['img']}",
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          // Rating badge
                          Positioned(
                            bottom: 8,
                            left: 8,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 2),
                                  Text(
                                    "${productData[index]['rating']}",
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Add to cart button
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Color(0xFFF4BA8E),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                "ADD",
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Product details
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Brand name
                            Text(
                              "${productData[index]['brand']}",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                color: Color(0xff808080),
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 2),
                            // Product name
                            Text(
                              "${productData[index]['name']}",
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xff333333),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            // Price information
                            Row(
                              children: [
                                Text(
                                  "${productData[index]['currentPrice']}",
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "${productData[index]['originalPrice']}",
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    decoration: TextDecoration.lineThrough,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "${productData[index]['discount']}",
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            // Purchase history
                            Text(
                              "${productData[index]['purchaseCount']}",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget bestsellerSection(BuildContext context, var height, var width) {
    // Category data with appropriate labels from the design
    var categoryData = [
      {"img": "assets/images/home/fruits.png", "text": "Grocery and veggies"},
      {
        "img": "assets/images/home/equipements.png",
        "text": "Restaurant equipments",
      },
      {"img": "assets/images/home/fruits.png", "text": "Vegetables and fruits"},
      {"img": "assets/images/home/fruits.png", "text": "Onions and cereals"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 28, 12, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "BEST SELLING",
                style: GoogleFonts.inter(
                  fontSize: height * 0.018,
                  fontWeight: FontWeight.w500,
                  color: Color(0xff333333),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.arrow_forward, size: 20, color: Color(0xff666666)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          "${categoryData[index]['img']}",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Category text at bottom
                      Positioned(
                        bottom: 10,
                        left: 10,
                        right: 10,
                        child: Text(
                          "${categoryData[index]['text']}",
                          style: GoogleFonts.outfit(
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildStealDealsSection(context, height, width) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('T_banners').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          ));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          // No banners → return nothing
          return const SizedBox.shrink();
        }

        final banners = snapshot.data!.docs;
        print("Banners : ${banners.length}");

        return Container(
          // decoration: BoxDecoration(gradient: LinearGradient(
          //     begin: AlignmentGeometry.topCenter,
          //     end: AlignmentGeometry.bottomCenter,
          //     //     colors: [
          //     //   Color.fromARGB(255, 19, 20, 20),
          //     //   Color.fromARGB(255, 9, 82, 52),
          //     //   Color.fromARGB(255, 19, 20, 20)
          //     // ])),
          //     colors: [Color(0xFFE4F0DA), Colors.white])),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // OffersCarousel(banners: banners),
              SizedBox(
                height: height * 0.18,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: banners.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final imgUrl = banners[index]['img'] ?? '';
                    return buildStealDealCard2(imgUrl);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildStealDealCard2(String imgUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: CachedNetworkImage(
        imageUrl: imgUrl,
        width: 280,
        height: 150,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => const Icon(Icons.error),
      ),
    );
    // return  Padding(
    //               padding: const EdgeInsets.only(right: 16.0),
    //               child: ClipRRect(
    //                 borderRadius: const BorderRadius.all(
    //                   Radius.circular(12.0 * 2),
    //                 ),
    //                 child:
    //    Padding(
    //               padding: const EdgeInsets.only(right: 16.0),
    //               child: ClipRRect(
    //                 borderRadius: const BorderRadius.all(
    //                   Radius.circular(12.0 * 2),
    //                 ),
    //                 // child: NetworkImageWithLoader(widget.images[index]),
    //                 child: ClipRRect(
    //     borderRadius: BorderRadius.all(Radius.circular(16.0)),
    //     child: CachedNetworkImage(
    //       fit: BoxFit.cover,
    //       imageUrl: imgUrl,
    //       imageBuilder: (context, imageProvider) => Container(
    //         decoration: BoxDecoration(
    //           image: DecorationImage(
    //             image: imageProvider,
    //             fit: BoxFit.cover,
    //           ),
    //         ),
    //       ),
    //       errorWidget: (context, url, error) => const Icon(Icons.error),
    //     ),
    //   )

    //               ),
    //             )
    //               ),
    //             );

    // version 0

    // return ClipRRect(
    //   borderRadius: BorderRadius.circular(12),
    //   child: SizedBox(
    //     width: 280,

    //     child: Image.network(
    //       imgUrl,
    //       fit: BoxFit.contain, // fills the container, keeps dimensions consistent
    //       loadingBuilder: (context, child, loadingProgress) {
    //         if (loadingProgress == null) return child;
    //         return Container(
    //           color: Colors.grey[200],
    //           child: const Center(child: CircularProgressIndicator()),
    //         );
    //       },
    //       errorBuilder: (context, error, stackTrace) {
    //         return Container(
    //           color: Colors.grey[300],
    //           child: const Center(
    //             child: Icon(Icons.broken_image, size: 40, color: Colors.black45),
    //           ),
    //         );
    //       },
    //     ),
    //   ),
    // );
  }

  Widget buildStealDealCard(String imgUrl) {
    return Container(
      width: 280,
      height: 154,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFABA8E), Color(0xFFCFF2FC)],
        ),
      ),
      child: Stack(
        children: [
          // Text on the left
          const Positioned(
            left: 20,
            top: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Limited time\noffer',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'offer upto 70%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          // Banner Image from Firestore
          Positioned(
            right: 0,
            bottom: 0,
            child: Image.network(
              imgUrl,
              width: 220,
              height: 170,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Icon(Icons.shopping_basket,
                      size: 60, color: Colors.black38),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 2. Utensils and Cookware Section Widget

  Widget buildUtensilsAndCookwareSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: const Text(
            'UTENSILS & COOKWARE',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Vegetables and\nfruits',
                  ),
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Dairy products',
                  ),
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Grains and\ncereals',
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Vegetables and\nfruits',
                  ),
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Dairy products',
                  ),
                  buildCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/pink.png',
                    label: 'Grains and\ncereals',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCategoryCircle({
    required String imagePath,
    required String backgroundImagePath,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: AssetImage(backgroundImagePath),
              fit: BoxFit.cover,
            ),
          ),
          // Overlay the main image on top
          child: Center(
            child: Image.asset(
              imagePath,
              width: 50,
              height: 50,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.white,
                    size: 24,
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // 3. Grocery and Kitchen Section Widget
  Widget buildGroceryAndKitchenSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'GROCERY & KITCHEN',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Vegetables and\nfruits',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Dairy\nproducts',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Grains and\ncereals',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Meat and\npoultry',
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Vegetables and\nfruits',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Dairy\nproducts',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/fruits.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Grains and\ncereals',
                  ),
                  buildKitchenCategoryCircle(
                    imagePath: 'assets/images/home/cereals.png',
                    backgroundImagePath: 'assets/images/home/grey.png',
                    label: 'Meat and\npoultry',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildKitchenCategoryCircle({
    required String imagePath,
    required String backgroundImagePath,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: AssetImage(backgroundImagePath),
              fit: BoxFit.cover,
            ),
          ),
          // Overlay the main image on top
          child: Center(
            child: Image.asset(
              imagePath,
              width: 50,
              height: 50,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.white,
                    size: 24,
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget shopByStore(BuildContext context, var height, var width) {
    // Category data with appropriate labels from the design
    var categoryData = [
      {"img": "assets/images/home/fruits.png", "text": "Grocery and veggies"},
      {
        "img": "assets/images/home/equipements.png",
        "text": "Restaurant equipments",
      },
      {"img": "assets/images/home/fruits.png", "text": "Vegetables and fruits"},
      {"img": "assets/images/home/fruits.png", "text": "Onions and cereals"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 28, 12, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "SHOP BY STORE",
                style: GoogleFonts.inter(
                  fontSize: height * 0.018,
                  fontWeight: FontWeight.w500,
                  color: Color(0xff333333),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.arrow_forward, size: 20, color: Color(0xff666666)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          "${categoryData[index]['img']}",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Category text at bottom
                      Positioned(
                        bottom: 10,
                        left: 10,
                        right: 10,
                        child: Text(
                          "${categoryData[index]['text']}",
                          style: GoogleFonts.outfit(
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // First Steal Deals Section - Happy Cultures Cards
  Widget buildStealDealsHappyCulturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'STEAL DEALS: LIMITED UNITS ONLY',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Container(
          height: 360,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildHappyCulturesCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/pink2.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12), // Gap between cards
                  buildHappyCulturesCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/pink2.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12),
                  buildHappyCulturesCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/pink2.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Happy Cultures Card Widget
  Widget buildHappyCulturesCard({
    required String imagePath,
    required String title,
    required String description,
    required String price,
    required String originalPrice,
    required String discount,
    String backgroundImagePath = 'assets/images/home/pink_background.png',
  }) {
    return Container(
      width: 220, // Fixed width as per specs
      height: 360, // Fixed height as per specs
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Area with Background and Main Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              width: 220, // Image width as per specs
              height: 270, // Image height as per specs
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImagePath),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Image.asset(
                  imagePath,
                  width:
                      160, // Adjust size as needed for the main product image
                  height: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported,
                      color: Colors.white,
                      size: 40,
                    );
                  },
                ),
              ),
            ),
          ),
          // Product Details
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      price,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      originalPrice,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      discount,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Second Steal Deals Section - Footwear Banner
  Widget buildStealDealsFootwearSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'STEAL DEALS: LIMITED UNITS ONLY',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Container(
          height: 332, // Fixed height as per specs
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/footwear.png',
                  ),
                  SizedBox(width: 12), // Gap between banners
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/footwear.png',
                  ),
                  SizedBox(width: 12),
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/footwear.png',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Third Steal Deals Section - Protronics Banner
  Widget buildStealDealsProtronicsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'STEAL DEALS: LIMITED UNITS ONLY',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Container(
          height: 332, // Fixed height as per specs
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/protronics.png',
                  ),
                  SizedBox(width: 12), // Gap between banners
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/protronics.png',
                  ),
                  SizedBox(width: 12),
                  buildPromotionalBanner(
                    imagePath: 'assets/images/home/protronics.png',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Promotional Banner Widget for the second and third sections
  Widget buildPromotionalBanner({required String imagePath}) {
    return Container(
      width: 280, // Fixed width as per specs
      height: 332, // Fixed height as per specs
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 280,
              height: 332,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: Colors.grey,
                  size: 40,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget todaysEditSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(
            "TODAY’S EDIT: EXCLUSIVE DEALS UNLOCKED",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: List.generate(2, (index) => _productCard())),
        ),
      ],
    );
  }

  Widget _productCard() {
    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            "IN SPOTLIGHT",
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          Image.asset(
            "assets/images/home/frame4.png", // Replace with your asset
            height: 100,
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("HAPPY CULTURES", style: TextStyle(fontSize: 10)),
                Text(
                  "mini rechargeable flashlight",
                  style: TextStyle(fontSize: 12),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text("₹189", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Text(
                      "₹199",
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget mostLovedBrandsSection(BuildContext context) {
    final brandLogos = [
      "assets/images/home/asaya.png",
      "assets/images/home/redtape.png",
      "assets/images/home/asaya.png",
      "assets/images/home/asaya.png",
      "assets/images/home/redtape.png",
      "assets/images/home/asaya.png",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
          child: Text(
            "Brands related to your search",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: brandLogos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 1, // This doesn't need to be exact now
            ),
            itemBuilder: (context, index) {
              return AspectRatio(
                aspectRatio: 1.5, // width : height
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(
                          12.0), // adjust this to control image size
                      child: Image.asset(
                        brandLogos[index],
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildmostLovedBrandsSection2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'MOST LOVED BRANDS',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        Container(
          height: 360,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildMostLovedCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12), // Gap between cards
                  buildMostLovedCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue2.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12),
                  buildMostLovedCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMostLovedCard({
    required String imagePath,
    required String title,
    required String description,
    required String price,
    required String originalPrice,
    required String discount,
    String backgroundImagePath = 'assets/images/home/pink_background.png',
  }) {
    return Container(
      width: 220,
      height: 360,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Area with Background and Main Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              width: 220,
              height: 270,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImagePath),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Image.asset(
                  imagePath,
                  width: 160,
                  height: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported,
                      color: Colors.white,
                      size: 40,
                    );
                  },
                ),
              ),
            ),
          ),
          // Product Details
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      price,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      originalPrice,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      discount,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget gadgetCentralSection() {
    return Container(
      width: 360,
      height: 450,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFAF5D38), Color(0xFFD7A362)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 20,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gadget',
                  style: GoogleFonts.cinzel(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'central',
                  style: GoogleFonts.cinzel(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // Wire image
          Positioned(
            top: 0,
            right: 0,
            child: Image.asset(
              'assets/images/home/wire.png',
              width: 120,
              height: 120,
            ),
          ),

          Positioned(
            top: 75,
            left: 20,
            right: 0,
            bottom: 0,
            child: buildgadgetCentralWidget(),
          ),
        ],
      ),
    );
  }

  Widget buildgadgetCentralWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12),
        Container(
          height: 360,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildgadgetCentralCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12), // Gap between cards
                  buildgadgetCentralCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue2.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                  SizedBox(width: 12),
                  buildgadgetCentralCard(
                    imagePath:
                        'assets/images/home/frame4.png', // Main product image
                    backgroundImagePath:
                        'assets/images/home/blue.png', // Background image
                    title: 'HAPPY CULTURES',
                    description: 'great sleep awaits',
                    price: '₹189',
                    originalPrice: '₹199',
                    discount: '5% off',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildgadgetCentralCard({
    required String imagePath,
    required String title,
    required String description,
    required String price,
    required String originalPrice,
    required String discount,
    String backgroundImagePath = 'assets/images/home/pink_background.png',
  }) {
    return Container(
      width: 220,
      height: 290,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Area with Background and Main Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              width: 220,
              height: 200,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(backgroundImagePath),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Image.asset(
                  imagePath,
                  width: 160,
                  height: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.image_not_supported,
                      color: Colors.white,
                      size: 40,
                    );
                  },
                ),
              ),
            ),
          ),
          // Product Details
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      price,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      originalPrice,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      discount,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildpinkBannerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SizedBox(height: 12),
        Container(
          height: 154, // Fixed height as per specs
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildPinkBanner(
                    imagePath: 'assets/images/home/pink_poster.png',
                  ),
                  SizedBox(width: 12), // Gap between banners
                  buildPinkBanner(
                    imagePath: 'assets/images/home/pink_poster.png',
                  ),
                  SizedBox(width: 12),
                  buildPinkBanner(
                    imagePath: 'assets/images/home/pink_poster.png',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPinkBanner({required String imagePath}) {
    return Container(
      width: 280,
      height: 154,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          // errorBuilder: (context, error, stackTrace) {
          //   return Container(
          //     width: 280,
          //     height: 154,
          //     decoration: BoxDecoration(
          //       color: Colors.grey.shade200,
          //       borderRadius: BorderRadius.zero,
          //     ),

          //   );
          // },
        ),
      ),
    );
  }

  Widget buildsavingsBannerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 154,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  buildsavingsBanner(
                    imagePath: 'assets/images/home/saved189.png',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildsavingsBanner({required String imagePath}) {
    return Container(
      width: 328,
      height: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: Image.asset(imagePath, fit: BoxFit.cover),
      ),
    );
  }

  Widget recommendedSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: "RECOMMENDED" + Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECOMMENDED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: Colors.black87,
                ),
              ),
              Icon(
                Icons.more_vert,
                size: 18,
                color: Colors.grey[700],
              ), // Replace with image if needed
            ],
          ),

          // Grid of cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            physics: NeverScrollableScrollPhysics(),
            childAspectRatio: 158 / 240,
            children: List.generate(6, (index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 158,
                    height: 180,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/home/grey.png',
                        ), // Background
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/home/frame4.png', // Foreground
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'HAPPY CULTURES',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'great sleep awaits',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        '₹189',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '₹399',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '53% off',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget recommendedSection2(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECOMMENDED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Icon(Icons.more_vert, size: 18, color: Colors.grey[700]),
            ],
          ),
          SizedBox(height: 12),

          // Grid
          GridView.builder(
            itemCount: 9,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.62, // Increased height per item
            ),
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 105,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/home/grey.png'),
                        fit: BoxFit.cover,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/home/frame4.png',
                        width: 80,
                        height: 80,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'HAPPY CULTURES',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    'great sleep awaits',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹189',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '₹399',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '53% off',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showPopupAboveButton(BuildContext context, GlobalKey key) {
    final RenderBox renderBox =
        key.currentContext!.findRenderObject() as RenderBox;
    final Size size = renderBox.size;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;
    final double popupWidth = screenWidth * 0.2;

    double popupLeft = offset.dx + size.width - popupWidth;

    if (popupLeft + popupWidth > screenWidth) {
      popupLeft = screenWidth - popupWidth - 10;
    }

    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          overlayEntry?.remove();
        },
        child: Stack(
          children: [
            Positioned(
              top: offset.dy + size.height + 5,
              left: popupLeft,
              child: GestureDetector(
                onTap: () {
                  overlayEntry?.remove();
                  authcontroller.logout(context);
                  Get.offAll(() => LoginScreen());
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    color: Colors.black,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Logout",
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: height * 0.02,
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
    );

    Overlay.of(context).insert(overlayEntry);
  }
}

class AppUpdateChecker {
  static Future<void> checkForUpdate(
    BuildContext context, {
    required String androidUrl,
    required String iosUrl,
  }) async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero, // always fetch latest for testing
      ));
      await remoteConfig.fetchAndActivate();

      final latestVersion = remoteConfig.getString('latest_version');
      final forceUpdate = remoteConfig.getBool('force_update');
      print(forceUpdate);

      final info = await PackageInfo.fromPlatform();
      final currentVersion = info.version;

      if (_isNewVersionAvailable(currentVersion, latestVersion)) {
        final storeUrl = Platform.isIOS ? iosUrl : androidUrl;
        if (forceUpdate) {
          print("sss");
          _showForceUpdateDialog(context, storeUrl, latestVersion);
        } else {
          print("noo");
          _showOptionalUpdateDialog(context, storeUrl, latestVersion);
        }
      }
    } catch (e) {
      debugPrint('Error checking update: $e');
    }
  }

  static bool _isNewVersionAvailable(String current, String latest) {
    final currentParts = current.split('.').map(int.parse).toList();
    final latestParts = latest.split('.').map(int.parse).toList();
    for (int i = 0; i < latestParts.length; i++) {
      if (i >= currentParts.length || latestParts[i] > currentParts[i])
        return true;
      if (latestParts[i] < currentParts[i]) return false;
    }
    return false;
  }

  // 🔹 Force update dialog — cannot be dismissed
  static void _showForceUpdateDialog(
      BuildContext context, String storeUrl, String latestVersion) {
    showDialog(
      context: context,
      barrierDismissible: false, // cannot tap outside
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return PopScope(
          canPop: false, // disable back button
          child: AlertDialog(
            title: const Text('Update Required'),
            content: Text(
              'A new version ($latestVersion) is available. Please update to continue using the app.',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  final uri = Uri.parse(storeUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: const Text('Update Now'),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔹 Optional update dialog — can be dismissed
  static void _showOptionalUpdateDialog(
      BuildContext context, String storeUrl, String latestVersion) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Available'),
          content: Text(
            'A new version ($latestVersion) of the app is available. Would you like to update now?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
            TextButton(
              onPressed: () async {
                final uri = Uri.parse(storeUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
                Navigator.of(context).pop();
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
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

class QuantitySelector2 extends StatefulWidget {
  final int index;
  final dynamic item;
  final int count;
  final String sku;

  const QuantitySelector2(this.index, this.item, this.sku, this.count,
      {Key? key})
      : super(key: key);

  @override
  QuantitySelectorState2 createState() => QuantitySelectorState2();
}

class QuantitySelectorState2 extends State<QuantitySelector2> {
  int _quantity = 1;
  final homecontroller = Get.find<HomePageController>();

  void _increment() => setState(() => _quantity++);
  void _decrement() =>
      setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1);

  @override
  Widget build(BuildContext context) {
    print(
        '🔵 Building QuantitySelector2 for item ${widget.item['id']}... product ${widget.sku} with count ${widget.count}');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        border: Border.all(color: AppColors.primaryGreen),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              if (widget.count >= 2) {
                final sku = widget.sku;
                _decrement();
                await _updateQuantity(widget.sku, -1);
              } else {
                final sku = widget.sku;
                _decrement();
                await _removeItem(widget.sku);
              }
              await controller.fetchCartItems();
              await controller.fetchFees();
              await controller.fetchCartItems();
              await homecontroller.getProductIdsFromCart();
            },
            child: const Icon(Icons.remove, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            '${widget.count}',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () async {
              final sku = widget.sku;
              _increment();
              await _updateQuantity(widget.sku, 1);
              await controller.fetchCartItems();
              await controller.fetchFees();
              await controller.fetchCartItems();
              await homecontroller.getProductIdsFromCart();
            },
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  /// 🔹 Helper: update quantity (+1 or -1)
  Future<void> _updateQuantity(String productId, int change) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      // Guest → update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];
      List items = cartData.map((e) => jsonDecode(e)).toList();

      for (var item in items) {
        if (item['sku'] == productId) {
          item['count'] = (item['count'] ?? 1) + change;
          if (item['count'] < 1) item['count'] = 1;
        }
      }

      await prefs.setStringList(
          'guest_cart', items.map((e) => jsonEncode(e)).toList());
    } else {
      // Logged-in → update Firestore
      if (change > 0) {
        await homecontroller.incrementCountForHome(productId);
      } else {
        await homecontroller.decrementCountForHome(productId);
      }
    }
  }

  /// 🔹 Helper: remove item completely
  Future<void> _removeItem(String productId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      // 🧭 Guest → remove from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getStringList('guest_cart') ?? [];
      List items = cartData.map((e) => jsonDecode(e)).toList();

      print('🟡 Removing item (guest) => $productId');
      items.removeWhere((item) => item['sku'] == productId);
      guestcartsize.value -= 1;
      if (guestcartsize.value < 0) guestcartsize.value = 0;

      // ✅ Save updated cart
      await prefs.setStringList(
          'guest_cart', items.map((e) => jsonEncode(e)).toList());

      // 🔍 Now check for linked free products
      print('🔍 Checking for free offers after removing $productId (guest)...');
      await _removeLinkedFreeOffersGuest(items, prefs);
    } else {
      // 🧭 Logged-in → remove from Firestore
      print('🟡 Removing item (logged-in) => $productId');
      await homecontroller.deleteItemFromCartById(productId);

      // 🔍 Now check for linked free products in Firestore cart
      print(
          '🔍 Checking for free offers after removing $productId (logged-in)...');
      await _removeLinkedFreeOffersFirestore(uid);
    }
  }

  /// 🧩 For guest carts (SharedPreferences)
  Future<void> _removeLinkedFreeOffersGuest(
      List currentItems, SharedPreferences prefs) async {
    try {
      for (var item in currentItems) {
        if (item['is_free'] == true && item['free_offer_id'] != null) {
          final offerId = item['free_offer_id'];
          print('🟠 Checking free item linked to offer $offerId (guest)...');

          final offerSnap = await FirebaseFirestore.instance
              .collection('P_FreeOffers')
              .doc(offerId)
              .get();

          if (!offerSnap.exists) continue;

          final offer = offerSnap.data()!;
          final targetType = offer['target_type'];
          final targetProducts =
              (offer['target_product_ids'] ?? []).cast<String>();

          bool shouldRemove = false;

          if (targetType == 'all') {
            shouldRemove = true;
          } else {
            // Remove if no main eligible product remains
            final stillHasMain = currentItems.any((ci) =>
                ci['is_free'] != true && targetProducts.contains(ci['uuid']));
            shouldRemove = !stillHasMain;
          }

          if (shouldRemove) {
            print('🟥 Removing free product (guest) for offer $offerId');
            currentItems.removeWhere((ci) =>
                ci['is_free'] == true && ci['free_offer_id'] == offerId);
            await prefs.setStringList(
                'guest_cart', currentItems.map((e) => jsonEncode(e)).toList());
          }
        }
      }
    } catch (e) {
      print('⚠️ Error while checking guest free offers: $e');
    }
  }

  /// 🧩 For logged-in Firestore carts
  /// 🧩 For logged-in Firestore carts (array version)
  Future<void> _removeLinkedFreeOffersFirestore(String uid) async {
    try {
      final cartRef = FirebaseFirestore.instance.collection('cart').doc(uid);
      final snapshot = await cartRef.get();

      if (!snapshot.exists) return;
      List<dynamic> cartItems = snapshot.data()?['cart_items'] ?? [];

      // Step 1️⃣: Fetch all active free offers
      final offerSnap = await FirebaseFirestore.instance
          .collection('P_FreeOffers')
          .where('active', isEqualTo: true)
          .get();

      print('📦 Checking ${offerSnap.docs.length} active free offers...');

      for (var doc in offerSnap.docs) {
        final offer = doc.data();
        final offerId = offer['id'];
        final targetType = offer['target_type'];
        final targetProducts =
            (offer['target_product_ids'] ?? []).cast<String>();

        bool shouldRemove = false;

        if (targetType == 'all') {
          shouldRemove = true;
        } else {
          // Check if any eligible main product still remains
          final stillHasMain = cartItems.any((ci) =>
              ci['is_free'] != true && targetProducts.contains(ci['id']));
          shouldRemove = !stillHasMain;
        }

        if (shouldRemove) {
          print('🟥 Removing free product(s) linked to offer: $offerId');
          cartItems.removeWhere(
              (ci) => ci['is_free'] == true && ci['free_offer_id'] == offerId);
        }
      }

      // ✅ Update Firestore after all removals
      await cartRef.update({'cart_items': cartItems});
    } catch (e) {
      print(
          '⚠️ Error while checking Firestore free offers (array version): $e');
    }
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final double height;
  final double width;
  final dynamic homecontroller;
  final dynamic cartController;
  final dynamic controller;
  final VoidCallback? onTap;

  const ProductCard({
    Key? key,
    required this.product,
    required this.height,
    required this.width,
    required this.homecontroller,
    this.cartController,
    this.controller,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width * 0.4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: height * 0.17,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    Center(child: Image.network(product['img'] ?? "")),
                    product['discount_percent'] != null
                        ? Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen,
                                borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(8)),
                              ),
                              child: Text(
                                "${product['discount_percent']}%\nOFF",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: height * 0.013,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        : SizedBox.shrink(),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Obx(() {
                        return homecontroller.isInCart(product['sku'])
                            ? QuantitySelector2(
                                0,
                                product,
                                product['sku'],
                                homecontroller.getQuantity(product['sku']),
                              )
                            : InkWell(
                                onTap: () {
                                  controller.addToCart(product, context);
                                  homecontroller.getProductIdsFromCart();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                        color: AppColors.primaryGreen),
                                    borderRadius: BorderRadius.circular(8),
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
                              );
                      }),
                    ),
                  ],
                ),
              ),
              SizedBox(height: height * 0.008),
              Text(
                product['title']['en'] ?? 'NA',
                textAlign: TextAlign.left,
                //maxLines: 1,
                // overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
              SizedBox(height: height * 0.006),
              Row(
                children: [
                  Text(
                    "₹${product['price'] ?? ''}",
                    style: TextStyle(
                      fontSize: height * 0.017,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: width * 0.02),
                  product['strike_price'] != null
                      ? Text(
                          "₹${product['strike_price']}",
                          style: TextStyle(
                            fontSize: height * 0.017,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
              SizedBox(height: height * 0.004),
            ],
          ),
        ),
      ),
    );
  }
}
