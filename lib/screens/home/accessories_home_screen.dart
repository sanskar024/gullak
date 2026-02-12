import '../products/accessories_product_detail_screen.dart';
import '../../widgets/marquee_banner.dart';
import '../../controllers/store_name_controller.dart';
import '../../controllers/homepage_controller.dart';
import 'home_menu.dart';
import '../../accessories/accessories_config.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AccessoriesHomeScreen extends StatelessWidget {
  const AccessoriesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomePageController>();
    final appController = Get.find<AppScreenController>();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: homeController.getAllProductsStream(),
      builder: (context, snapshot) {
        final allProducts = snapshot.data ?? [];
        final activeFilter = appController.currentThemeFilter.toLowerCase();

        final filteredProducts = allProducts.where((p) {
          if (activeFilter == 'all' || activeFilter.isEmpty) return true;

          final theme = (p['theme'] ?? '').toString().toLowerCase();
          final storeType = (p['store_type'] ?? '').toString().toLowerCase();
          final category = (p['category'] ?? '').toString().toLowerCase();
          final categoryId = (p['category_id'] ?? '').toString().toLowerCase();
          final title = (p['title'] is Map
                  ? (p['title']['en'] ?? '')
                  : (p['title'] ?? ''))
              .toString()
              .toLowerCase();

          // 1. Primary Match: Match by specific metadata tags if they exist
          bool hasTags = theme.isNotEmpty ||
              storeType.isNotEmpty ||
              category.isNotEmpty ||
              categoryId.isNotEmpty;

          if (hasTags) {
            return (theme.isNotEmpty &&
                    (theme.contains(activeFilter) ||
                        activeFilter.contains(theme))) ||
                (storeType.isNotEmpty &&
                    (storeType.contains(activeFilter) ||
                        activeFilter.contains(storeType))) ||
                (category.isNotEmpty &&
                    (category.contains(activeFilter) ||
                        activeFilter.contains(category))) ||
                (categoryId.isNotEmpty &&
                    (categoryId.contains(activeFilter) ||
                        activeFilter.contains(categoryId)));
          }

          // 2. Fallback Match: Only match by title if the product has no rich metadata tags
          return title.contains(activeFilter);
        }).toList();

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildTopAnnouncement(),
                _buildHeroSection(),
                _buildSectionHeader("NEW YEAR PICKS", "UNDER ₹300",
                    showViewAll: true),
                _buildProductGrid(filteredProducts.take(4).toList()),
                _buildSacredRudrakshaBanner(),
                _buildDivineCategoriesSection(),
                _buildSectionHeader("", "Divine Collection", showViewAll: true),
                _buildProductGrid(filteredProducts.skip(4).toList()),
                _buildFreeRudrakshaBanner(),
                _buildSpiritualUniverseSection(),
                _buildPowerOfRudrakshaBanner(),
                _buildTestimonialSection(),
                _buildInstagramSection(),
                _buildFooterFeatures(),
                _buildBottomFooter(),
                const SizedBox(height: 40),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            backgroundColor: Colors.white,
            mini: true,
            child: const Icon(Icons.arrow_upward, color: Colors.black),
          ),
        );
      },
    );
  }

  Widget _buildTopAnnouncement() {
    return const MarqueeBanner(
      text: "Order Now | Get Flat ₹50/- Discount on 1st Order | Hurry Up!!",
    );
  }

  Widget _buildHeroSection() {
    return GestureDetector(
      onTap: () => Get.to(() => AccessoriesProductDetailScreen(
          product: AccessoriesConfig.under300Products[0])),
      child: SizedBox(
        width: double.infinity,
        height: 320,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              "assets/images/accessories/image_1526x858_68.jpg",
              width: double.infinity,
              height: 320,
              fit: BoxFit.cover,
            ),
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0),
                child: Container(
                  color: Colors.black
                      .withValues(alpha: 0.2), // Subtle dark tint for contrast
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Dakshis Spiritual World",
                    style: GoogleFonts.bodoniModa(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      "Siddhi / Energized",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Not Just a Product, A Divine Connection",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String subtitle, String title,
      {bool showViewAll = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Colors.black54,
              ),
            ),
          if (subtitle.isNotEmpty) const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.bodoniModa(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (showViewAll)
                TextButton(
                  onPressed: () {
                    Get.snackbar("Notice", "Viewing all $title",
                        snackPosition: SnackPosition.BOTTOM);
                  },
                  child: Text(
                    "View all",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.black54,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final storeNameController = Get.find<StoreNameController>();
    return AppBar(
      automaticallyImplyLeading: false,
      title: Obx(() => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              storeNameController.storeName.value,
              style: GoogleFonts.bodoniModa(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                letterSpacing: 1,
              ),
              maxLines: 1,
            ),
          )),
      centerTitle: true,
      actions: const [
        Icon(Icons.search, color: Colors.black),
        SizedBox(width: 16),
        Icon(Icons.shopping_bag_outlined, color: Colors.black),
        SizedBox(width: 16),
      ],
      backgroundColor: Colors.white,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: Colors.black.withValues(alpha: 0.05)),
      ),
    );
  }

  // Categories data
  static const List<Map<String, dynamic>> _divineCategories = [
    {
      'name': 'Divine Karungali',
      'count': 24,
      'image': 'assets/images/accessories/Divine_Karungali.png',
    },
    {
      'name': 'Divine Rudraksha',
      'count': 20,
      'image': 'assets/images/accessories/Divine_Rudraksha.png',
    },
    {
      'name': 'Divine Necklace',
      'count': 31,
      'image': 'assets/images/accessories/Divine_Necklace.png',
    },
    {
      'name': 'Divine Bracelet',
      'count': 19,
      'image': 'assets/images/accessories/Divine_Bracelet.png',
    },
  ];

  Widget _buildProductGrid(List<Map<String, dynamic>> products) {
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Text(
            "No products found for this category",
            style: GoogleFonts.inter(color: Colors.grey),
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.58,
        crossAxisSpacing: 12,
        mainAxisSpacing: 20,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _buildProductCardNew(products[index]);
      },
    );
  }

  Widget _buildProductCardNew(Map<String, dynamic> product) {
    // Robust field mapping
    final String title = product['title'] is Map
        ? (product['title']['en'] ?? product['title']['hi'] ?? 'No Name')
        : (product['title'] ?? product['name'] ?? 'No Name');

    final String imageUrl = product['img'] ?? product['image'] ?? '';
    final double salePrice = double.tryParse(
            (product['sale_price'] ?? product['salePrice'] ?? 0).toString()) ??
        0;
    final double regularPrice = double.tryParse(
            (product['regular_price'] ?? product['regularPrice'] ?? 0)
                .toString()) ??
        0;
    final int discount =
        int.tryParse((product['discount'] ?? 0).toString()) ?? 0;

    return GestureDetector(
      onTap: () =>
          Get.to(() => AccessoriesProductDetailScreen(product: product)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Container(color: Colors.grey[100]),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : Image.asset(
                          imageUrl.isNotEmpty
                              ? imageUrl
                              : 'assets/app_logo/app_logo.png',
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.image_not_supported),
                        ),
                ),
                if (discount > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      color: Colors.black.withValues(alpha: 0.8),
                      child: Text(
                        "Save $discount%",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      Get.snackbar("Added", "$title added to cart",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.white,
                          colorText: Colors.black);
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.zero,
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        "Add to cart",
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "DAKSHIS",
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.black54,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (salePrice > 0)
                Text(
                  "Rs. ${salePrice.toInt()}.00",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (regularPrice > salePrice) ...[
                const SizedBox(width: 8),
                Text(
                  "Rs. ${regularPrice.toInt()}.00",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.black38,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSacredRudrakshaBanner() {
    return GestureDetector(
      onTap: () => Get.to(() => AccessoriesProductDetailScreen(
          product: AccessoriesConfig.divineCollectionProducts[2])),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.zero,
              child: Image.asset(
                "assets/images/accessories/image_1526x847_70.png",
                width: double.infinity,
                height: 280,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Sacred Rudraksha",
                    style: GoogleFonts.bodoniModa(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Carry divine protection, peace, and spiritual energy in every bead",
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivineCategoriesSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Shop by Category",
            style: GoogleFonts.bodoniModa(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Get.snackbar("Explore", "Shop all categories",
                  snackPosition: SnackPosition.BOTTOM);
            },
            child: Text(
              "Shop all",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.black54,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _divineCategories.length,
              itemBuilder: (context, index) {
                return _buildCategoryCard(_divineCategories[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> category) {
    return GestureDetector(
      onTap: () {
        Get.snackbar("Category", "Opening ${category['name']}",
            snackPosition: SnackPosition.BOTTOM);
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.zero,
                    child: Image.asset(
                      category['image'],
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.black.withValues(alpha: 0.2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              category['name'],
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "${category['count']} products",
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreeRudrakshaBanner() {
    return GestureDetector(
      onTap: () => Get.to(() => AccessoriesProductDetailScreen(
          product: AccessoriesConfig.divineCollectionProducts[5])),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
        color: const Color(0xFFFDF8F3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Free Rudraksha Bead",
                    style: GoogleFonts.bodoniModa(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "on Every Order",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black, width: 1),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 12),
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero),
                    ),
                    child: Text(
                      "Shop now",
                      style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            ClipRRect(
              borderRadius: BorderRadius.zero,
              child: Image.asset(
                "assets/images/accessories/1_Mukhi_Rudraksha_-_Ek_Mukhi.png",
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpiritualUniverseSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Spiritual Universe",
            style: GoogleFonts.bodoniModa(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Explore Rudraksha malas, Karungali malas, and sacred jewelry crafted for peace, prosperity, and divine energy.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.black87,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: _buildSpiritualCard(
                    "Shop Now", "assets/images/accessories/COMBO.png"),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSpiritualCard(
                    "Shop now", "assets/images/accessories/Bracelet.png"),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSpiritualCard(
              "Shop Now", "assets/images/accessories/image_1526x847_69.png",
              isWide: true),
        ],
      ),
    );
  }

  Widget _buildSpiritualCard(String buttonText, String imageUrl,
      {bool isWide = false}) {
    // Map existing assets to specific products for navigation
    Map<String, dynamic> targetProduct = AccessoriesConfig.allProducts.first;
    if (imageUrl.contains('COMBO')) {
      targetProduct = AccessoriesConfig.divineCollectionProducts[1];
    } else if (imageUrl.contains('Bracelet')) {
      targetProduct = AccessoriesConfig.divineCollectionProducts[3];
    } else if (imageUrl.contains('image_1526x847_69')) {
      targetProduct = AccessoriesConfig.under300Products[0];
    }

    return Stack(
      alignment: Alignment.bottomLeft,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.zero,
          child: Image.asset(
            imageUrl,
            width: double.infinity,
            height: isWide ? 200 : 250,
            fit: BoxFit.cover,
          ),
        ),
        Container(
          width: double.infinity,
          height: isWide ? 200 : 250,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.5),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton(
            onPressed: () => Get.to(
                () => AccessoriesProductDetailScreen(product: targetProduct)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white, width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape:
                  const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            child: Text(
              buttonText,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPowerOfRudrakshaBanner() {
    return GestureDetector(
      onTap: () => Get.to(() => AccessoriesProductDetailScreen(
          product: AccessoriesConfig.divineCollectionProducts[2])),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              "assets/images/accessories/image_1526x847_70.png",
              width: double.infinity,
              height: 350,
              fit: BoxFit.cover,
            ),
            Container(
              height: 350,
              width: double.infinity,
              color: Colors.black.withValues(alpha: 0.5),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Power of Rudraksha",
                    style: GoogleFonts.bodoniModa(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Authentic, energized Rudraksha beads that connect you with ancient wisdom and divine protection.",
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 1),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero),
                    ),
                    child: Text(
                      "Read More",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestimonialSection() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF9F9F9), // Subtle light grey for minimalism
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
      margin: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Text(
            "Dakshis was born with a simple dream to make spirituality affordable for everyone. We bring the best quality Rudraksha, Karungali, and sacred jewelry at prices every devotee can trust.",
            textAlign: TextAlign.center,
            style: GoogleFonts.bodoniModa(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "At Dakshis, you don't just wear ornaments, you carry blessings, faith, and positivity.",
            textAlign: TextAlign.center,
            style: GoogleFonts.bodoniModa(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 40),
          Container(
            height: 1,
            width: 40,
            color: Colors.black,
          ),
          const SizedBox(height: 20),
          Text(
            "ANIKET, FOUNDER OF DAKSHIS.",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstagramSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 16),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            "COMMUNITY & FAITH",
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                color: Color(0xFF967241)),
          ),
          const SizedBox(height: 16),
          Text(
            "Follow our journey",
            style: GoogleFonts.bodoniModa(
                fontSize: 36, fontWeight: FontWeight.w700, height: 1),
          ),
          const SizedBox(height: 8),
          Text(
            "@DAKSHIS.COM_",
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 40),
          // Instagram Style Grid
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    "assets/images/accessories/Divine_Necklace.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    "assets/images/accessories/Divine_Rudraksha.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    "assets/images/accessories/Divine_Bracelet.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterFeatures() {
    return Container(
      color: const Color(0xFFFAF9F8), // Soft Warm White
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildPromiseItem(Icons.verified_outlined, "Verified Source",
                    "100% Authentic Beads"),
                _buildPromiseDivider(),
                _buildPromiseItem(Icons.local_shipping_outlined, "Divine Reach",
                    "Express Worldwide Shipping"),
                _buildPromiseDivider(),
                _buildPromiseItem(Icons.history_edu_outlined, "Sacred Craft",
                    "Ancient Energizing Method"),
                _buildPromiseDivider(),
                _buildPromiseItem(Icons.shield_outlined, "Secure Payment",
                    "Encrypted Transactions"),
              ],
            ),
          ),
          const SizedBox(height: 80),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Icon(Icons.favorite, color: Color(0xFF967241), size: 24),
                const SizedBox(height: 24),
                Text(
                  "Crafted with Devotion",
                  style: GoogleFonts.bodoniModa(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Every piece at Dakshis is handled with spiritual care,\nensuring it brings peace and protection to your home.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.black45,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromiseItem(IconData icon, String title, String subtitle) {
    return Container(
      width: 160,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1A1A1A), size: 24),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.black38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromiseDivider() {
    return Container(
      height: 40,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.black.withValues(alpha: 0.05),
    );
  }

  Widget _buildSectionDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: const Color(0xFFE5DED5))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "🕉",
            style: TextStyle(color: const Color(0xFF967241), fontSize: 20),
          ),
        ),
        Expanded(child: Divider(color: const Color(0xFFE5DED5))),
      ],
    );
  }

  Widget _buildFeatureItemLight(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF967241), size: 28),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.bodoniModa(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.black45,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomFooter() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Column(
        children: [
          Text(
            "DAKSHIS",
            style: GoogleFonts.bodoniModa(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "SPIRITUAL WORLD",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: const Color(0xFF967241),
            ),
          ),
          const SizedBox(height: 50),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 30,
            runSpacing: 16,
            children: [
              _footerLinkMinimal("REFUND"),
              _footerLinkMinimal("PRIVACY"),
              _footerLinkMinimal("TERMS"),
              _footerLinkMinimal("SHIPPING"),
              _footerLinkMinimal("CONTACT"),
            ],
          ),
          const SizedBox(height: 60),
          Divider(color: Colors.black.withValues(alpha: 0.05)),
          const SizedBox(height: 24),
          Text(
            "© 2026, DAKSHIS. ALL RIGHTS RESERVED.",
            style: GoogleFonts.inter(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: Colors.black26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerLinkMinimal(String text) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: Colors.black54,
        ),
      ),
    );
  }
}
