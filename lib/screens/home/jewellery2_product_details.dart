import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ionicons/ionicons.dart';
import '../carts/cart_screen.dart';
import '../../controllers/product_details_cotroller.dart';
import '../../controllers/homepage_controller.dart'; // Import HomePageController

class Jewellery2ProductDetails extends StatefulWidget {
  final Map<String, dynamic> product;
  const Jewellery2ProductDetails({super.key, required this.product});

  @override
  State<Jewellery2ProductDetails> createState() =>
      _Jewellery2ProductDetailsState();
}

class _Jewellery2ProductDetailsState extends State<Jewellery2ProductDetails> {
  final _productController = Get.put(ProductDetailsCotroller());
  final _homeController =
      Get.find<HomePageController>(); // Use existing controller
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentImageIndex = 0;
  bool _isLiked = false;

  // Aesthetic Colors
  final Color _primaryBlack = const Color(0xFF1A1A1A);
  final Color _softGrey = const Color(0xFFF5F5F5);
  final Color _goldAccent = const Color(0xFFC68C34);

  List<String> _images = [];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 32),
                      _buildPriceBreakdown(), // New Indian Price Breakdown
                      const SizedBox(height: 32),
                      _buildDescription(),
                      const SizedBox(height: 32),
                      _buildSpecsGrid(),
                      const SizedBox(height: 48),
                      _buildYouMayAlsoLike(), // New Suggestion Section
                      const SizedBox(height: 100), // Space for bottom bar
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 500,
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
                height: 600,
                viewportFraction: 1.0,
                enableInfiniteScroll: _images.length > 1,
                onPageChanged: (index, reason) {
                  setState(() => _currentImageIndex = index);
                },
              ),
              items: _images.map((imgUrl) {
                return Image.network(
                  imgUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (c, e, s) => Container(color: _softGrey),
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

  Widget _buildHeader() {
    final title = widget.product['title'] is Map
        ? widget.product['title']['en']
        : widget.product['title'];
    final price = widget.product['price']?.toString() ?? '0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "CHOPARD",
          style: GoogleFonts.inter(
            fontSize: 12,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title.toString().toUpperCase(),
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            height: 1.1,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "₹ $price",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            color: _primaryBlack,
          ),
        ),
      ],
    );
  }

  // New: Detailed Indian Price Breakdown
  Widget _buildPriceBreakdown() {
    double total = double.tryParse(widget.product['price'].toString()) ?? 0;
    // Approximations for realistic breakdown
    double gst = total * 0.03; // 3% GST standard for Gold
    double makingCharges = total * 0.12; // ~12% Making charges
    double metalValue = total - gst - makingCharges;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Ionicons.pricetags_outline, size: 18, color: _goldAccent),
              const SizedBox(width: 8),
              Text(
                "PRICE BREAKDOWN",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: _primaryBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildBreakdownRow("Gold Value (22Kt)", metalValue),
          const SizedBox(height: 12),
          _buildBreakdownRow("Making Charges", makingCharges),
          const SizedBox(height: 12),
          _buildBreakdownRow("GST (3%)", gst),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Grand Total",
                style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Text(
                "₹ ${total.toStringAsFixed(0)}",
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
        ),
        Text(
          "₹ ${amount.toStringAsFixed(0)}",
          style: GoogleFonts.inter(
              fontSize: 13, fontWeight: FontWeight.w500, color: _primaryBlack),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "THE DETAILS",
          style: GoogleFonts.inter(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Crafted with precision and elegance, this piece embodies timeless luxury. Perfect for special occasions or adding a touch of sophistication to your daily ensemble. Made with the finest materials to ensure lasting brilliance.",
          style: GoogleFonts.playfairDisplay(
            fontSize: 16,
            height: 1.6,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildSpecItem("MATERIAL", "18k Gold"),
        _buildSpecItem("WEIGHT", "12.5g"),
        _buildSpecItem("STONE", "Diamond"),
        _buildSpecItem("CLARITY", "VVS1"),
        _buildSpecItem("CERTIFIED", "GIA/IGI"), // Added spec
        _buildSpecItem("RETURN POLICY", "30 Days"), // Added spec
      ],
    );
  }

  Widget _buildSpecItem(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              letterSpacing: 1.0,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _primaryBlack,
            ),
          ),
        ],
      ),
    );
  }

  // New: You May Also Like Section
  Widget _buildYouMayAlsoLike() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "YOU MAY ALSO LIKE",
          style: GoogleFonts.inter(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: _primaryBlack,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 280,
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _homeController.getAllProductsStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              // Filter for jewellery products only
              final products = snapshot.data!
                  .where((p) =>
                      (p['theme'] ?? '').toString().toLowerCase() ==
                      'jewellery')
                  .toList();

              // shuffle to show random "suggestions"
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
                  final price = product['price'] ?? '0';

                  return GestureDetector(
                    onTap: () {
                      // Navigate to same screen with new product
                      Get.to(() => Jewellery2ProductDetails(product: product),
                          preventDuplicates: false);
                    },
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: _softGrey,
                                image: DecorationImage(
                                  image: NetworkImage(img),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            title.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _primaryBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "₹ $price",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey[600],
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

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryBlack,
                  side: BorderSide(color: _primaryBlack),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const RoundedRectangleBorder(),
                ),
                child: Text(
                  "ADD TO CART",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlack,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const RoundedRectangleBorder(),
                ),
                child: Text(
                  "BUY NOW",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    letterSpacing: 1.5,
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
