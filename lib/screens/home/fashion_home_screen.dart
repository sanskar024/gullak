import 'dart:async';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/screens/home/fashion_product_details.dart';
import 'package:HSCustomerDemo/kalki/cart/widgets/top_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../controllers/cart_controller.dart';
import '../carts/cart_screen.dart';
import 'home_menu.dart';

class FashionHomeScreen extends StatefulWidget {
  const FashionHomeScreen({super.key});

  @override
  State<FashionHomeScreen> createState() => _FashionHomeScreenState();
}

class _FashionHomeScreenState extends State<FashionHomeScreen> {
  final storeNameController = Get.put(StoreNameController());
  final homeController = Get.put(HomePageController());
  final cartController = Get.find<CartController>();
  final appController = Get.find<AppScreenController>();

  // Category key for this home screen
  static const String categoryKey = 'Fashion and apparel';

  // Scroll Controller
  final ScrollController _scrollController = ScrollController();

  // Selected Category
  String _selectedCategory = "ALL";

  // Search text
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          toolbarHeight: 35,
          flexibleSpace: const TopTextWidget(),
          bottom: AppBar(
            toolbarHeight: 70,
            leadingWidth: 50,
            leading: Padding(
              padding: const EdgeInsets.only(left: 10.0, top: 20, bottom: 20),
              child: IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Symbols.menu,
                    color: Colors.black,
                  )),
            ),
            title: Obx(() {
              // Get store name for the current active filter
              final currentKey = appController.currentThemeFilter;
              final storeName =
                  storeNameController.getStoreName(currentKey).toUpperCase();
              final spacedName = storeName.split('').join(' ');
              return Column(
                children: [
                  Text(spacedName,
                      style:
                          const TextStyle(fontSize: 26, color: Colors.black)),
                  Text(currentKey.toUpperCase(),
                      style:
                          const TextStyle(fontSize: 10, color: Colors.black)),
                ],
              );
            }),
            actions: [
              IconButton(
                  onPressed: () => _showSearchSheet(),
                  icon: const Icon(Symbols.search, color: Colors.black)),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Symbols.shopping_bag, color: Colors.black),
                    onPressed: () => appController.selectedMenu.value = 4,
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Obx(() => cartController.cartItems.isNotEmpty
                        ? Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${cartController.cartItems.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : const SizedBox.shrink()),
                  ),
                ],
              ),
            ],
            backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          ),
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: homeController.getAllProductsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.black));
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
              final storeType =
                  (p['store_type'] ?? '').toString().toLowerCase();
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
              // Search filter
              if (_searchText.isNotEmpty) {
                final title = (product['title'] is Map
                        ? (product['title']['en'] ?? '')
                        : (product['title'] ?? ''))
                    .toString()
                    .toLowerCase();
                final desc = (product['desc'] ?? '').toString().toLowerCase();
                if (!title.contains(_searchText.toLowerCase()) &&
                    !desc.contains(_searchText.toLowerCase())) {
                  return false;
                }
              }

              // Category filter
              if (_selectedCategory == "ALL") return true;

              final title = (product['title'] is Map
                      ? (product['title']['en'] ?? '')
                      : (product['title'] ?? ''))
                  .toString()
                  .toLowerCase();
              final category =
                  (product['category'] ?? '').toString().toLowerCase();

              return title.contains(_selectedCategory.toLowerCase()) ||
                  category.contains(_selectedCategory.toLowerCase());
            }).toList();

            return SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Hero Carousel
                  const FashionCarousel(),

                  // 2. Categories Tab
                  Container(
                    height: 50,
                    margin: const EdgeInsets.only(top: 24, bottom: 16),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 16),
                      children: [
                        "ALL",
                        "MEN",
                        "WOMEN",
                        "KIDS",
                        "ACCESSORIES",
                        "SALE"
                      ].map((category) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          child: _buildCategoryTab(
                              category, _selectedCategory == category),
                        );
                      }).toList(),
                    ),
                  ),

                  // 3. Product Count & Filter
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "PRODUCTS (${filteredProducts.length})",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _showFilterSheet(),
                              child: Row(
                                children: [
                                  const Icon(Ionicons.filter_outline, size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Filter",
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () {},
                              child: Row(
                                children: [
                                  const Icon(Ionicons.swap_vertical_outline,
                                      size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Sort",
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 4. Product Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: filteredProducts.isEmpty
                        ? Container(
                            height: 200,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Ionicons.shirt_outline,
                                    size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  "No products found",
                                  style: GoogleFonts.inter(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Add products with theme 'fashion' in admin panel",
                                  style: GoogleFonts.inter(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.55,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              return _buildProductCard(filteredProducts[index]);
                            },
                          ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String title, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(right: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: isActive
            ? const Border(
                bottom: BorderSide(color: Colors.black, width: 2),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          color: isActive ? Colors.black : Colors.grey[500],
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final title = (product['title'] is Map
            ? (product['title']['en'] ?? '')
            : (product['title'] ?? ''))
        .toString();

    // Check multiple price field names
    var price = product['price'] ??
        product['selling_price'] ??
        product['total_price'] ??
        0;
    var mrp = product['mrp'] ??
        product['strike_price'] ??
        product['original_price'] ??
        price;

    // Convert to numeric if string
    if (price is String) price = double.tryParse(price) ?? 0;
    if (mrp is String) mrp = double.tryParse(mrp) ?? price;

    final imageUrl = product['img'] ?? '';
    final discount = mrp > price ? (((mrp - price) / mrp) * 100).round() : 0;

    return GestureDetector(
      onTap: () {
        Get.to(() => FashionProductDetails(product: product));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: const Color(0xFFF5F5F5),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black26,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFFF5F5F5),
                          child: Icon(
                            Ionicons.shirt_outline,
                            size: 40,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Wishlist Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Ionicons.heart_outline,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  // Discount Tag
                  if (discount > 0)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red[600],
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          "$discount% OFF",
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Details
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          "₹$price",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        if (discount > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            "₹$mrp",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey[500],
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: "Search products...",
                    prefixIcon: const Icon(Ionicons.search_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                  ),
                  onSubmitted: (value) {
                    setState(() {
                      _searchText = value;
                    });
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _searchText = _searchController.text;
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "SEARCH",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "FILTER BY CATEGORY",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ["ALL", "MEN", "WOMEN", "KIDS", "ACCESSORIES", "SALE"]
                    .map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.white,
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

// Fashion Hero Carousel
class FashionCarousel extends StatefulWidget {
  const FashionCarousel({super.key});

  @override
  State<FashionCarousel> createState() => _FashionCarouselState();
}

class _FashionCarouselState extends State<FashionCarousel> {
  late PageController _pageController;
  Timer? _autoScrollTimer;
  int _currentPage = 0;

  // Fashion carousel images
  final List<Map<String, String>> _carouselData = [
    {
      'image':
          'https://images.pexels.com/photos/6311653/pexels-photo-6311653.jpeg?auto=compress&w=900',
      'title': 'NEW ARRIVALS',
      'subtitle': 'Spring Collection 2025',
    },
    {
      'image':
          'https://images.pexels.com/photos/7671164/pexels-photo-7671164.jpeg?auto=compress&w=900',
      'title': 'UP TO 50% OFF',
      'subtitle': 'End of Season Sale',
    },
    {
      'image':
          'https://images.pexels.com/photos/7671163/pexels-photo-7671163.jpeg?auto=compress&w=900',
      'title': 'TRENDING NOW',
      'subtitle': 'Streetwear Edit',
    },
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
      if (mounted) {
        int nextPage = _currentPage + 1;
        if (nextPage >= _carouselData.length) {
          nextPage = 0;
        }
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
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
      height: 220,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (page) {
              setState(() {
                _currentPage = page;
              });
            },
            itemCount: _carouselData.length,
            itemBuilder: (context, index) {
              final item = _carouselData[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: item['image']!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: const Color(0xFFF5F5F5)),
                    errorWidget: (context, url, error) =>
                        Container(color: const Color(0xFFF5F5F5)),
                  ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Text content
                  Positioned(
                    left: 24,
                    bottom: 40,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title']!,
                          style: GoogleFonts.montserrat(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle']!,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            "SHOP NOW",
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          // Indicators
          Positioned(
            bottom: 16,
            right: 16,
            child: Row(
              children: List.generate(
                _carouselData.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentPage == index ? 20 : 8,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: _currentPage == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
