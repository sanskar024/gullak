import 'dart:async';
import 'package:HSCustomerDemo/widgets/accessories_drawer.dart';
import 'package:HSCustomerDemo/widgets/marquee_banner.dart';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/accessories/accessories_config.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AccessoriesProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const AccessoriesProductDetailScreen({super.key, required this.product});

  @override
  State<AccessoriesProductDetailScreen> createState() =>
      _AccessoriesProductDetailScreenState();
}

class _AccessoriesProductDetailScreenState
    extends State<AccessoriesProductDetailScreen> {
  late List<String> _allImages;
  late PageController _pageController;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _prepareImages();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _prepareImages() {
    final mainImage = widget.product['image'] as String;
    _allImages = [mainImage];

    // Check for "angle 2" images which typically have " (1)" in the filename
    // Note: In a real app we'd have a list of images in the product data,
    // but here we can heuristically find the second angle if it exists in our known assets.
    final angle2 = mainImage.replaceFirst('.png', ' (1).png');
    // We'll add it if it might exist. In this specific task, the user mentioned
    // "multiple angles", and some files have (1).
    // I will manually add known secondary angles for demo purposes since I can't check file existence at runtime easily in Flutter without a manifest.
    if (mainImage.contains('DIVINE_HANUMAN_LOCKET_WITH_CHAIN') ||
        mainImage.contains('Mahabali_Hanuman_Necklace') ||
        mainImage.contains('Divine_OM_Locket_With_Chain') ||
        mainImage.contains('Hanuman_With_Gada_Locket') ||
        mainImage.contains('Divine_Murugan_Trishul') ||
        mainImage.contains('Karungali_Jaap_Mala') ||
        mainImage.contains('Original_Karungali_Malai') ||
        mainImage.contains('Karungali_Damaru_Bracelet') ||
        mainImage.contains('Karungali_Silver_Cap_Malai') ||
        mainImage.contains('Karungali_Rudraksha_Bracelet') ||
        mainImage.contains('Lord_Murugan_Blessing_Combo') ||
        mainImage.contains('Silver_Plated_Rudraksha_Karungali') ||
        mainImage.contains('Silver_Plated_Karungali_Mala_Bracelet_Combo') ||
        mainImage.contains('Karungali_Malai_with_Silver_Murugan')) {
      _allImages.add(angle2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopAnnouncement(),
                _buildImageGallery(),
                _buildProductHeader(theme),
                _buildSaleAlert(),
                _buildActionButtons(),
                _buildStockInfo(),
                _buildCountdownTimer(),
                _buildTrustFeatures(),
                _buildDetailedAccordions(),
                _buildReviewsSection(),
                _buildSiddhiBanner(),
                _buildScrollingTextBanner(),
                _buildDesignedWithDevotionSection(),
                _buildFAQsSection(),
                _buildWhyChooseDakshisSection(),
                _buildYouMayAlsoLikeSection(),
                _buildFullEnhancedFooter(),
                const SizedBox(height: 100), // Space for sticky footer
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildStickyFooter(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final storeNameController = Get.find<StoreNameController>();
    return AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              storeNameController.storeName.value,
              style: GoogleFonts.bodoniModa(
                fontSize: 28,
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
    );
  }

  Widget _buildTopAnnouncement() {
    return const MarqueeBanner(
      text:
          "Free Shipping on 1st Order | Hurry Up!! | Order Now | Get Flat ₹50/- Off",
    );
  }

  Widget _buildImageGallery() {
    return Column(
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _allImages.length,
                onPageChanged: (index) {
                  setState(() => _currentImageIndex = index);
                },
                itemBuilder: (context, index) {
                  return Image.asset(
                    _allImages[index],
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.8),
                child: const Icon(Icons.zoom_out_map, color: Colors.black),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "${_currentImageIndex + 1} / ${_allImages.length}",
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_allImages.length > 1)
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _allImages.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: _currentImageIndex == index
                              ? Colors.black
                              : Colors.black12),
                    ),
                    child: Image.asset(_allImages[index], fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildProductHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Home  ♦  All Products  ♦  ${widget.product['name']}",
            style: GoogleFonts.inter(fontSize: 10, color: Colors.black45),
          ),
          const SizedBox(height: 16),
          Text(
            widget.product['name'],
            style: theme.textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...List.generate(
                  5,
                  (_) =>
                      const Icon(Icons.star, color: Colors.orange, size: 18)),
              const SizedBox(width: 8),
              Text("8 Reviews", style: GoogleFonts.inter(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                "Rs. ${widget.product['salePrice']}.00",
                style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700]),
              ),
              const SizedBox(width: 12),
              Text(
                "Rs. ${widget.product['regularPrice']}.00",
                style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.black26,
                    decoration: TextDecoration.lineThrough),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: const Color(0xFFC8E6C9),
                child: Text("Save ${widget.product['discount']}%",
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text("Shipping calculated at checkout.",
              style: GoogleFonts.inter(fontSize: 11, color: Colors.black45)),
        ],
      ),
    );
  }

  Widget _buildSaleAlert() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              Text("First Time In India ",
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold, fontSize: 13)),
              Text("1 Year Easy Return Policy ❤️",
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Sale Live: Order Now & Get Extra ₹50/- Discount",
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF967241), width: 1),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
              child: Text("ADD TO CART",
                  style: GoogleFonts.inter(
                      color: const Color(0xFF967241),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF967241),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
                elevation: 0,
              ),
              child: Text("BUY IT NOW",
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        "Only 12 pieces left — secure yours before it’s gone!!",
        style: GoogleFonts.inter(
            fontStyle: FontStyle.italic, color: Colors.black87),
      ),
    );
  }

  Widget _buildCountdownTimer() {
    return BespokeTimer(
      key: UniqueKey(), // Force fresh state on rebuild
      title: "Buy 1 Get Free Gift",
      endTime: const Duration(hours: 1, minutes: 59, seconds: 59),
    );
  }

  Widget _buildTrustFeatures() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      color: const Color(0xFFFBFBFB),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _buildTrustItem(
                      Icons.verified_outlined, "AUTHENTIC", "100% Certified")),
              Container(width: 1, height: 40, color: Colors.black12),
              Expanded(
                  child: _buildTrustItem(
                      Icons.local_shipping_outlined, "SHIPPING", "Worldwide")),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                  child: _buildTrustItem(Icons.workspace_premium_outlined,
                      "WARRANTY", "1 Year Guard")),
              Container(width: 1, height: 40, color: Colors.black12),
              Expanded(
                  child: _buildTrustItem(Icons.published_with_changes_outlined,
                      "RETURNS", "7 Days Easy")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustItem(IconData icon, String title, String subtitle) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF967241)),
        const SizedBox(height: 10),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: Colors.black45,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedAccordions() {
    return Column(
      children: [
        _buildAccordion("DESCRIPTION", true),
        _buildAccordion("CARE INSTRUCTIONS", false),
        _buildAccordion("DELIVERY AND RETURN", false),
      ],
    );
  }

  Widget _buildAccordion(String title, bool isExpanded) {
    return ExpansionTile(
      initiallyExpanded: isExpanded,
      title: Text(
        title,
        style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
      children: [
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text("🎁  ", style: TextStyle(fontSize: 24)),
                    Text(
                      "Buy 1 Get Free Gift",
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "1 Year Replacement Warranty 🛡️",
                  style: GoogleFonts.inter(
                      fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                const Text("⏳ Limited Time Offer — Hurry Up! 🔥"),
                const SizedBox(height: 8),
                Text("✨ ${widget.product['name']} ✨"),
                const SizedBox(height: 20),
                Text(
                  "Embrace the essence of spirituality with our ${widget.product['name']}, a timeless piece crafted to resonate peace, positivity, and divine energy. This elegant locket is a blend of tradition and style, symbolizing the sacred sound of the universe — the origin of creation, life, and ultimate harmony. Whether you're meditating, practicing yoga, or simply looking to carry a symbol of serenity close to your heart, this design is inspired to inspire inner calm and mindfulness.",
                  style: GoogleFonts.inter(height: 1.6, color: Colors.black87),
                ),
                const SizedBox(height: 30),
                Image.asset(
                    _allImages.length > 1 ? _allImages[1] : _allImages[0]),
                const SizedBox(height: 30),
                _buildBulletPoint("Elegant and Comfortable Chain",
                    "Comes with a matching chain that's lightweight, hypoallergenic, and adjustable, providing comfort for everyday wear."),
                const SizedBox(height: 10),
                _buildBulletPoint("Gift of Peace",
                    "Perfect for gifting on any occasion, this ${widget.product['name']} is more than a piece of jewelry—it's a heartfelt offering of peace, positivity, and protection."),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBulletPoint(String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("♦ ", style: TextStyle(color: Colors.blue)),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.inter(color: Colors.black, height: 1.6),
              children: [
                TextSpan(
                    text: "$title: ",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          Text(
            "Customer Reviews",
            style: GoogleFonts.bodoniModa(
                fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text("5.0",
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5,
                (_) => const Icon(Icons.star, color: Colors.orange, size: 24)),
          ),
          const SizedBox(height: 8),
          const Text("8 reviews", style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 30),
          _buildReviewBar("5 Star", 1.0, "8"),
          _buildReviewBar("4 Star", 0.0, "0"),
          _buildReviewBar("3 Star", 0.0, "0"),
          _buildReviewBar("2 Star", 0.0, "0"),
          _buildReviewBar("1 Star", 0.0, "0"),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero),
                    ),
                    child: Text("Write a review",
                        style: GoogleFonts.inter(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 45,
                width: 45,
                decoration:
                    BoxDecoration(border: Border.all(color: Colors.black12)),
                child: const Icon(Icons.tune),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _buildDetailedReviewGrid(),
        ],
      ),
    );
  }

  Widget _buildDetailedReviewGrid() {
    final reviews = [
      {'name': 'Pratap K. s.', 'stars': 5},
      {'name': 'Monu s.', 'stars': 5},
      {'name': 'Aman', 'stars': 5},
      {'name': 'Vikas', 'stars': 5},
      {'name': 'Manna', 'stars': 5},
      {'name': 'Rahul', 'stars': 5},
      {'name': 'Santhosh', 'stars': 5},
      {'name': 'Swapnil y. p.', 'stars': 5},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.8,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                  children: List.generate(
                      5,
                      (_) => const Icon(Icons.star,
                          color: Colors.orange, size: 12))),
              const SizedBox(height: 8),
              Text(reviews[index]['name'] as String,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSiddhiBanner() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset("assets/images/accessories/image_1526x847_70.png",
                width: double.infinity, height: 300, fit: BoxFit.cover),
            Container(
                color: Colors.black.withOpacity(0.3),
                width: double.infinity,
                height: 300),
            Column(
              children: [
                Text("Siddhi / Energized",
                    style: GoogleFonts.bodoniModa(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text("Not Just a Product, A Divine Connection",
                    style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScrollingTextBanner() {
    return Container(
      color: const Color(0xFFF9F9F9),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Text("Trusted by Spiritual Souls Across India ❤️",
                      style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 20),
                  const Text("♦", style: TextStyle(color: Colors.black26)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesignedWithDevotionSection() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.ac_unit, size: 40, color: Colors.black),
          const SizedBox(height: 30),
          Text("Designed with Devotion",
              style: GoogleFonts.bodoniModa(
                  fontSize: 36, fontWeight: FontWeight.w700)),
          const SizedBox(height: 30),
          Text(
            "Every Dakshis product is more than just jewelry — it is a blessing. From Rudraksha malas to sacred lockets, each piece is carefully sourced, crafted, and energized to carry divine energy. We are committed to offering the best quality at the most affordable price, so that spirituality is accessible to everyone. When you wear Dakshis, you don’t just wear an ornament — you carry faith, positivity, and protection with you every day.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
                height: 1.8, fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQsSection() {
    return Container(
      color:
          const Color(0xFFF5F5F0), // Off-white/Cream background from reference
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          Text("FREQUENTLY ASKED QUESTIONS",
              textAlign: TextAlign.center,
              style: GoogleFonts.bodoniModa(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          const SizedBox(height: 40),
          _buildFAQItem(Icons.local_shipping_outlined,
              "How long until I have my jewelry?"),
          _buildFAQItem(Icons.replay_outlined, "What is your Return Policy"),
          _buildFAQItem(
              Icons.inventory_2_outlined, "How can I track my order?"),
          _buildFAQItem(Icons.help_outline, "Are your products authentic?"),
        ],
      ),
    );
  }

  Widget _buildFAQItem(IconData icon, String title) {
    return Container(
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black12))),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.black87, size: 20),
        title: Text(title,
            style:
                GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
        shape: const RoundedRectangleBorder(),
      ),
    );
  }

  Widget _buildWhyChooseDakshisSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: Column(
        children: [
          Text("AUTHENTICITY • DEVOTION • AFFORDABILITY",
              style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.black54)),
          const SizedBox(height: 16),
          Text("Why Choose Dakshis?",
              style: GoogleFonts.bodoniModa(
                  fontSize: 32, fontWeight: FontWeight.w700)),
          const SizedBox(height: 60),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFeatureColumn("5 lakh+ Happy Soul",
                  "5 Lakh+ happy customers across India proudly wear Dakshis as a symbol of faith."),
              const SizedBox(width: 20),
              _buildFeatureColumn("100% Authentic",
                  "Every Rudraksha & Gemstone is sourced from trusted origins and carries genuine energy."),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureColumn(String title, String desc) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.bodoniModa(
                  fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(desc,
              style: GoogleFonts.inter(
                  fontSize: 12, height: 1.6, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildYouMayAlsoLikeSection() {
    // Get 4 random products or just the first 4 for now
    final relatedProducts = AccessoriesConfig.allProducts.take(4).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text("You may also like",
              style: GoogleFonts.bodoniModa(
                  fontSize: 32, fontWeight: FontWeight.w700)),
          const SizedBox(height: 40),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.52,
              crossAxisSpacing: 12,
              mainAxisSpacing: 20,
            ),
            itemCount: relatedProducts.length,
            itemBuilder: (context, index) {
              return _buildRelatedProductCard(relatedProducts[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () => Get.off(
          () => AccessoriesProductDetailScreen(product: product),
          preventDuplicates: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Image.asset(product['image'], fit: BoxFit.cover),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: const Color(0xFFC8E6C9),
                  child: Text("Save ${product['discount']}%",
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.add, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text("DAKSHIS",
              style: GoogleFonts.inter(
                  fontSize: 10,
                  color: Colors.black54,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 6),
          Text(product['name'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.bold, height: 1.4)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text("Rs. ${product['salePrice']}.00",
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text("Rs. ${product['regularPrice']}.00",
                  style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.black26,
                      decoration: TextDecoration.lineThrough)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ...List.generate(
                  5,
                  (_) =>
                      const Icon(Icons.star, color: Colors.orange, size: 12)),
              const SizedBox(width: 4),
              const Text("(12)",
                  style: TextStyle(fontSize: 10, color: Colors.black45)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFullEnhancedFooter() {
    return Container(
      color: const Color(0xFF2C2521),
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              _buildFeatureItemWhite(Icons.inventory_2_outlined, "Free returns",
                  "Free return for 7 days"),
              _buildFeatureItemWhite(
                  Icons.chat_bubble_outline, "Customer Chat", "+91 8866845523"),
            ],
          ),
          const SizedBox(height: 50),
          Row(
            children: [
              _buildFeatureItemWhite(Icons.local_shipping_outlined,
                  "Free shipping", "Express delivery worldwide"),
              _buildFeatureItemWhite(Icons.verified_user_outlined,
                  "Secure payment", "Rupay, UPI, Visa, Mastercard"),
            ],
          ),
          const SizedBox(height: 60),
          const Divider(color: Colors.white10),
          const SizedBox(height: 40),
          Text(
            "Founded in 2023, Dakshis brings you authentic Rudraksha, Karungali, and sacred jewelry",
            style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                height: 1.6),
          ),
          const SizedBox(height: 12),
          Text("Best quality at the most affordable price",
              style: GoogleFonts.inter(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 60),
          Wrap(
            spacing: 20,
            runSpacing: 15,
            children: [
              Text("Refund policy",
                  style:
                      GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
              Text("Privacy policy",
                  style:
                      GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
              Text("Terms of service",
                  style:
                      GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
              Text("Shipping policy",
                  style:
                      GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
              Text("Contact information",
                  style:
                      GoogleFonts.inter(color: Colors.white70, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 60),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("© 2026, DAKSHIS Powered by Shopify",
                  style:
                      GoogleFonts.inter(color: Colors.white38, fontSize: 10)),
              Container(
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.arrow_upward,
                    size: 20, color: Colors.black),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItemWhite(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 16),
          Text(title,
              style: GoogleFonts.bodoniModa(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildReviewBar(String label, double value, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 50,
              child: Text(label, style: const TextStyle(fontSize: 12))),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.black12,
              valueColor: const AlwaysStoppedAnimation(Colors.orange),
              minHeight: 10,
            ),
          ),
          const SizedBox(width: 10),
          Text(count, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildStickyFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5))
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF967241),
            shape:
                const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            elevation: 0,
          ),
          child: Text("ADD TO CART",
              style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
        ),
      ),
    );
  }
}

class BespokeTimer extends StatefulWidget {
  final String title;
  final Duration endTime;

  const BespokeTimer({
    super.key,
    required this.title,
    required this.endTime,
  });

  @override
  State<BespokeTimer> createState() => _BespokeTimerState();
}

class _BespokeTimerState extends State<BespokeTimer> {
  late Duration _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.endTime;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remaining.inSeconds > 0) {
            _remaining = _remaining - const Duration(seconds: 1);
          } else {
            _timer?.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border:
            Border.all(color: Colors.black.withValues(alpha: 0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.auto_awesome,
                    color: Color(0xFF967241), size: 14),
                const SizedBox(width: 8),
                Text(
                  widget.title.toUpperCase(),
                  style: GoogleFonts.bodoniModa(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.auto_awesome,
                    color: Color(0xFF967241), size: 14),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              children: [
                Text(
                  "OFFER EXPIRES IN",
                  style: GoogleFonts.inter(
                    color: Colors.black45,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildBlock(_format(_remaining.inDays), "DAYS"),
                    _buildDivider(),
                    _buildBlock(_format(_remaining.inHours % 24), "HRS"),
                    _buildDivider(),
                    _buildBlock(_format(_remaining.inMinutes % 60), "MINS"),
                    _buildDivider(),
                    _buildBlock(_format(_remaining.inSeconds % 60), "SECS"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlock(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.w300,
            color: Colors.black,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 8,
            color: Colors.black38,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        ":",
        style: TextStyle(
          fontSize: 24,
          color: Colors.black.withValues(alpha: 0.05),
          fontWeight: FontWeight.w200,
        ),
      ),
    );
  }
}
