import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../widgets/jewellery_splash_loader.dart';
import '../../home/home_menu.dart';
import '../../home/homepage.dart';
import 'package:HSCustomerDemo/controllers/product_details_cotroller.dart';

class CategoryProductModal extends StatefulWidget {
  final String categoryName;
  final String categoryId;
  final double topOffset;

  const CategoryProductModal({
    Key? key,
    required this.categoryName,
    required this.categoryId,
    required this.topOffset,
  }) : super(key: key);

  @override
  State<CategoryProductModal> createState() => _CategoryProductModalState();
}

class _CategoryProductModalState extends State<CategoryProductModal> {
  final homeController = Get.find<HomePageController>();
  final appController = Get.find<AppScreenController>();
  final productController = Get.find<ProductDetailsCotroller>();

  // Tanishq-style Maroon Color
  final Color _themeColor = const Color(0xFF7D2A2F);

  bool _showSplash = true;

  // Filter and Sort state
  String _selectedSort =
      'Default'; // Default, Price: Low to High, Price: High to Low, Name: A-Z
  String?
      _selectedPriceRange; // null, '<25000', '25000-50000', '50000-100000', '>100000'

  List<Map<String, dynamic>> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    // Show splash for 2-3 seconds as requested
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  // Apply filters and sorting to products
  List<Map<String, dynamic>> _applyFiltersAndSort(
      List<Map<String, dynamic>> products) {
    List<Map<String, dynamic>> filtered = List.from(products);

    // Apply price range filter
    if (_selectedPriceRange != null) {
      filtered = filtered.where((product) {
        final price = double.tryParse(product['price'].toString()) ?? 0;

        switch (_selectedPriceRange) {
          case '<25000':
            return price < 25000;
          case '25000-50000':
            return price >= 25000 && price < 50000;
          case '50000-100000':
            return price >= 50000 && price < 100000;
          case '>100000':
            return price >= 100000;
          default:
            return true;
        }
      }).toList();
    }

    // Apply sorting
    switch (_selectedSort) {
      case 'Price: Low to High':
        filtered.sort((a, b) {
          final priceA = double.tryParse(a['price'].toString()) ?? 0;
          final priceB = double.tryParse(b['price'].toString()) ?? 0;
          return priceA.compareTo(priceB);
        });
        break;
      case 'Price: High to Low':
        filtered.sort((a, b) {
          final priceA = double.tryParse(a['price'].toString()) ?? 0;
          final priceB = double.tryParse(b['price'].toString()) ?? 0;
          return priceB.compareTo(priceA);
        });
        break;
      case 'Name: A-Z':
        filtered.sort((a, b) {
          final nameA =
              (a['title'] is Map ? a['title']['en'] : a['title']) ?? '';
          final nameB =
              (b['title'] is Map ? b['title']['en'] : b['title']) ?? '';
          return nameA
              .toString()
              .toLowerCase()
              .compareTo(nameB.toString().toLowerCase());
        });
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    if (_showSplash) {
      return Container(
        height: height,
        width: width,
        color: Colors.white,
        child: const JewellerySplashLoader(),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: widget.topOffset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // 1. Header (Drag Handle + Title + Close)
          _buildHeader(context),

          // 2. Filters Row (Reference UI)
          _buildFiltersRow(),

          // 3. Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Banner
                  _buildBanner(height, width),

                  // Products Grid
                  _buildProductGrid(height, width),

                  SizedBox(height: 50), // Bottom padding
                ],
              ),
            ),
          ),

          // 4. Bottom Actions (Filter / Sort) - Sticky at bottom like reference
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
      child: Column(
        children: [
          // Drag Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.categoryName,
                    style: GoogleFonts.merriweather(
                      // Premium font
                      color: _themeColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "8339 results", // Dynamic in real app
                    style: GoogleFonts.inter(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                      icon: Icon(Icons.grid_view, color: _themeColor),
                      onPressed: () {}),
                  IconButton(
                      icon: Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Get.back()),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersRow() {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          GestureDetector(
            onTap: _showFilterBottomSheet,
            child: _filterChip(Icons.filter_list, null),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _showSortBottomSheet,
            child: _filterChip(Icons.swap_vert, null),
          ),
          const SizedBox(width: 8),
          _textFilterChip("< â‚¹25,000", '<25000'),
          const SizedBox(width: 8),
          _textFilterChip("â‚¹25,000 - â‚¹50,000", '25000-50000'),
          const SizedBox(width: 8),
          _textFilterChip("â‚¹50,000 - â‚¹1,00,000", '50000-100000'),
          const SizedBox(width: 8),
          _textFilterChip("> â‚¹1,00,000", '>100000'),
        ],
      ),
    );
  }

