import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../carts/cart_screen.dart';
import '../../controllers/product_details_cotroller.dart';
import '../../controllers/homepage_controller.dart';
import '../../controllers/cart_controller.dart';

class FashionProductDetails extends StatefulWidget {
  final Map<String, dynamic> product;
  const FashionProductDetails({super.key, required this.product});

  @override
  State<FashionProductDetails> createState() => _FashionProductDetailsState();
}

class _FashionProductDetailsState extends State<FashionProductDetails> {
  final _productController = Get.put(ProductDetailsCotroller());
  final _homeController = Get.find<HomePageController>();
  final _cartController = Get.find<CartController>();
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentImageIndex = 0;
  bool _isLiked = false;
  String _selectedSize = '';

  // Aesthetic Colors
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _softGrey = const Color(0xFFF5F5F5);

  List<String> _images = [];
  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  void _loadImages() {
    Set<String> imageSet = {};
    if (widget.product['images'] != null && widget.product['images'] is List) {
      for (var item in widget.product['images']) {
        if (item.toString().isNotEmpty) imageSet.add(item.toString());
      }
    }
    if (widget.product['img'] != null &&
        widget.product['img'].toString().isNotEmpty) {
      imageSet.add(widget.product['img'].toString());
    }
    if (imageSet.isEmpty) {
      imageSet.add('https://via.placeholder.com/600x800');
    }
    _images = imageSet.toList();
  }

  // Helper to safely get price
  dynamic _getPrice() {
    // Check multiple possible price field names
    var price = widget.product['price'];
    if (price == null) price = widget.product['selling_price'];
    if (price == null) price = widget.product['sale_price'];
    if (price == null) price = widget.product['total_price'];
    if (price == null) price = 0;
    
    if (price is String) {
      return double.tryParse(price) ?? 0;
    }
    return price;
  }

  // Helper to safely get MRP
  dynamic _getMrp() {
    var mrp = widget.product['mrp'];
    if (mrp == null) mrp = widget.product['original_price'];
    if (mrp == null) mrp = widget.product['strike_price'];
    if (mrp == null) mrp = _getPrice();
    
    if (mrp is String) {
      return double.tryParse(mrp) ?? _getPrice();
    }
    return mrp;
  }

  @override
  Widget build(BuildContext context) {
    final price = _getPrice();
    final mrp = _getMrp();
    final discount = mrp > price ? (((mrp - price) / mrp) * 100).round() : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(price, mrp, discount),
                      const SizedBox(height: 24),
                      _buildSizeSelector(),
                      const SizedBox(height: 24),
                      _buildDescription(),
                      const SizedBox(height: 24),
                      _buildProductDetails(),
                      const SizedBox(height: 32),
                      _buildYouMayAlsoLike(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildBottomBar(price),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 450,
      pinned: true,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Ionicons.arrow_back_outline),
        color: _primaryBlack,
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: Icon(_isLiked ? Ionicons.heart : Ionicons.heart_outline),
          color: _isLiked ? Colors.red : _primaryBlack,
          onPressed: () => setState(() => _isLiked = !_isLiked),
        ),
        IconButton(
          icon: const Icon(Ionicons.share_social_outline),
          color: _primaryBlack,
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CarouselSlider(
              carouselController: _carouselController,
              options: CarouselOptions(
                height: 550,
                viewportFraction: 1.0,
                enableInfiniteScroll: _images.length > 1,
                onPageChanged: (index, reason) {
                  setState(() => _currentImageIndex = index);
                },
              ),
              items: _images.map((imgUrl) {
                return CachedNetworkImage(
                  imageUrl: imgUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (context, url) => Container(color: _softGrey),
                  errorWidget: (context, url, error) => Container(color: _softGrey),
                );
              }).toList(),
            ),
            if (_images.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _images.asMap().entries.map((entry) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _currentImageIndex == entry.key ? 24 : 6,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _currentImageIndex == entry.key
                            ? _primaryBlack
                            : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(dynamic price, dynamic mrp, int discount) {
    final title = widget.product['title'] is Map
        ? widget.product['title']['en']
        : widget.product['title'];
    final brand = widget.product['brand'] ?? 'BRAND';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          brand.toString().toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 12,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title.toString(),
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.3,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "₹$price",
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _primaryBlack,
              ),
            ),
            if (discount > 0) ...[
              const SizedBox(width: 12),
              Text(
                "₹$mrp",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey[500],
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "$discount% OFF",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.green[700],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Inclusive of all taxes",
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "SELECT SIZE",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
                color: _primaryBlack,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                "SIZE GUIDE",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.pink[400],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _sizes.map((size) {
            final isSelected = _selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = size),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? _primaryBlack : Colors.white,
                  border: Border.all(
                    color: isSelected ? _primaryBlack : Colors.grey[300]!,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  size,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? Colors.white : _primaryBlack,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    final desc = widget.product['desc'] ?? widget.product['description'] ?? 
        'A stylish and comfortable piece perfect for any occasion.';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "PRODUCT DETAILS",
          style: GoogleFonts.inter(
            fontSize: 12,
            letterSpacing: 1.0,
            fontWeight: FontWeight.w600,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          desc.toString(),
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.6,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetails() {
    final category = widget.product['category'] ?? 'Fashion';
    final brand = widget.product['brand'] ?? '-';
    final unit = widget.product['unit'] ?? '1 Pc';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _softGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildDetailRow("Category", category.toString()),
          const Divider(height: 24),
          _buildDetailRow("Brand", brand.toString()),
          const Divider(height: 24),
          _buildDetailRow("Unit", unit.toString()),
          const Divider(height: 24),
          _buildDetailRow("Return Policy", "7 Days Easy Return"),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _primaryBlack,
          ),
        ),
      ],
    );
  }

  Widget _buildYouMayAlsoLike() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "YOU MAY ALSO LIKE",
          style: GoogleFonts.inter(
            fontSize: 12,
            letterSpacing: 1.0,
            fontWeight: FontWeight.w600,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 260,
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _homeController.getAllProductsStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final products = snapshot.data!
                  .where((p) {
                    final theme = (p['theme'] ?? '').toString().toLowerCase();
                    final storeType = (p['store_type'] ?? '').toString().toLowerCase();
                    return theme.contains('fashion') || 
                           theme.contains('apparel') ||
                           storeType.contains('fashion');
                  })
                  .toList();

              products.shuffle();
              final suggestions = products.take(5).toList();

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: suggestions.length,
                itemBuilder: (context, index) {
                  final product = suggestions[index];
                  final title = product['title'] is Map
                      ? product['title']['en']
                      : product['title'];
                  final img = product['img'] ?? '';
                  final price = product['price'] ?? product['selling_price'] ?? '0';

                  return GestureDetector(
                    onTap: () {
                      Get.to(() => FashionProductDetails(product: product),
                          preventDuplicates: false);
                    },
                    child: Container(
                      width: 150,
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: _softGrey,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedNetworkImage(
                                  imageUrl: img,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (c, u) => Container(color: _softGrey),
                                  errorWidget: (c, u, e) => Container(color: _softGrey),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            title.toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _primaryBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "₹$price",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _primaryBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(dynamic price) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  // Add to cart logic
                  Get.snackbar(
                    'Added to Cart',
                    'Item added to your cart',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.black87,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 2),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryBlack,
                  side: BorderSide(color: _primaryBlack),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "ADD TO BAG",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlack,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "BUY NOW",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
