import 'dart:async';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/screens/home/jewellery2_product_details.dart';
import 'package:HSCustomerDemo/screens/home/jewellery2_category_screen.dart';
import 'package:HSCustomerDemo/screens/gold_sip/gold_sip_home_screen.dart';
import 'package:HSCustomerDemo/screens/gold_sip/gold_schemes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import '../../widgets/feature_button.dart';

class Jewellery2HomeScreen extends StatefulWidget {
  const Jewellery2HomeScreen({super.key});

  @override
  State<Jewellery2HomeScreen> createState() => _Jewellery2HomeScreenState();
}

class _Jewellery2HomeScreenState extends State<Jewellery2HomeScreen> {
  final storeNameController = Get.put(StoreNameController());
  final homeController = Get.put(HomePageController());
  final appController = Get.find<AppScreenController>();
  final Color _primaryBlack = const Color(0xFF1A1A1A);

  // Scroll Controller to maintain scroll position

  // Scroll Controller to maintain scroll position
  final ScrollController _scrollController = ScrollController();

  // Products State
  String _selectedCategory = "ALL";

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  // Filter logic handled in StreamBuilder builder now
  void _filterProducts(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: Column(
          children: [
            SafeArea(bottom: false, child: const _RunningBanner()),
            Expanded(
              child: AppBar(
                primary: false,
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                automaticallyImplyLeading: false,
                title: Obx(() => Text(
                      storeNameController.storeName.value,
                      style: GoogleFonts.greatVibes(
                        fontSize: 32,
                        fontWeight: FontWeight.w400,
                        color: _primaryBlack,
                      ),
                    )),
                actions: [
                  IconButton(
                    icon: Icon(Ionicons.call_outline, color: _primaryBlack),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon:
                        Icon(Ionicons.bag_handle_outline, color: _primaryBlack),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: homeController.getAllProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading products"));
          }

          final allProducts = snapshot.data ?? [];

          // 1. Filter for Selected Theme/Source
          final activeFilter = appController.currentThemeFilter.toLowerCase();
          final productsByTheme = allProducts.where((p) {
            if (activeFilter == 'all' || activeFilter.isEmpty) return true;

            final theme = (p['theme'] ?? '').toString().toLowerCase();
            final storeType = (p['store_type'] ?? '').toString().toLowerCase();
            final category = (p['category'] ?? '').toString().toLowerCase();
            final categoryId =
                (p['category_id'] ?? '').toString().toLowerCase();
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

          // 2. Client-side Category Filtering
          final filteredProducts = productsByTheme.where((product) {
            if (_selectedCategory == "ALL") return true;

            final title = (product['title'] is Map
                    ? (product['title']['en'] ?? '')
                    : (product['title'] ?? ''))
                .toString()
                .toLowerCase();

            return title.contains(_selectedCategory.toLowerCase());
          }).toList();

          return SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                // 1. Cinematic Carousel - Hero Banner Section
                const CinematicCarousel(),

                // 2. Feature Buttons - 1-2-1 Bento Grid Layout
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      // Row 1: Shop Jewellery (Full Width)
                      SizedBox(
                        height: 72,
                        width: double.infinity,
                        child: FeatureButton(
                          title: "Shop Jewellery",
                          subtitle: "Explore our collections",
                          icon: Ionicons.diamond_outline,
                          onTap: () =>
                              Get.to(() => const Jewellery2CategoryScreen()),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Row 2: Gold SIP + Gold Schemes (2 items)
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 72,
                              child: FeatureButton(
                                title: "Gold SIP",
                                subtitle: "Invest monthly",
                                icon: Ionicons.wallet_outline,
                                onTap: () =>
                                    Get.to(() => const GoldSipHomeScreen()),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 72,
                              child: FeatureButton(
                                title: "Gold\nSchemes",
                                subtitle: "Save & earn",
                                icon: Ionicons.calendar_outline,
                                onTap: () =>
                                    Get.to(() => const GoldSchemesScreen()),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Row 3: Digital Gold (Full Width)
                      SizedBox(
                        height: 72,
                        width: double.infinity,
                        child: FeatureButton(
                          title: "Digital Gold",
                          subtitle: "Buy 24K pure gold online",
                          icon: Ionicons.cube_outline,
                          onTap: () => Get.snackbar(
                              "Coming Soon", "Digital Gold launching soon!"),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Filter/Count Section
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  decoration: BoxDecoration(
                      border: Border(
                    top: BorderSide(color: Colors.grey.shade100),
                    bottom: BorderSide(color: Colors.grey.shade100),
                  )),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("JEWELRY (${filteredProducts.length})",
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.black)),
                      Icon(Icons.tune, color: _primaryBlack, size: 20),
                    ],
                  ),
                ),

                // 4. Categories Tab
                Container(
                  height: 50,
                  margin: const EdgeInsets.only(bottom: 24),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 24),
                    children: [
                      "ALL",
                      "DIAMONDS",
                      "GOLD",
                      "PLATINUM",
                      "COLLECTIONS"
                    ].map((category) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        child: _buildTabItem(
                            category, _selectedCategory == category),
                      );
                    }).toList(),
                  ),
                ),

                // 5. Product Grid (Filtered & Interactive)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: filteredProducts.isEmpty
                      ? Container(
                          height: 200,
                          alignment: Alignment.center,
                          child: Text(
                              "No products found for $_selectedCategory",
                              style: GoogleFonts.inter(color: Colors.grey)),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio:
                                0.52, // Taller to prevent overflow
                            crossAxisSpacing: 16,
                            mainAxisSpacing:
                                32, // Spacing handled here, not in card margin
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return _buildProductCard(filteredProducts[index]);
                          },
                        ),
                ),
                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF25D366),
        child: const Icon(
          Ionicons.logo_whatsapp,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTabItem(String title, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF1A1A1A) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          color: isActive ? Colors.white : Colors.grey[600],
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final title = (product['title'] is Map
            ? (product['title']['en'] ?? '')
            : (product['title'] ?? ''))
        .toString();
    final price = "₹${product['price'] ?? '0'}";
    final imageUrl = product['img'] ?? '';
    final subtitle = product['desc'] ?? 'Jewellery'; // Simplified subtitle

    return Container(
      // Removed margin to let mainAxisSpacing handle gaps & fix overflow
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Left aligned aesthetic
        children: [
          // Image Container
          GestureDetector(
            onTap: () {
              Get.to(() => Jewellery2ProductDetails(product: product));
            },
            child: Container(
              height: 180, // Reduced height to fit in grid cell
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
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
                    child: GestureDetector(
                      onTap: () {
                        // Toggle like - in real app, update usage controller
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Ionicons.heart_outline,
                          size: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  // "New" Tag example
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                      ),
                      child: Text("NEW",
                          style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0)),
                    ),
                  )
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Details
          Text(
            title,
            textAlign: TextAlign.left,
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
            textAlign: TextAlign.left,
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
            textAlign: TextAlign.left,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: const Color(0xFF1A1A1A),
            ),
          ),

          const SizedBox(height: 12),

          // Action Button (Subtle Text Button)
          InkWell(
              onTap: () {
                Get.to(() => Jewellery2ProductDetails(product: product));
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("VIEW DETAILS",
                      style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5)),
                  const SizedBox(height: 2),
                  Container(
                      height: 1, width: 40, color: Colors.black) // Underline
                ],
              ))
        ],
      ),
    );
  }
}