  Widget _filterChip(IconData icon, String? label) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Icon(icon, color: _themeColor, size: 20),
    );
  }

  Widget _textFilterChip(String label, String value) {
    final isSelected = _selectedPriceRange == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPriceRange = isSelected ? null : value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? _themeColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _themeColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade800,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildBanner(double height, double width) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFC89C65), // Gold-ish bg
        borderRadius: BorderRadius.circular(8),
        image: const DecorationImage(
          image: AssetImage("assets/EarringsCategoryBanner.png"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildProductGrid(double height, double width) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      // Use the optimized fetching method we created
      stream: homeController.fetchProductsByCategoryAndTheme(
          widget.categoryId, 'jewellery'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator()));
        }

        final allProducts = snapshot.data ?? [];
        final products = _applyFiltersAndSort(allProducts);

        if (products.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    "No products found",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if (_selectedPriceRange != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedPriceRange = null;
                        });
                      },
                      child: const Text("Clear filters"),
                    ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            // Results count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${products.length} ${products.length == 1 ? 'Product' : 'Products'}",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _themeColor,
                    ),
                  ),
                  if (_selectedPriceRange != null || _selectedSort != 'Default')
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedPriceRange = null;
                          _selectedSort = 'Default';
                        });
                      },
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text("Clear all"),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.52,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return _buildProductCard(product, context, height);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(
      Map<String, dynamic> product, BuildContext context, double height) {
    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetails(product: product));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Standalone Image Box
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product['img'] ?? '',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      color: Colors.grey[100],
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(Icons.favorite_border,
                      size: 22, color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 2. Text Content (Outside any box)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (product['title'] is Map)
                      ? (product['title']['en'] ?? '')
                      : (product['title'] ?? ''),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      "â‚¹${product['price']}",
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (product['strike_price'] != null)
                      Text(
                        "â‚¹${product['strike_price']}",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey[400],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.settings_suggest_outlined,
                        size: 14, color: Color(0xFFC89C65)),
                    const SizedBox(width: 4),
                    Text(
                      "20% Off on stone charges",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC89C65),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Spacer to push Action Bar to the bottom
          const Spacer(),

          // 4. Action Bar (Separate Box)
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade300, width: 0.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.amp_stories,
                          size: 16, color: Color(0xFF7D2A2F)),
                      const SizedBox(width: 8),
                      Text(
                        "View Similar",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(
                    width: 1, color: Colors.grey.shade300, thickness: 0.5),
                Container(
                  width: 40,
                  alignment: Alignment.center,
                  child: const Icon(Icons.camera_alt_outlined,
                      size: 20, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200))),
      child: Row(
        children: [
          Expanded(
            child: TextButton.icon(
              onPressed: _showFilterBottomSheet,
              icon: Icon(Icons.filter_list, color: _themeColor),
              label: Text("Filter", style: TextStyle(color: Colors.black87)),
            ),
          ),
          VerticalDivider(width: 1),
          Expanded(
            child: TextButton.icon(
              onPressed: _showSortBottomSheet,
              icon: Icon(Icons.swap_vert, color: _themeColor),
              label: Text("Sort By", style: TextStyle(color: Colors.black87)),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter by Price',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _themeColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildFilterOption(
                    'Under â‚¹25,000',
                    '<25000',
                    setModalState,
                  ),
                  _buildFilterOption(
                    'â‚¹25,000 - â‚¹50,000',
                    '25000-50000',
                    setModalState,
                  ),
                  _buildFilterOption(
                    'â‚¹50,000 - â‚¹1,00,000',
                    '50000-100000',
                    setModalState,
                  ),
                  _buildFilterOption(
                    'Above â‚¹1,00,000',
                    '>100000',
                    setModalState,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedPriceRange = null;
                            });
                            setModalState(() {});
                          },
                          child: const Text('Clear'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _themeColor,
                          ),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption(
      String label, String value, StateSetter setModalState) {
    final isSelected = _selectedPriceRange == value;
    return RadioListTile<String>(
      title: Text(label),
      value: value,
      groupValue: _selectedPriceRange,
      activeColor: _themeColor,
      onChanged: (val) {
        setState(() {
          _selectedPriceRange = val;
        });
        setModalState(() {});
      },
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sort By',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _themeColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSortOption('Default', setModalState),
                  _buildSortOption('Price: Low to High', setModalState),
                  _buildSortOption('Price: High to Low', setModalState),
                  _buildSortOption('Name: A-Z', setModalState),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _themeColor,
                      ),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortOption(String label, StateSetter setModalState) {
    final isSelected = _selectedSort == label;
    return RadioListTile<String>(
      title: Text(label),
      value: label,
      groupValue: _selectedSort,
      activeColor: _themeColor,
      onChanged: (val) {
        setState(() {
          _selectedSort = val ?? 'Default';
        });
        setModalState(() {});
      },
    );
  }
}
