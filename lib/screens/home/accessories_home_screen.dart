import 'package:HSCustomerDemo/screens/products/accessories_product_detail_screen.dart';
import 'package:HSCustomerDemo/widgets/accessories_drawer.dart';
import 'package:HSCustomerDemo/widgets/marquee_banner.dart';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AccessoriesHomeScreen extends StatelessWidget {
  const AccessoriesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      drawer: const AccessoriesDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTopAnnouncement(),
            _buildFullWidthBanner("Divine Bestsellers", "RESTOCKED FAVORITES",
                "https://picsum.photos/800/600?random=1"),
            _buildSpiritualUniverseSection(),
            _buildFullWidthBanner("Sacred Essentials", "EVERYDAY DIVINITY",
                "https://picsum.photos/800/600?random=2"),
            _buildImageOnlyBanner("https://picsum.photos/800/600?random=3"),
            _buildSectionTitle("Trending Now"),
            _buildProductGrid(),
            _buildTestimonialSection(),
            _buildInstagramSection(),
            _buildFooterFeatures(),
            _buildBottomFooter(),
            const SizedBox(height: 40),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.white,
        mini: true,
        child: const Icon(Icons.arrow_upward, color: Colors.black),
      ),
    );
  }

  Widget _buildTopAnnouncement() {
    return const MarqueeBanner(
      text:
          "Free Shipping on 1st Order | Hurry Up!! | Order Now | Get Flat ₹50/- Off",
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final storeNameController = Get.find<StoreNameController>();
    return AppBar(
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.black, size: 28),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Obx(() => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              storeNameController.storeName.value,
              style: GoogleFonts.bodoniModa(
                fontSize: 34,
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: Colors.black.withOpacity(0.05)),
      ),
    );
  }

  Widget _buildFullWidthBanner(String title, String subtitle, String imageUrl) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Image.network(
          imageUrl,
          width: double.infinity,
          height: 350,
          fit: BoxFit.cover,
        ),
        Container(
          height: 350,
          width: double.infinity,
          color: Colors.black.withOpacity(0.15),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              subtitle,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.bodoniModa(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () =>
                  Get.to(() => const AccessoriesProductDetailScreen()),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 1),
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
              ),
              child: Text(
                "SHOP NOW",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageOnlyBanner(String imageUrl) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Image.network(
          imageUrl,
          width: double.infinity,
          height: 400,
          fit: BoxFit.cover,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: OutlinedButton(
            onPressed: () =>
                Get.to(() => const AccessoriesProductDetailScreen()),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white, width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              backgroundColor: Colors.black.withOpacity(0.1),
              shape:
                  const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "SHOP NOW",
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_outward, color: Colors.white, size: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpiritualUniverseSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Spiritual Universe",
            style: GoogleFonts.bodoniModa(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Explore Rudraksha malas, Karungali malas, and sacred jewelry crafted for peace, prosperity, and divine energy.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.black87,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30),
          _buildImageOnlyBanner("https://picsum.photos/800/800?random=4"),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: GoogleFonts.bodoniModa(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62, // Added more vertical space
        crossAxisSpacing: 12,
        mainAxisSpacing: 20,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return _buildProductCard(index);
      },
    );
  }

  Widget _buildProductCard(int index) {
    return GestureDetector(
      onTap: () => Get.to(() => const AccessoriesProductDetailScreen()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.zero, // strictly edgy corners
                  child: Image.network(
                    "https://picsum.photos/500/600?random=$index",
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    color: Colors.black.withOpacity(0.7), // Grayscale tag
                    child: Text(
                      "Save ${60 + index}%",
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.zero,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.add, size: 20, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "DAKSHIS",
            style: GoogleFonts.inter(
                fontSize: 10,
                color: Colors.black54,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            "LORD MAHADEV NECKLACE COMBO",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                "Rs. 399.00",
                style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Text(
                "Rs. 1,299.00",
                style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.black26,
                    decoration: TextDecoration.lineThrough),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialSection() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF9F9F9), // Subtle light grey for minimalism
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
      margin: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Text(
            "Dakshis was born with a simple dream to make spirituality affordable for everyone. We bring the best quality Rudraksha, Karungali, and sacred jewelry at prices every devotee can trust.",
            textAlign: TextAlign.center,
            style: GoogleFonts.bodoniModa(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "At Dakshis, you don't just wear ornaments, you carry blessings, faith, and positivity.",
            textAlign: TextAlign.center,
            style: GoogleFonts.bodoniModa(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 40),
          Container(
            height: 1,
            width: 40,
            color: Colors.black,
          ),
          const SizedBox(height: 20),
          Text(
            "ANIKET, FOUNDER OF DAKSHIS.",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstagramSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          Text(
            "DAILY BLESSINGS & INSPIRATION",
            style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Text(
            "Follow us on Instagram",
            style: GoogleFonts.bodoniModa(
                fontSize: 32, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Text(
            "@DAKSHIS.COM_",
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterFeatures() {
    return Container(
      color: Colors.black, // True black footer
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              _buildFeatureItem(Icons.inventory_2_outlined, "Free returns",
                  "Free return for 7 days"),
              _buildFeatureItem(
                  Icons.chat_bubble_outline, "Customer Chat", "+91 8866845523"),
            ],
          ),
          const SizedBox(height: 50),
          Row(
            children: [
              _buildFeatureItem(Icons.local_shipping_outlined, "Free shipping",
                  "Express delivery worldwide"),
              _buildFeatureItem(Icons.verified_user_outlined, "Secure payment",
                  "Rupay, UPI, Visa, Mastercard"),
            ],
          ),
          const SizedBox(height: 80),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Founded in 2023, Dakshis brings you authentic Rudraksha, Karungali, and sacred jewelry",
                  style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                      letterSpacing: 0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  "Best quality at the most affordable price",
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.bodoniModa(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomFooter() {
    return Container(
      width: double.infinity,
      color: Colors.black, // Match the rest of the dark footer
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        children: [
          Divider(color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Refund policy",
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 10)),
              Text("Privacy policy",
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 10)),
              Text("Terms of service",
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 10)),
              Text("Shipping policy",
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text("Contact information",
                style: GoogleFonts.inter(color: Colors.white, fontSize: 10)),
          ),
          const SizedBox(height: 40),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "© 2026, DAKSHIS Powered by Shopify",
              style: GoogleFonts.inter(color: Colors.white38, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
