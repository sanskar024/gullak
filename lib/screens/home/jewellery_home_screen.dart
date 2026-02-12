import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import '../home/home_menu.dart';
import '../products/product_details_screen/category_product.dart';
import '../products/product_details_screen/category_product_modal.dart';
import 'jewellery_schemes_screen.dart';
import '../../controllers/store_name_controller.dart';
import '../../controllers/homepage_controller.dart';
import '../../models/category_model.dart';

class JewelleryHomeScreen extends StatefulWidget {
  const JewelleryHomeScreen({super.key});

  @override
  State<JewelleryHomeScreen> createState() => _JewelleryHomeScreenState();
}

class _JewelleryHomeScreenState extends State<JewelleryHomeScreen> {
  final appController = Get.find<AppScreenController>();
  final storeNameController = Get.put(StoreNameController());

  // Tanishq Brown/Maroon Color Scheme
  final Color _brownColor = const Color(0xFF7D4F38); // Brown for text/icons
  final Color _maroonColor = const Color(0xFF832729);
  final Color _goldColor = const Color(0xFFD4AF37);

  // Banner carousel page index
  int _currentBannerPage = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomePageController>();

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
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            toolbarHeight: 60,
            titleSpacing: -8,
            leading: IconButton(
              icon: Icon(Ionicons.menu_outline,
                  color: _maroonColor, size: 30), // Thinner menu icon
              splashRadius: 20,
              onPressed: () {},
            ),
            title: Obx(() => Text(
                  Get.find<StoreNameController>().storeName.value.toUpperCase(),
                  style: GoogleFonts.cinzel(
                    fontSize: 22,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 2.0,
                    color: _maroonColor,
                  ),
                )),
            centerTitle: false, // Left aligned
            actions: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Ionicons.storefront_outline,
                        color: _maroonColor, size: 24),
                    splashRadius: 20,
                    onPressed: () {},
                  ),
                  IconButton(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Ionicons.heart_outline,
                        color: _maroonColor, size: 24),
                    splashRadius: 20,
                    onPressed: () {},
                  ),
                  IconButton(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Ionicons.bag_handle_outline,
                        color: _maroonColor, size: 24),
                    splashRadius: 20,
                    onPressed: () {},
                  ),
                  IconButton(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    constraints: const BoxConstraints(),
                    icon: Icon(Ionicons.notifications_outline,
                        color: _maroonColor, size: 24),
                    splashRadius: 20,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.grey[300]!, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]),
                  child: Obx(() => TextField(
                        textAlignVertical: TextAlignVertical.center,
                        decoration: InputDecoration(
                          hintText:
                              'Search for jewellery on ${storeNameController.storeName.value}',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w300,
                            color: Colors.grey[500],
                          ),
                          prefixIcon: Icon(Ionicons.search_outline,
                              color: _maroonColor, size: 20),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Ionicons.camera_outline,
                                  color: _maroonColor, size: 22),
                              const SizedBox(width: 12),
                              Icon(Ionicons.mic_outline,
                                  color: _maroonColor, size: 22),
                              const SizedBox(width: 16),
                            ],
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      )),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // 1. Categories Row with Shadows
                SizedBox(
                  height: 145, // Adjusted height for shadowing without cutoff
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4), // Add vertical padding for shadow
                    children: [
                      _buildCategoryItem('Earrings',
                          'https://images.unsplash.com/photo-1535632787350-4e68ef0ac584?w=400'),
                      _buildCategoryItem('Pendants',
                          'https://images.unsplash.com/photo-1599643477877-530eb83abc8e?w=400'),
                      _buildCategoryItem('Gold Coins',
                          'https://i.pinimg.com/736x/e8/cf/9f/e8cf9f43291a086828506678b95e5381.jpg'),
                      _buildCategoryItem('Auspicious',
                          'https://i.pinimg.com/1200x/d6/02/b2/d602b258750e4ab885390abb9217aba5.jpg'),
                      _buildCategoryItem('Mangalsutras',
                          'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=400'),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 2. Hero Banner: Season of Style with 6 DOTS
                SizedBox(
                  height: 340, // Reduced height as requested
                  child: Stack(
                    children: [
                      // Light Background
                      Positioned.fill(
                        child: Container(
                          color:
                              const Color(0xFFFAF7F2), // Light Cream Background
                          child: Stack(
                            children: [
                              // Background Pattern/Texture (Subtle)
                              Positioned(
                                top: 20,
                                left: 40,
                                child: Icon(Icons.star,
                                    color: const Color(0xFFC78D63)
                                        .withOpacity(0.2),
                                    size: 20),
                              ),
                              Positioned(
                                top: 100,
                                right: 20,
                                child: Icon(Icons.star,
                                    color: const Color(0xFFC78D63)
                                        .withOpacity(0.2),
                                    size: 16),
                              ),
                              Positioned(
                                bottom: 100,
                                left: 10,
                                child: Icon(Icons.star,
                                    color: const Color(0xFFC78D63)
                                        .withOpacity(0.2),
                                    size: 24),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Main Content
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 25), // Reduced Top padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Logo Section (No Box)
                            Column(
                              children: [
                                Obx(() => Text(
                                      storeNameController.storeName.value
                                          .toUpperCase(),
                                      style: GoogleFonts.cinzel(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w400,
                                        color: _maroonColor, // Maroon color
                                        letterSpacing: 1.5,
                                      ),
                                    )),
                              ],
                            ),

                            const SizedBox(height: 30),

                            // Main Title
                            Text(
                              'Season Of Style \'25',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 36,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFFC78D63),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Description
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 50),
                              child: Text(
                                'From India\'s most loved designs that captured hearts, a tribute to the elegance and joy that defined the year.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Button
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC78D63),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 32, vertical: 12),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      2), // Sharper corners
                                ),
                              ),
                              child: Text(
                                'EXPLORE NOW',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Floating Product Images REMOVED

                      // 6 Pagination Dots at the bottom
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentBannerPage == index
                                    ? _maroonColor // Active dot - Maroon
                                    : Colors.grey[300], // Inactive dot
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 3. Header: Tanishq Special
                Center(
                  child: Column(
                    children: [
                      Obx(() => Text(
                            '${storeNameController.storeName.value} Special',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: _maroonColor,
                            ),
                          )),
                      const SizedBox(height: 4),
                      Text(
                        'Our top picks, just for you !',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 30), // Spacing before divider
                      // Scaled Divider below text
                      Transform.scale(
                        scale: 13.5, // "zoom in soo much"
                        child: Image.asset(
                          'assets/divider.png',
                          height: 15,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                                  width: 60,
                                  child: Divider(
                                      color: _maroonColor, thickness: 1)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // 4. Special Collections (Large Cards)
                SizedBox(
                  height: 280, // Increased height for larger cards
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      _buildSpecialCard(
                          'Floral Bloom',
                          'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?w=400',
                          'Explore'),
                      const SizedBox(width: 12),
                      _buildSpecialCard(
                          'Mangalsutras',
                          'https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=400',
                          'Explore'),
                      const SizedBox(width: 12),
                      _buildSpecialCard(
                          'Bridal Sets',
                          'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=400',
                          'Explore'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Pagination Dots for Special Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == 0
                            ? _maroonColor // Active dot
                            : Colors.grey[300], // Inactive dot
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // 5. Full Width Banner (Man Smiling)
                Container(
                  height: 380,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/image.png',
                        fit: BoxFit.cover,
                        alignment: const Alignment(
                            0, 0), // Move image up significantly
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFF5F0EB),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image,
                                    size: 60, color: Colors.grey[300]),
                                const SizedBox(height: 8),
                                Text('Banner Image',
                                    style: TextStyle(color: Colors.grey[400])),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // 6. Header: Diamond Best Sellers
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Diamond Best Sellers',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: _maroonColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Look at our diamond collection curated just for you',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.black87,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Transform.scale(
                        scale: 13.5,
                        child: Image.asset(
                          'assets/divider.png',
                          height: 15,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                                  width: 60,
                                  child: Divider(
                                      color: _maroonColor, thickness: 1)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Diamond Best Sellers Layout
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Top Big Card
                      Container(
                        height: 240,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFA0D8C8),
                              Color(0xFF80C8B5)
                            ], // Teal gradient
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Product Image (Left/Center)
                            Positioned(
                              left: -20,
                              bottom: 0,
                              top: 0,
                              child: Image.asset(
                                'assets/earring2.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                            // Content (Right)
                            Positioned(
                              right: 16,
                              top: 40,
                              bottom: 20,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Mock Tanishq Logo
                                  Text(
                                    'T',
                                    style: GoogleFonts.cinzel(
                                      fontSize: 32,
                                      color: Color(
                                          0xFF2C4A42), // Darker Teal/Green
                                    ),
                                  ),
                                  Obx(() => Text(
                                        storeNameController.storeName.value
                                            .toUpperCase(),
                                        style: GoogleFonts.cinzel(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2.0,
                                          color: Color(0xFF2C4A42),
                                        ),
                                      )),
                                  const SizedBox(height: 4),
                                  Text(
                                    '***', // Decorative dots
                                    style: TextStyle(
                                        color: Color(0xFF2C4A42), fontSize: 10),
                                  ),
                                  const Spacer(),
                                  // Explore Button
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        )
                                      ],
                                    ),
                                    child: Text(
                                      'Explore Our\nDiamond Bestsellers',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C4A42),
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                            // Corner Frames
                            Positioned(
                                top: 16,
                                left: 16,
                                child: _buildCorner(false, false)),
                            Positioned(
                                bottom: 16,
                                left: 16,
                                child: _buildCorner(false, true)),
                            Positioned(
                                top: 16,
                                right: 16,
                                child: _buildCorner(true, false)),
                            Positioned(
                                bottom: 16,
                                right: 16,
                                child: _buildCorner(true, true)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Bottom Two Cards
                      Row(
                        children: [
                          // Left Card: Earrings
                          Expanded(
                            child: _buildBestSellerSmallCard(
                              'Earrings',
                              'assets/earring3.png',
                              Color(0xFFC0E0D8), // Light Teal/Greenish
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Right Card: Rings
                          Expanded(
                            child: _buildBestSellerSmallCard(
                              'Rings',
                              'assets/ring.png',
                              Color(0xFFE8C0C8), // Light Pinkish
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // 6. Silver Collection (Red Banner)
                Image.asset(
                  'assets/BlessingsThatShineInSilver.png',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(height: 200, color: Colors.grey[200]),
                ),

                const SizedBox(height: 40),

                // 7. Header: Stunning Every Ear
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Stunning Every Ear',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: _maroonColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Look at our brand new earring collection just for you',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.black87,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Transform.scale(
                        scale: 13.5,
                        child: Image.asset(
                          'assets/divider.png',
                          height: 15,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                                  width: 60,
                                  child: Divider(
                                      color: _maroonColor, thickness: 1)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Stunning Banner Image
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/stunning.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 220,
                        color: const Color(0xFFF5F0EB),
                        child: Center(
                            child: Text('Stunning Collection',
                                style:
                                    GoogleFonts.playfairDisplay(fontSize: 20))),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                const SizedBox(height: 40),

                // 8. Header: Jewellery Plans
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Jewellery Plans',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: _maroonColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Less is more when it comes to jewellery, Tiny treasures with a big story.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.black87,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Transform.scale(
                        scale: 13.5,
                        child: Image.asset(
                          'assets/divider.png',
                          height: 15,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                                  width: 60,
                                  child: Divider(
                                      color: _maroonColor, thickness: 1)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Plans Buttons Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // InstaPay
                      Expanded(
                        child: Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Ionicons.card_outline,
                                  size: 40, color: _maroonColor),
                              const SizedBox(height: 12),
                              Text(
                                'InstaPay',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Open New Account
                      Expanded(
                        child: Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Ionicons.person,
                                  size: 40, color: _maroonColor),
                              const SizedBox(height: 12),
                              Text(
                                'Open New Account',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // 8. Footer Section
                Image.asset(
                  'assets/footermain.png',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(height: 200, color: Colors.grey[200]),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            backgroundColor: _maroonColor,
            child: const Icon(Ionicons.chatbubble_ellipses_outline,
                color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(String title, String imageUrl) {
    // Dynamic lookup from the controller's fetched categories
    final homeController = Get.find<HomePageController>();

    return GestureDetector(
      onTap: () {
        // Find the category object that matches the title
        final category = homeController.categoryList.firstWhereOrNull(
          (cat) => cat.title.toLowerCase() == title.toLowerCase(),
        );

        final String categoryId = category?.category_id ?? '';

        // Even if ID is empty for now, we show the splash and modal for consistency
        appController.selCategoryKey.value = categoryId;

        // Calculate top offset: StatusBar + AppBar Height (60) + Bottom Widget Height (60)
        double topOffset = MediaQuery.of(context).padding.top + 60 + 60;

        Get.bottomSheet(
          CategoryProductModal(
            categoryName: title,
            categoryId: categoryId,
            topOffset: topOffset,
          ),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.transparent,
          enterBottomSheetDuration: const Duration(milliseconds: 300),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        width: 105, // Reduced width for compact look
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.1), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Left aligned text
          children: [
            // Image Section
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[100],
                    child: Center(
                        child: Icon(Icons.image_not_supported,
                            size: 20, color: Colors.grey[300])),
                  ),
                ),
              ),
            ),
            // Text Section
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 10),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _maroonColor,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialCard(String title, String imageUrl, String buttonText) {
    return Container(
      width: 180, // Match Tanishq card width
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12), // Darker shadow
            blurRadius: 12, // More blur
            offset: const Offset(0, 6), // More vertical offset
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Image fills most of the card with minimal padding
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(6.0), // Minimal padding
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFFAF0F0), // Light pink fallback
                          child: Center(
                            child: Icon(Icons.diamond_outlined,
                                size: 40, color: Colors.grey[300]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Corner Frame Accents - Thinner
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                      width: 12, height: 0.5, color: Colors.grey[400]),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                      width: 0.5, height: 12, color: Colors.grey[400]),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                      width: 12, height: 0.5, color: Colors.grey[400]),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                      width: 0.5, height: 12, color: Colors.grey[400]),
                ),
                Positioned(
                  bottom: 36,
                  left: 12,
                  child: Container(
                      width: 12, height: 0.5, color: Colors.grey[400]),
                ),
                Positioned(
                  bottom: 36,
                  left: 12,
                  child: Container(
                      width: 0.5, height: 12, color: Colors.grey[400]),
                ),
                Positioned(
                  bottom: 36,
                  right: 12,
                  child: Container(
                      width: 12, height: 0.5, color: Colors.grey[400]),
                ),
                Positioned(
                  bottom: 36,
                  right: 12,
                  child: Container(
                      width: 0.5, height: 12, color: Colors.grey[400]),
                ),

                // Title inside the image area at bottom
                Positioned(
                  bottom: 10,
                  left: 8,
                  right: 8,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Explore Button Area - Compact
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border:
                  Border(top: BorderSide(color: Colors.grey[200]!, width: 0.5)),
            ),
            child: Text(
              buttonText,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: _maroonColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(bool isRight, bool isBottom) {
    return Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(
            border: Border(
          top: isBottom
              ? BorderSide.none
              : BorderSide(color: Colors.white70, width: 1),
          bottom: isBottom
              ? BorderSide(color: Colors.white70, width: 1)
              : BorderSide.none,
          left: isRight
              ? BorderSide.none
              : BorderSide(color: Colors.white70, width: 1),
          right: isRight
              ? BorderSide(color: Colors.white70, width: 1)
              : BorderSide.none,
        )));
  }

  Widget _buildBestSellerSmallCard(
      String title, String assetPath, Color bgColor) {
    return Container(
      height: 180,
      clipBehavior: Clip.antiAlias, // Clip image to corners
      decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: Offset(0, 4))
          ]),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(assetPath, fit: BoxFit.cover),
          ),
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                color: Color(0xFF5D4037),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Corner Frames
          Positioned(top: 12, left: 12, child: _buildCorner(false, false)),
          Positioned(bottom: 12, left: 12, child: _buildCorner(false, true)),
          Positioned(top: 12, right: 12, child: _buildCorner(true, false)),
          Positioned(bottom: 12, right: 12, child: _buildCorner(true, true)),
        ],
      ),
    );
  }

  Widget _buildProductFocusCard(String title, String imageUrl) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image:
            DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54]),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(8))),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style:
                GoogleFonts.libreBaskerville(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _goldColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _goldColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }
}
