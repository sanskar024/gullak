import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/screens/home/jewellery2_product_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

class Jewellery2ProductListingScreen extends StatelessWidget {
  final String categoryName;
  final HomePageController homeController = Get.find<HomePageController>();

  Jewellery2ProductListingScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    // 1. Find the category ID from the controller's loaded list
    // We try to find a category whose title matches the passed name (case-insensitive)
    final categoryModel = homeController.categoryList.firstWhereOrNull(
      (cat) => (cat.title ?? '').toLowerCase() == categoryName.toLowerCase(),
    );

    final String? categoryId = categoryModel?.category_id;
    // print("Category Found: ${categoryModel?.title}, ID: $categoryId"); // Debug

    // 2. Select the appropriate stream
    // If we found an ID, use the direct database query.
    // If not (e.g. hardcoded category that doesn't exist in DB exactly), fallback to text search.
    Stream<List<Map<String, dynamic>>> productStream;
    if (categoryId != null && categoryId.isNotEmpty) {
      productStream = homeController.fetchProductsByCategory(categoryId);
    } else {
      productStream = homeController.getAllProductsStream();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Ionicons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          categoryName.toUpperCase(),
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Ionicons.options_outline, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: productStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading products"));
          }

          var products = snapshot.data ?? [];

          // 3. Fallback Filtering if no Category ID was found
          // If we had to load ALL products, we must filter them client-side
          if (categoryId == null || categoryId.isEmpty) {
            products = products.where((p) {
              final theme = (p['theme'] ?? '').toString().toLowerCase();
              final title = (p['title'] is Map
                      ? (p['title']['en'] ?? '')
                      : (p['title'] ?? ''))
                  .toString()
                  .toLowerCase();
              return theme == 'jewellery' &&
                  title
                      .contains(categoryName.toLowerCase().replaceAll('s', ''));
            }).toList();
          }

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Ionicons.diamond_outline,
                      size: 48, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "No pieces found in $categoryName",
                    style: GoogleFonts.inter(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.52,
              crossAxisSpacing: 16,
              mainAxisSpacing: 32,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return _buildProductCard(products[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final title = (product['title'] is Map
            ? (product['title']['en'] ?? '')
            : (product['title'] ?? ''))
        .toString();
    final price = "â‚¹${product['price'] ?? '0'}";
    final imageUrl = product['img'] ?? '';
    final subtitle = product['desc'] ?? 'Jewellery';

    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image Container
          GestureDetector(
            onTap: () {
              Get.to(() => Jewellery2ProductDetails(product: product));
            },
            child: Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF9F9F9),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                              child: Icon(Icons.image_not_supported,
                                  color: Colors.grey)),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Ionicons.heart_outline,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Details
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: const Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.grey[600],
              letterSpacing: 0.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            price,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}
