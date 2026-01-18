import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../utils/app_colors.dart';
import '../../../controllers/store_name_controller.dart';
import '../../../controllers/product_details_cotroller.dart'; // Import Controller
import '../../carts/cart_screen.dart'; // Import Cart Screen

class ProductDetails extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetails({Key? key, required this.product}) : super(key: key);

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  int _currentImageIndex = 0;
  bool _isWishlisted = false;
  String _selectedDetailTab =
      'Product Details'; // 'Product Details' or 'Price Breakup'
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  final storeNameController = Get.put(StoreNameController());
  final productDetailsController =
      Get.put(ProductDetailsCotroller()); // Inject Controller

  // Mock colors to match the reference exactly
  final Color _premiumRed =
      const Color(0xFF7A2021); // Dark brownish red for buttons/bestseller
  final Color _goldColor = const Color(0xFFB8860B); // Gold for banners
  final Color _textBlack = const Color(0xFF1A1A1A);
  final Color _textGrey = const Color(0xFF757575);

  List<String> _images = [];

  // Helper function to format price in Indian numbering system
  String _formatIndianPrice(dynamic price) {
    final numPrice = price is String
        ? double.tryParse(price) ?? 0
        : (price as num).toDouble();
    final intPrice = numPrice.toInt();
    final priceStr = intPrice.toString();

    if (priceStr.length <= 3) return priceStr;

    // Indian formatting: last 3 digits, then groups of 2
    final lastThree = priceStr.substring(priceStr.length - 3);
    final remaining = priceStr.substring(0, priceStr.length - 3);

    String formatted = '';
    int count = 0;
    for (int i = remaining.length - 1; i >= 0; i--) {
      if (count == 2) {
        formatted = ',' + formatted;
        count = 0;
      }
      formatted = remaining[i] + formatted;
      count++;
    }

    return formatted + ',' + lastThree;
  }

  @override
  void initState() {
    super.initState();
    // Dynamically extract all images from product data
    Set<String> imageSet = {};

    // 1. Extract all images from 'images' array
    if (widget.product['images'] != null && widget.product['images'] is List) {
      final imagesList = widget.product['images'] as List;
      print('📸 Found ${imagesList.length} images in images array');
      for (var item in imagesList) {
        if (item != null && item.toString().isNotEmpty) {
          imageSet.add(item.toString());
          print('✅ Added image: ${item.toString()}');
        }
      }
    }

    // 2. Extract main image from 'img' field
    if (widget.product['img'] != null &&
        widget.product['img'].toString().isNotEmpty) {
      final imgUrl = widget.product['img'].toString();
      if (!imageSet.contains(imgUrl)) {
        print('✅ Added main img: $imgUrl');
      } else {
        print('⚠️ Main img already in set (duplicate): $imgUrl');
      }
      imageSet.add(imgUrl);
    }

    // 3. Fallback for products with no images
    if (imageSet.isEmpty) {
      print('⚠️ No images found, using placeholder');
      imageSet.add('https://via.placeholder.com/400');
    }

    _images = imageSet.toList();
    print('🎯 Total unique images loaded: ${_images.length}');
    print('📋 Image URLs: $_images');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100), // Space for bottom bar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageCarousel(context),
                _buildThumbnailList(),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildActionRow(),
                ),
                const SizedBox(height: 20),
                _buildProductInfo(),
                const SizedBox(height: 20),
                _buildTabsSection(),
                if (_selectedDetailTab == 'Product Details') ...[
                  _buildJewelleryDetailsGrid(),
                  _buildAccordions(),
                  const SizedBox(height: 20),
                  _buildGoldBanner(),
                ] else ...[
                  _buildPriceBreakup(),
                ],
                _buildStoreBanner(),
                const SizedBox(height: 30),
                _buildYouMayAlsoLike(),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildStickyBottomBar(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(CupertinoIcons.arrow_left,
            color: Theme.of(context).primaryColor, size: 28),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Obx(() {
          final count =
              productDetailsController.cartcontroller.cartitemslength.value;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: Icon(CupertinoIcons.bag,
                    color: Theme.of(context).primaryColor, size: 28),
                onPressed: () {
                  Get.to(() => CartScreen());
                },
              ),
              if (count > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        }),
        IconButton(
          icon: Icon(CupertinoIcons.heart,
              color: Theme.of(context).primaryColor, size: 28),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildImageCarousel(BuildContext context) {
    return Stack(
      children: [
        CarouselSlider(
          carouselController: _carouselController,
          options: CarouselOptions(
            height: 300,
            viewportFraction: 1.0,
            enableInfiniteScroll: _images.length > 1,
            autoPlay: _images.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            onPageChanged: (index, reason) {
              setState(() {
                _currentImageIndex = index;
              });
            },
          ),
          items: _images.map((imgUrl) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Image.network(
                    imgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[100],
                      child: const Center(
                          child: Icon(Icons.image, color: Colors.grey)),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        // Bestsellers Tag
        Positioned(
          top: 20,
          left: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFD32F2F), // Reddish pink
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(4),
                bottomRight: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(2, 2)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 14),
                const SizedBox(width: 4),
                Text(
                  "BESTSELLERS",
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Heart Icon
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
              ],
            ),
            child: Icon(
              _isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: _isWishlisted ? Colors.red : Colors.grey,
              size: 20,
            ),
          ),
        ),
        // Live Chat Tab
        Positioned(
          bottom: 40,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: _premiumRed,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
            ),
            child: RotatedBox(
              quarterTurns: 3,
              child: Text(
                "Live Chat",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        // Pagination Dots
        if (_images.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _images.asMap().entries.map((entry) {
                return Container(
                  width: 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == entry.key
                        ? _premiumRed
                        : Colors.grey.withOpacity(0.4),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildThumbnailList() {
    if (_images.length < 2) return const SizedBox.shrink();

    return Container(
      height: 80,
      margin: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _images.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _carouselController.animateToPage(index),
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _currentImageIndex == index
                      ? _premiumRed
                      : Colors.grey.shade300,
                  width: _currentImageIndex == index ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Image.network(
                  _images[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildActionButton(Icons.copy_all_outlined, "View Similar"),
        const SizedBox(width: 12),
        _buildActionButton(Icons.camera_alt_outlined, "Try It On"),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child:
              const Icon(Icons.share_outlined, size: 20, color: Colors.black87),
        )
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: _premiumRed),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: _premiumRed,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              widget.product['title'] is Map
                  ? widget.product['title']['en'] ?? ''
                  : widget.product['title'] ?? '',
              textAlign: TextAlign.left,
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: _textBlack,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            "₹ ${_formatIndianPrice(widget.product['price'])}",
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _textBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakup() {
    // Simulated calculation based on total price
    double total = double.tryParse(widget.product['price'].toString()) ?? 0;
    double gst = total * 0.03;
    double basePrice = total - gst;
    // Approximating: 15% making charges, rest is metal/stone
    double makingCharges = basePrice * 0.15;
    double materialValue = basePrice - makingCharges;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Price Breakup",
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textBlack,
              ),
            ),
            const SizedBox(height: 16),
            _buildBreakupRow("Metal & Stone Value", materialValue),
            const Divider(height: 24, thickness: 0.5),
            _buildBreakupRow("Making Charges", makingCharges),
            _buildBreakupRow("GST (3%)", gst),
            const Divider(height: 24, thickness: 1.0),
            _buildBreakupRow("Total Amount", total, isBold: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: Color(0xFFB8860B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Final price may vary slightly based on gold rate at booking.",
                      style: GoogleFonts.inter(
                          fontSize: 10, color: const Color(0xFF8D6E63)),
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

  Widget _buildGoldBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFE0B2)),
      ),
      child: Row(
        children: [
          // Logo placeholder
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _goldColor),
            ),
            child: const Center(
                child: Icon(Icons.currency_exchange, color: Colors.brown)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.playfairDisplay(
                        color: Colors.black, fontSize: 14),
                    children: [
                      const TextSpan(
                          text: "This product could be yours for under "),
                      TextSpan(
                        text: "₹ 9000!*",
                        style: TextStyle(
                            color: _goldColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "When you bring 22k of gold to our store. Tap to check the value.",
                  style: GoogleFonts.inter(fontSize: 10, color: _textGrey),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8D6E63), // Brownish gold
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Check Value",
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTabsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(child: _buildTabButton("Product Details")),
          const SizedBox(width: 12),
          Expanded(child: _buildTabButton("Price Breakup")),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title) {
    bool isSelected = _selectedDetailTab == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDetailTab = title;
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? _premiumRed : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? _premiumRed : Colors.grey.shade300,
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : _textBlack,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildJewelleryDetailsGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              "Jewellery Details",
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                color: _premiumRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.diamond_outlined,
                        color: Color(0xFFC68C34), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "METAL DETAILS",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _textBlack,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSpecsRow("22K", "Karatage", "Yellow", "Material Colour"),
                const SizedBox(height: 16),
                _buildSpecsRow("2.059g", "Gross Weight", "Gold", "Metal"),
                const SizedBox(height: 16),
                _buildSpecsRow("8 mm", "Height", "8 mm", "Width"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSpecsRow(
      String val1, String label1, String val2, String label2) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                val1,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textBlack),
              ),
              Text(
                label1,
                style: GoogleFonts.inter(fontSize: 12, color: _textGrey),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                val2,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textBlack),
              ),
              Text(
                label2,
                style: GoogleFonts.inter(fontSize: 12, color: _textGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccordions() {
    return Column(
      children: [
        _buildAccordionItem("GENERAL DETAILS", Icons.info_outline),
        _buildAccordionItem("DESCRIPTION", Icons.description_outlined),
      ],
    );
  }

  Widget _buildAccordionItem(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, color: const Color(0xFFC68C34), size: 20),
          title: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _textBlack,
              letterSpacing: 1.0,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Sample description text goes here. This product is amazing and crafted with precision.",
                style: GoogleFonts.inter(color: _textGrey, fontSize: 13),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBreakupRow(String label, double val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
              color: isBold ? _textBlack : _textBlack.withOpacity(0.8),
            ),
          ),
          Text(
            "₹ ${_formatIndianPrice(val)}",
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? _textBlack : _textBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade50, Colors.pink.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Loved It Online? Now You Can Find It In A Store Near You",
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF5D101D),
            ),
          ),
          const SizedBox(height: 8),
          Obx(() => Text(
                "Let us help you find this product at a ${storeNameController.storeName.value} Store near you!",
                style: GoogleFonts.inter(fontSize: 12, color: _textGrey),
              )),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF7A2021),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Find In Store",
                  style: GoogleFonts.inter(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios,
                    color: Colors.white, size: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYouMayAlsoLike() {
    return Column(
      children: [
        Text(
          "You may also like",
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            color: _premiumRed,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        // Simple mock row
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: const DecorationImage(
                              image: NetworkImage(
                                  "https://via.placeholder.com/150"),
                              fit: BoxFit.cover,
                            )),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Endearing Gold Stud...",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text("₹ 30 023", style: GoogleFonts.inter(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        )
      ],
    );
  }

  Widget _buildStickyBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await productDetailsController.addToCart(
                        widget.product, context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Theme.of(context).primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    "Add To Cart",
                    style: GoogleFonts.playfairDisplay(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    await productDetailsController.addToCart(
                        widget.product, context);
                    Get.to(() => CartScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    "Buy Now",
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
