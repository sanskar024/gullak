import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../utils/app_colors.dart'; // Assuming this exists, or I will use hardcoded colors for precision
import '../../../controllers/store_name_controller.dart';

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

  // Mock colors to match the reference exactly
  final Color _premiumRed =
      const Color(0xFF7A2021); // Dark brownish red for buttons/bestseller
  final Color _goldColor = const Color(0xFFB8860B); // Gold for banners
  final Color _textBlack = const Color(0xFF1A1A1A);
  final Color _textGrey = const Color(0xFF757575);

  List<String> _images = [];

  @override
  void initState() {
    super.initState();
    // Initialize images list
    if (widget.product['images'] != null &&
        (widget.product['images'] as List).isNotEmpty) {
      _images = List<String>.from(widget.product['images']);
    } else if (widget.product['img'] != null) {
      _images = [widget.product['img']];
    } else {
      _images = ['https://via.placeholder.com/400']; // Fallback
    }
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
                _buildGoldBanner(),
                const SizedBox(height: 20),
                _buildTabsSection(),
                if (_selectedDetailTab == 'Product Details') ...[
                  _buildJewelleryDetailsGrid(),
                  _buildAccordions(),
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
        icon: const Icon(Icons.arrow_back, color: Color(0xFF8B2323)),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Color(0xFF8B2323)),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.storefront_outlined, color: Color(0xFF8B2323)),
          onPressed: () {},
        ),
        IconButton(
          icon:
              const Icon(Icons.shopping_bag_outlined, color: Color(0xFF8B2323)),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.favorite_border, color: Color(0xFF8B2323)),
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
            height: 400,
            viewportFraction: 1.0,
            enableInfiniteScroll: false,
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
          bottom: 100,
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
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _images.asMap().entries.map((entry) {
              return Container(
                width: 6.0,
                height: 6.0,
                margin:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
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
      child: Column(
        children: [
          Text(
            widget.product['title'] is Map
                ? widget.product['title']['en']
                : widget.product['title'],
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: _textBlack,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "SKU ID : ${widget.product['sku'] ?? 'N/A'}",
            style: GoogleFonts.inter(
              fontSize: 12,
              color: _textGrey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₹ ${widget.product['price']}",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _textBlack,
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  // Show price breakup
                },
                child: Container(
                  decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: Colors.grey, width: 1))),
                  child: Text(
                    "Price Breakup",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: _textGrey,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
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

  Widget _buildPriceBreakup() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.receipt_long_outlined,
                size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              "Price Breakup Details",
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textBlack,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Gold, Diamond, and Making charges breakdown will appear here.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _textGrey,
              ),
            ),
          ],
        ),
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
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: _premiumRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 0,
            ),
            child: Text(
              "Add To Cart",
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
