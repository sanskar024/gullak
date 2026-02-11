import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../gold_sip/gold_sip_controller.dart';
import 'investment_options_screen.dart';
import '../home/homepage.dart';
import '../jewellery/schemes/jewellery_schemes_dashboard.dart';
import '../home/jewellery2_category_screen.dart';
import 'package:HSCustomerDemo/screens/gullak/silver_details_screen.dart';
import 'coin_delivery/coin_delivery_landing_screen.dart';
import 'package:ionicons/ionicons.dart';

class GullakHomeScreen extends StatefulWidget {
  const GullakHomeScreen({super.key});

  @override
  State<GullakHomeScreen> createState() => _GullakHomeScreenState();
}

class _GullakHomeScreenState extends State<GullakHomeScreen> {
  late ScrollController _scrollController;
  late Timer _timer;
  final controller = Get.put(GoldSipController());

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_scrollController.hasClients) {
        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.jumpTo(_scrollController.position.pixels + 1);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color yellowBg = Color(0xFFFFC636);
    const Color darkGreen = Color(0xFF1B4D3E);
    const Color creamBg = Color(0xFFFFF8E1);

    return Scaffold(
      backgroundColor: yellowBg,
      appBar: AppBar(
        backgroundColor:
            Colors.transparent, // Transparent to show background image
        elevation: 0,
        toolbarHeight: 48,
        leadingWidth: 56,
        leading: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  height: 2.5,
                  width: 22,
                  color: const Color(0xFF2D2D2D),
                  margin: const EdgeInsets.only(bottom: 5)),
              Container(
                  height: 2.5,
                  width: 22,
                  color: const Color(0xFF2D2D2D),
                  margin: const EdgeInsets.only(bottom: 5)),
              Container(height: 2.5, width: 15, color: const Color(0xFF2D2D2D)),
            ],
          ),
        ),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1C1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sensors, color: Color(0xFFD32F2F), size: 14),
              const SizedBox(width: 6),
              Obx(() => Text(
                    "₹${NumberFormat("#,##0.00").format(controller.liveGoldRate.value)}/gm",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D2D2D),
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          _circleIcon(
              Icons.card_giftcard, const Color(0xFF9C27B0)), // Gift Icon
          const SizedBox(width: 8),
          _circleIcon(
              Icons.chat_bubble_outline, const Color(0xFF9C27B0)), // Chat Icon
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Hero Section
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  height: 340,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                          'assets/images/gullak/gold_backdrop_gullak.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      const SizedBox(height: 16),
                      Text(
                        "TOTAL SAVINGS",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2.0,
                          color: const Color(0xFF795548), // Brownish Gold
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹501",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1B4D3E),
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2)),
                          ],
                          border:
                              Border.all(color: Colors.orange.withOpacity(0.1)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.confirmation_number,
                                color: Colors.amber, size: 16),
                            const SizedBox(width: 6),
                            RichText(
                                text: TextSpan(children: [
                              TextSpan(
                                  text: "₹501 ",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      fontSize: 12)),
                              TextSpan(
                                  text: "Gullak Cash",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                      fontSize: 12)),
                            ])),
                            const SizedBox(width: 6),
                            const Icon(Icons.lock_outline,
                                size: 14, color: Colors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _showSummaryBottomSheet(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("View details",
                                style: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF1B4D3E),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                            const SizedBox(width: 3),
                            const Icon(Icons.arrow_forward,
                                size: 14, color: Color(0xFF1B4D3E)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Get.to(() => const InvestmentOptionsScreen());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: darkGreen,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: Text("Invest more",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    _showWithdrawBottomSheet(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFF8E5),
                                  foregroundColor: darkGreen,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: Text("Withdraw",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: const Color(
                                            0xFF1B4D3E), // Dark Green Text
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Container(
              decoration: const BoxDecoration(
                color: creamBg,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Invest Now, Don't Wait",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    width: double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFF144535),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                            child: CustomPaint(painter: GridPainter())),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFFFF1C1),
                                    borderRadius: BorderRadius.circular(4)),
                                child: Text("GOLD ON A BULL RUN",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        color: const Color(0xFF8D7B4B))),
                              ),
                              const SizedBox(height: 8),
                              RichText(
                                  text: TextSpan(
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16, height: 1.2),
                                      children: const [
                                    TextSpan(
                                        text: "Gold Prices are ",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold)),
                                    TextSpan(
                                        text: "Rising High!",
                                        style: TextStyle(
                                            color: Color(0xFFFFD54F),
                                            fontWeight: FontWeight.bold)),
                                  ])),
                              const SizedBox(height: 4),
                              Text("Don't miss out!",
                                  style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white70, fontSize: 12)),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFF1C1),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 0),
                                  minimumSize: const Size(0, 32),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Text("Invest Now",
                                        style: TextStyle(fontSize: 12)),
                                    SizedBox(width: 4),
                                    Icon(Icons.arrow_forward, size: 12),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: -10,
                          bottom: 20,
                          child: Icon(Icons.trending_up,
                              size: 90, color: Colors.white.withOpacity(0.1)),
                        ),
                        const Positioned(
                          right: 20,
                          bottom: 20,
                          child: Text("🪙", style: TextStyle(fontSize: 36)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Trending",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Invest everyday",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2D2D2D))),
                                const SizedBox(height: 6),
                                Text(
                                    "Take care of your savings daily to get good returns",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: Colors.grey[700],
                                        height: 1.4)),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF265C4B),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 0),
                                    minimumSize: const Size(0, 34),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text("Start SIP",
                                          style: TextStyle(fontSize: 12)),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward, size: 12),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: SizedBox(
                            height: 130,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  top: 0,
                                  child: Container(
                                      width: 100,
                                      decoration: BoxDecoration(
                                          color: const Color(0xFFFFCC80)
                                              .withOpacity(0.4),
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(80),
                                            bottomLeft: Radius.circular(80),
                                            topRight: Radius.circular(20),
                                            bottomRight: Radius.circular(20),
                                          ))),
                                ),
                                Positioned(
                                  right: 20,
                                  bottom: 20,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: const [
                                      Text("🚿",
                                          style: TextStyle(fontSize: 30)),
                                      SizedBox(height: 5),
                                      Padding(
                                        padding: EdgeInsets.only(right: 30.0),
                                        child: Text("🪴",
                                            style: TextStyle(fontSize: 30)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("DISCOVER",
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: Colors.grey[500])),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("g",
                                style: GoogleFonts.libreBaskerville(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[700])),
                            const SizedBox(width: 4),
                            Text("Gullak",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF2D2D2D))),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                Transform.rotate(
                                    angle: -0.5,
                                    child: Container(
                                        width: 2,
                                        height: 6,
                                        color: Colors.amber[700])),
                                const SizedBox(height: 2),
                                Row(children: [
                                  Container(
                                      width: 2,
                                      height: 6,
                                      color: Colors.amber[700]),
                                  const SizedBox(width: 4),
                                  Container(
                                      width: 2,
                                      height: 6,
                                      color: Colors.amber[700])
                                ]),
                              ],
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.0,
                      children: [
                        _featureCard("Silver", "Start with ₹50/day",
                            "assets/images/gullak/scoin.png", onTap: () {
                          Get.to(() => SilverDetailsScreen());
                        }),
                        _featureCard("Store", "Shop gold & silver products",
                            "assets/images/gullak/gift.png", onTap: () {
                          Get.to(() => const Jewellery2CategoryScreen());
                        }),
                        _featureCard("Coin delivery", "At your doorstep",
                            "assets/images/gullak/cd.png", imageScale: 1.25,
                            onTap: () {
                          Get.to(() => const CoinDeliveryLandingScreen());
                        }),
                        _featureCard("Jewellery Schemes", "Now on Gullak",
                            "assets/images/gullak/chainshow.png",
                            imageScale: 0.95, onTap: () {
                          Get.to(() => const JewellerySchemesDashboard());
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        side: const BorderSide(color: darkGreen),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        backgroundColor: Colors.white,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("View all products",
                              style: GoogleFonts.plusJakartaSans(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward,
                              size: 16, color: darkGreen),
                        ],
                      ),
                    ),
                  ),

                  // PARTNERS CAROUSEL (Refined High Fidelity)
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Our trusted partners",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 65,
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      itemCount: 1000,
                      itemBuilder: (context, index) {
                        final partners = [
                          "tbz",
                          "TANISHQ",
                          "JOS ALUKKAS",
                          "Mia",
                          "Reliance Jewels",
                          "BHIMA",
                          "KALYAN",
                          "Joyalukkas"
                        ];
                        final name = partners[index % partners.length];
                        return _buildPartnerLogoCard(name);
                      },
                    ),
                  ),

                  // GULLAK GOLD IQ
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Gullak Gold IQ",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 260,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _iqCardUpdated(
                            "Evolution of Gold in\nIndependent India",
                            _goldGrowthGraphic(),
                            const Color(0xFFFBE4C4)),
                        _iqCardUpdated("Compounding\neffect simplified",
                            _coinStackGraphic(), const Color(0xFFFBE4C4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () {},
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("View All",
                              style: GoogleFonts.plusJakartaSans(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const Icon(Icons.arrow_forward,
                              size: 16, color: darkGreen),
                        ],
                      ),
                    ),
                  ),

                  // SPOTLIGHT (Refined with CNBC/NPCI)
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Gullak Spotlight",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE082),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 150,
                          child: Stack(
                            children: [
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 0,
                                width: 120,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFD54F),
                                    borderRadius: const BorderRadius.only(
                                        topRight: Radius.circular(16)),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 120,
                                top: 0,
                                bottom: 0,
                                width: 60,
                                child: Transform(
                                  transform: Matrix4.skewX(-0.3),
                                  child:
                                      Container(color: const Color(0xFFFFD54F)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.filter_vintage,
                                                  color: Colors.blue, size: 18),
                                              SizedBox(width: 4),
                                              Text("CNBC",
                                                  style: GoogleFonts.roboto(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: Colors.grey[800],
                                                      fontSize: 13)),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text("NPCI",
                                              style: GoogleFonts.exo2(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF1A237E),
                                                  fontStyle: FontStyle.italic)),
                                          Container(
                                              height: 1,
                                              width: 100,
                                              color: Colors.grey),
                                          const SizedBox(height: 4),
                                          Text("भारतीय राष्ट्रीय भुगतान निगम",
                                              style: GoogleFonts
                                                  .notoSansDevanagari(
                                                      fontSize: 8,
                                                      color: Colors.grey[700])),
                                          Text(
                                              "NATIONAL PAYMENTS CORPORATION OF INDIA",
                                              style: GoogleFonts.roboto(
                                                  fontSize: 6,
                                                  color: Colors.grey[700])),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                          color: Colors.black,
                                          shape: BoxShape.circle),
                                      child: Icon(Icons.arrow_outward,
                                          color: Colors.white, size: 16),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          height: 65,
                                          width: 65,
                                          decoration: BoxDecoration(
                                              color: const Color(0xFFFFF8E1),
                                              shape: BoxShape.circle),
                                          child: Center(
                                              child: Text("g",
                                                  style: GoogleFonts
                                                      .libreBaskerville(
                                                          fontSize: 36,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: const Color(
                                                              0xFFFFCA28)))),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFB74D),
                            borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16)),
                          ),
                          child: Text("LATEST NEWS",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 3,
                                  color: const Color(0xFF3E2723))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("India's first 1-Click investing feature",
                        style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: const Color(0xFF2D2D2D))),
                  ),

                  const SizedBox(height: 24),
                  Container(
                    color: const Color(0xFF144535),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Icon(Icons.shield, color: Color(0xFFC5A059), size: 36),
                        const SizedBox(height: 10),
                        Text("How is your Gold & Silver\nprotected?",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: creamBg)),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 140,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _securityCardDetail(
                                  "Real Physical Gold & Silver",
                                  "Every gram you buy is actual 24K physical gold & 999 Silver",
                                  Icons.grid_goldenratio),
                              _securityCardDetail(
                                  "100% Insured",
                                  "Your gold is stored in secured vaults and protected",
                                  Icons.verified_user),
                              _securityCardDetail(
                                  "Secure Storage",
                                  "Stored in Brinks and Sequel vaults",
                                  Icons.lock),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text("Know More",
                            style: GoogleFonts.plusJakartaSans(
                                color: creamBg,
                                fontSize: 14,
                                decoration: TextDecoration.underline)),
                        const SizedBox(height: 16),
                        Divider(
                            color: Colors.white24, indent: 40, endIndent: 40),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _footerInfoCol("Gold Bought from",
                                "largest refinery", "AUGMONT"),
                            _footerInfoCol("Stored with secure",
                                "vault manager", "SEQUEL"),
                            _footerInfoCol(
                                "Audited by", "third-party auditors", "Valgo"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // SUPPORT (Revised to match reference)
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text("Support",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E5), // Light cream
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.headset_mic,
                                size: 20, color: Color(0xFF1B4D3E)),
                            const SizedBox(width: 10),
                            Text("Need Help?",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2D2D2D))),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF144535),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          child: Row(children: const [
                            Text("Contact us", style: TextStyle(fontSize: 12)),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 14),
                          ]),
                        ),
                      ],
                    ),
                  ),

                  // WHITE SECURITY SECTION (New Reference)
                  const SizedBox(height: 24),
                  Container(
                    color: Colors.white, // Explicit white background
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Text("Your money\nis 100% secured!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                height: 1.2)),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                              "Your asset is stored in secured vaults at Augmont and available to withdraw anytime",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  height: 1.5)),
                        ),
                        const SizedBox(height: 20),
                        // 3 Column Security Logos
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Augmont
                              Expanded(
                                child: Column(
                                  children: [
                                    Text("Gold Refinery",
                                        style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12, color: Colors.grey)),
                                    const SizedBox(height: 8),
                                    Text("AUGMONT",
                                        style: GoogleFonts.playfairDisplay(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                            letterSpacing: 1)),
                                  ],
                                ),
                              ),
                              Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey[300]),
                              // BIS
                              Expanded(
                                  child: Column(
                                children: [
                                  Text("24K Hallmark",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.change_history,
                                          size: 14,
                                          color: Colors.grey[
                                              600]), // Triangle placeholder
                                      const SizedBox(width: 4),
                                      Text("BIS",
                                          style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey[600])),
                                    ],
                                  ),
                                ],
                              )),
                              Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey[300]),
                              // Sequel
                              Expanded(
                                  child: Column(
                                children: [
                                  Text("Secured By",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.castle_outlined,
                                          size: 14, color: Colors.grey[600]),
                                      const SizedBox(width: 4),
                                      Text("Sequel",
                                          style: GoogleFonts.lato(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey[600])),
                                    ],
                                  ),
                                ],
                              )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // PARTNERS GRID (As per image)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Our trusted partners",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600])),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildPartnerLogoCard("KALYAN"),
                              _buildPartnerLogoCard("TANISHQ"),
                              _buildPartnerLogoCard("GRT"), // New
                              _buildPartnerLogoCard("Joyalukkas"),
                              _buildPartnerLogoCard("JOS ALUKKAS"),
                              _buildPartnerLogoCard("BHIMA"),
                              _buildPartnerLogoCard("Caratlane"), // New
                              _buildPartnerLogoCard("GIVA"), // New
                              _buildPartnerLogoCard("Mia"),
                              _buildPartnerLogoCard("Reliance Jewels"),
                              _buildPartnerLogoCard("tbz"),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),
                        Text("Finterscale Technology Pvt Ltd.",
                            style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                              "4th floor, Building 387, Koramangala 4th Block, Bengaluru, 560034",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey[500], fontSize: 12)),
                        ),

                        // Footer Graphic (Safe)
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 120,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              // Mountains/Background
                              Positioned(
                                bottom: 0,
                                child: CustomPaint(
                                  size: Size(
                                      MediaQuery.of(context).size.width, 100),
                                  painter: FooterHillPainter(),
                                ),
                              ),
                              // Safe Box
                              Positioned(
                                  bottom: 0,
                                  left: 30, // As per image
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: Colors.amber[200],
                                      border: Border.all(
                                          color: const Color(0xFFFFA000),
                                          width: 2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Stack(
                                      children: [
                                        // Safe Door
                                        Positioned(
                                          top: 10,
                                          bottom: 10,
                                          left: 10,
                                          right: 10,
                                          child: Container(
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: const Color(
                                                        0xFFFFA000)),
                                                color: Colors.amber[100]),
                                          ),
                                        ),
                                        // Lock Dial
                                        Center(
                                          child: CircleAvatar(
                                            radius: 20,
                                            backgroundColor: Colors.grey[300],
                                            child: Icon(Icons.lock,
                                                color: Colors.grey[700],
                                                size: 20),
                                          ),
                                        ),
                                        // Gold bars inside (peeking)
                                        Positioned(
                                          bottom: 15,
                                          right: 15,
                                          child: Icon(
                                              Icons.account_balance_wallet,
                                              color: Colors.amber,
                                              size: 20),
                                        )
                                      ],
                                    ),
                                  ))
                            ],
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration:
          const BoxDecoration(color: Color(0xFFFFF1C1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 16),
    );
  }

  void _showSummaryBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Summary header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Summary",
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2D2D2D))),
                  Row(
                    children: [
                      Text("View Details",
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1B8A6B))),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward,
                          size: 14, color: Color(0xFF1B8A6B)),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF7F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // TOTAL row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("TOTAL",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.0,
                                      color: Colors.grey[500])),
                              const SizedBox(height: 6),
                              Text("₹501",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF2D2D2D))),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(children: [
                                  TextSpan(
                                      text: "into ",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          color: Colors.grey[600])),
                                  TextSpan(
                                      text: "0g Gold",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF2D2D2D))),
                                ]),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // ABS toggle
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      margin: const EdgeInsets.only(left: 2),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text("ABS",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[500])),
                                const SizedBox(width: 4),
                                Icon(Icons.info_outline,
                                    size: 14, color: Colors.grey[400]),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // 0% indicator
                            Row(
                              children: [
                                Icon(Icons.trending_up,
                                    size: 16, color: Colors.green[600]),
                                const SizedBox(width: 4),
                                Text("0%",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green[600])),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Divider
                    Container(height: 1, color: Colors.grey.withOpacity(0.15)),

                    const SizedBox(height: 16),

                    // INVESTED | REWARDS row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("INVESTED",
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                          color: Colors.grey[500])),
                                  const SizedBox(width: 4),
                                  Icon(Icons.info_outline,
                                      size: 12, color: Colors.grey[400]),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text("₹0",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2D2D2D))),
                            ],
                          ),
                        ),
                        Container(
                            width: 1,
                            height: 40,
                            color: Colors.grey.withOpacity(0.2)),
                        Expanded(
                          child: Column(
                            children: [
                              Text("REWARDS",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                      color: Colors.grey[500])),
                              const SizedBox(height: 6),
                              Text("₹501",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2D2D2D))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Gullak Cash banner
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3C4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("👛 ", style: TextStyle(fontSize: 18)),
                    Text("Gullak Cash: ",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF2D2D2D))),
                    Text("₹501",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2D2D2D))),
                    const SizedBox(width: 8),
                    Icon(Icons.lock_outline, size: 16, color: Colors.grey[600]),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Reports section
              Text("Reports",
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D2D2D))),

              const SizedBox(height: 16),

              // Capital Gains
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.pie_chart_outline,
                          size: 20, color: Color(0xFF5D5D5D)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text("Capital Gains",
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D2D2D))),
                    ),
                    Icon(Icons.arrow_forward,
                        size: 18, color: Colors.grey[400]),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Statements
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.description_outlined,
                          size: 20, color: Color(0xFF5D5D5D)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text("Statements",
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D2D2D))),
                    ),
                    Icon(Icons.arrow_forward,
                        size: 18, color: Colors.grey[400]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showWithdrawBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 32),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Warning icon
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFEF7B7B),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.priority_high_rounded,
                  color: Colors.white, size: 32),
            ),

            const SizedBox(height: 28),

            // Message
            Text(
              "You cannot withdraw Gullak Cash of\n\u20b9501.",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D2D2D),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 32),

            // Got it button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4D3E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text("Got it",
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),

            const SizedBox(height: 16),

            // View T&Cs
            GestureDetector(
              onTap: () {},
              child: Text("View T&Cs",
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1B8A6B))),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _featureCard(String title, String subtitle, String imagePath,
      {VoidCallback? onTap, double imageScale = 1.1}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFDAC0A3).withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image — zoomed slightly, with ground shadow beneath
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Ground shadow — thin ellipse at the bottom
                      Positioned(
                        bottom: 2,
                        child: Container(
                          width: 60,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Image
                      Transform.scale(
                        scale: imageScale,
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Text — always at the bottom, same position for all cards
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D2D2D))),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: const Color(0xFF5D5D5D),
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerLogoCard(String name) {
    // Specific logic for each brand to mimic logo
    Widget content;
    Color borderColor = Colors.grey.withOpacity(0.3);

    switch (name) {
      case "tbz":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("tbz",
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    height: 1)),
            Text("The original since 1864",
                style: GoogleFonts.lato(fontSize: 6, color: Colors.black)),
          ],
        );
        break;
      case "TANISHQ":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("T",
                style: GoogleFonts.cinzel(
                    fontSize: 16,
                    color: Color(0xFFC6A664),
                    fontWeight: FontWeight.bold)),
            Text("TANISHQ",
                style: GoogleFonts.cinzel(
                    fontSize: 11, color: Color(0xFFC6A664), letterSpacing: 1)),
          ],
        );
        break;
      case "JOS ALUKKAS":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("JOS",
                    style: GoogleFonts.lato(
                        fontSize: 10, fontWeight: FontWeight.bold)),
                Icon(Icons.filter_vintage, size: 10, color: Colors.amber),
                Text("ALUKKAS",
                    style: GoogleFonts.lato(
                        fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        );
        break;
      case "Mia":
        content = Text("Mia",
            style: GoogleFonts.sacramento(
                fontSize: 22,
                color: Colors.black,
                fontWeight: FontWeight.bold));
        break;
      case "Reliance Jewels":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.diamond_outlined, size: 14),
            Text("Reliance Jewels",
                style: GoogleFonts.playfairDisplay(
                    fontSize: 8,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
          ],
        );
        break;
      case "BHIMA":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("BHIMA",
                style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: Colors.red[800],
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
            Container(height: 2, width: 30, color: Colors.amber),
          ],
        );
        break;
      case "KALYAN":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("KALYAN",
                style: GoogleFonts.lato(
                    fontSize: 12,
                    color: Colors.red[800],
                    fontWeight: FontWeight.bold)),
            Text("JEWELLERS",
                style: GoogleFonts.lato(fontSize: 6, color: Colors.grey)),
          ],
        );
        break;
      case "Joyalukkas":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite, size: 14, color: Colors.amber),
            Text("Joyalukkas",
                style: GoogleFonts.lato(
                    fontSize: 10,
                    color: Colors.black,
                    fontWeight: FontWeight.bold)),
            Text("World's favourite jeweller",
                style: GoogleFonts.lato(fontSize: 5, color: Colors.grey)),
          ],
        );
        break;
      case "GRT":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("GRT",
                style: GoogleFonts.playfairDisplay(
                    fontSize: 13,
                    color: Colors.red[900],
                    fontWeight: FontWeight.bold)),
            Text("JEWELLERS",
                style: GoogleFonts.lato(fontSize: 6, color: Colors.black)),
          ],
        );
        break;
      case "GIVA":
        content = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("GIVA",
                style: GoogleFonts.playfairDisplay(
                    fontSize: 14, color: Colors.black, letterSpacing: 1)),
            Transform.rotate(
                angle: 0.7,
                child: Container(
                    width: 6, height: 6, color: Colors.black)), // Diamond shape
          ],
        );
        break;
      case "Caratlane":
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_vintage_outlined, color: Colors.purple, size: 12),
            Text("CARATLANE",
                style: GoogleFonts.lato(
                    fontSize: 8,
                    color: Colors.purple[900],
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold)),
          ],
        );
        break;
      default:
        content = Text(name,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 10, fontWeight: FontWeight.bold));
    }

    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      alignment: Alignment.center,
      child: content,
    );
  }

  Widget _iqCardUpdated(String title, Widget graphic, Color bgColor) {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 80,
            child: Center(child: graphic),
          ),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3D2A7).withOpacity(0.4),
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18)),
                ),
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF3E2723),
                      height: 1.2),
                ),
              )),
          Positioned(
            top: 10,
            right: 10,
            child: CircleAvatar(
              backgroundColor: Colors.black.withOpacity(0.1),
              radius: 12,
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goldGrowthGraphic() {
    return SizedBox(
      height: 150,
      width: 200,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
              bottom: 0,
              left: 10,
              child: Text("💰", style: TextStyle(fontSize: 40))),
          Positioned(
              bottom: 0,
              left: 60,
              child: Text("👑", style: TextStyle(fontSize: 40))),
          Positioned(
              bottom: 0,
              right: 40,
              child: Text("🪙", style: TextStyle(fontSize: 50))),
          Positioned(
              top: 20,
              right: 20,
              child: Icon(Icons.trending_up_rounded,
                  size: 100, color: Color(0xFFD4AF37))),
        ],
      ),
    );
  }

  Widget _coinStackGraphic() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: const [
        Text("🪙", style: TextStyle(fontSize: 20)),
        SizedBox(width: 8),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20))
        ]),
        SizedBox(width: 8),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20))
        ]),
        SizedBox(width: 8),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20)),
          Text("🪙", style: TextStyle(fontSize: 20))
        ]),
      ],
    );
  }

  Widget _securityCardDetail(String title, String desc, IconData icon) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 26, color: Colors.amber[700]),
            ],
          ),
          const Spacer(),
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 3),
          Text(desc,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 9, color: Colors.grey[800]),
              maxLines: 2),
        ],
      ),
    );
  }

  Widget _footerInfoCol(String top, String mid, String bot) {
    return Column(
      children: [
        Text(top,
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white70, fontSize: 10)),
        Text(mid,
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white70, fontSize: 10)),
        const SizedBox(height: 4),
        Text(bot,
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
      ],
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class FooterHillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = Color(0xFFFFE0B2).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    var path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width * 0.2, size.height * 0.4);
    path.lineTo(size.width * 0.5, size.height * 0.8);
    path.lineTo(size.width * 0.8, size.height * 0.3);
    path.lineTo(size.width, size.height);

    // Gradient fill
    var gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.orange[50]!,
        Colors.orange[100]!,
      ],
    );
    paint.shader =
        gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