class _RunningBanner extends StatefulWidget {
  const _RunningBanner();

  @override
  State<_RunningBanner> createState() => _RunningBannerState();
}

class _RunningBannerState extends State<_RunningBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final String _text =
      "Enjoy complimentary shipping & returns, secure payments, and exclusive online services.    ";

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 15));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: double.infinity,
      color: Colors.black,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return LayoutBuilder(builder: (context, constraints) {
            final textStyle = GoogleFonts.inter(
                fontSize: 11, color: Colors.white, fontWeight: FontWeight.w400);
            final textPainter = TextPainter(
              text: TextSpan(text: _text, style: textStyle),
              textDirection: TextDirection.ltr,
              maxLines: 1,
            )..layout();
            final textWidth = textPainter.width;

            return Stack(
              children: [
                Positioned(
                  left: -_controller.value * textWidth,
                  top: 0,
                  bottom: 0,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      children: List.generate(10, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 0),
                          child: Text(_text, style: textStyle),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            );
          });
        },
      ),
    );
  }
}

/// Premium Cinematic Carousel for Jewellery2 Home Screen
/// Features: Auto-scroll, Manual control, Cinematic 21:9 aspect ratio
class CinematicCarousel extends StatefulWidget {
  const CinematicCarousel({super.key});

  @override
  State<CinematicCarousel> createState() => _CinematicCarouselState();
}

class _CinematicCarouselState extends State<CinematicCarousel> {
  late PageController _pageController;
  Timer? _autoScrollTimer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  // Carousel images - using high-quality jewelry images
  final List<String> _carouselImages = [
    'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=1200&q=80', // Gold jewelry
    'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=1200&q=80', // Diamond rings
    'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=1200&q=80', // Elegant necklace
    'https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=1200&q=80', // Luxury jewelry
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_isUserInteracting && mounted) {
        int nextPage = _currentPage + 1;
        if (nextPage >= _carouselImages.length) {
          nextPage = 0;
        }
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _onUserInteractionStart() {
    _isUserInteracting = true;
    _autoScrollTimer?.cancel();
  }

  void _onUserInteractionEnd() {
    _isUserInteracting = false;
    // Restart auto-scroll after user interaction ends
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Cinematic aspect ratio: approximately 21:9 (2.33:1)
      // Using 21:10 for slightly more height visibility
      child: AspectRatio(
        aspectRatio: 21 / 10, // Cinematic widescreen ratio
        child: Stack(
          children: [
            // Page View for carousel
            GestureDetector(
              onPanDown: (_) => _onUserInteractionStart(),
              onPanEnd: (_) => _onUserInteractionEnd(),
              onPanCancel: () => _onUserInteractionEnd(),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _carouselImages.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  return _buildCarouselItem(index);
                },
              ),
            ),

            // Gradient overlay for text readability (optional luxury touch)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 60,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Elegant dot indicators
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _carouselImages.length,
                  (index) => _buildIndicator(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselItem(int index) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFF5F5F5), // Fallback background
      child: Image.network(
        _carouselImages[index],
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          // Elegant fallback for missing images
          return Container(
            color: const Color(0xFF1A1A1A),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Ionicons.diamond_outline,
                    size: 48,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'EXCLUSIVE COLLECTION',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      letterSpacing: 3,
                      color: Colors.white.withOpacity(0.7),
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIndicator(int index) {
    final bool isActive = index == _currentPage;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
    );
  }
}
