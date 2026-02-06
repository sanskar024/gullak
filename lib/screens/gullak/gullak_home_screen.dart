import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';

class GullakHomeScreen extends StatefulWidget {
  const GullakHomeScreen({super.key});

  @override
  State<GullakHomeScreen> createState() => _GullakHomeScreenState();
}

class _GullakHomeScreenState extends State<GullakHomeScreen> {
  late ScrollController _scrollController;
  late Timer _timer;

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
      backgroundColor: creamBg,
      appBar: AppBar(
        backgroundColor: yellowBg,
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  height: 3,
                  width: 24,
                  color: const Color(0xFF2D2D2D),
                  margin: const EdgeInsets.only(bottom: 5)),
              Container(
                  height: 3,
                  width: 16,
                  color: const Color(0xFF2D2D2D),
                  margin: const EdgeInsets.only(bottom: 5)),
              Container(height: 3, width: 24, color: const Color(0xFF2D2D2D)),
            ],
          ),
        ),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1C1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sensors, color: Colors.red, size: 16),
              const SizedBox(width: 8),
              Text(
                "15,797.04/gm",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
            ],
          ),
        ),
        actions: [
          _circleIcon(Icons.card_giftcard, Colors.purple),
          const SizedBox(width: 12),
          _circleIcon(Icons.chat_bubble_outline, Colors.purple),
          const SizedBox(width: 16),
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
                  height: 420,
                  width: double.infinity,
                  color: yellowBg,
                ),
                Container(
                  height: 380,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                      color: Color(0x40FFFFFF),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(200),
                        topRight: Radius.circular(200),
                      )),
                ),
                Positioned(
                  top: 40,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "TOTAL SAVINGS",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: const Color(0xFF8D7B4B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "₹501",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1B4D3E),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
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
                                color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            RichText(
                                text: TextSpan(children: [
                              TextSpan(
                                  text: "₹501 ",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      fontSize: 15)),
                              TextSpan(
                                  text: "Gullak Cash",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                      fontSize: 15)),
                            ])),
                            const SizedBox(width: 8),
                            const Icon(Icons.lock_outline,
                                size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("View details",
                              style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF1B4D3E),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward,
                              size: 16, color: Color(0xFF1B4D3E)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: darkGreen,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: Text("Invest more",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFF8E5),
                                  foregroundColor: darkGreen,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: Text("Withdraw",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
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
              color: creamBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Invest Now, Don't Wait",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    width: double.infinity,
                    height: 190,
                    decoration: BoxDecoration(
                      color: const Color(0xFF144535),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                            child: CustomPaint(painter: GridPainter())),
                        Padding(
                          padding: const EdgeInsets.all(24),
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
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        color: const Color(0xFF8D7B4B))),
                              ),
                              const SizedBox(height: 12),
                              RichText(
                                  text: TextSpan(
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 20, height: 1.2),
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
                                      color: Colors.white70, fontSize: 14)),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFF1C1),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 0),
                                  minimumSize: const Size(0, 36),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Text("Invest Now"),
                                    SizedBox(width: 4),
                                    Icon(Icons.arrow_forward, size: 14),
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
                              size: 120, color: Colors.white.withOpacity(0.1)),
                        ),
                        const Positioned(
                          right: 20,
                          bottom: 20,
                          child: Text("🪙", style: TextStyle(fontSize: 50)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Trending",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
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
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Invest everyday",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2D2D2D))),
                                const SizedBox(height: 8),
                                Text(
                                    "Take care of your savings daily to get good returns",
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        color: Colors.grey[700],
                                        height: 1.4)),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF265C4B),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 0),
                                    minimumSize: const Size(0, 40),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text("Start SIP"),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward, size: 14),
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
                            height: 160,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  top: 0,
                                  child: Container(
                                      width: 120,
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
                                          style: TextStyle(fontSize: 40)),
                                      SizedBox(height: 5),
                                      Padding(
                                        padding: EdgeInsets.only(right: 30.0),
                                        child: Text("🪴",
                                            style: TextStyle(fontSize: 40)),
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

                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("DISCOVER",
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: Colors.grey[500])),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("g",
                                style: GoogleFonts.libreBaskerville(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[700])),
                            const SizedBox(width: 4),
                            Text("Gullak",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 26,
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
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                      children: [
                        _emojiCard("Silver", "Start with ₹50/day", "💰"),
                        _emojiCard("Gifting Store", "Use Gullak savings", "🎁"),
                        _emojiCard("Coin delivery", "At your doorstep", "🚚"),
                        _emojiCard("Jewellery Schemes", "Now on Gullak", "📿"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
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
                                  fontSize: 16)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward,
                              size: 20, color: darkGreen),
                        ],
                      ),
                    ),
                  ),

                  // PARTNERS CAROUSEL (Refined High Fidelity)
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Our trusted partners",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 80,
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
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Gullak Gold IQ",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 320,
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
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Gullak Spotlight",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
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
                          height: 180,
                          child: Stack(
                            children: [
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 0,
                                width: 150,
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
                                padding: const EdgeInsets.all(20),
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
                                                  color: Colors.blue, size: 24),
                                              SizedBox(width: 4),
                                              Text("CNBC",
                                                  style: GoogleFonts.roboto(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: Colors.grey[800],
                                                      fontSize: 16)),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text("NPCI",
                                              style: GoogleFonts.exo2(
                                                  fontSize: 36,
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
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: Colors.black,
                                          shape: BoxShape.circle),
                                      child: Icon(Icons.arrow_outward,
                                          color: Colors.white, size: 20),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Container(
                                          height: 90,
                                          width: 90,
                                          decoration: BoxDecoration(
                                              color: const Color(0xFFFFF8E1),
                                              shape: BoxShape.circle),
                                          child: Center(
                                              child: Text("g",
                                                  style: GoogleFonts
                                                      .libreBaskerville(
                                                          fontSize: 50,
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
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFB74D),
                            borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16)),
                          ),
                          child: Text("LATEST NEWS",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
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
                            fontSize: 16,
                            color: const Color(0xFF2D2D2D))),
                  ),

                  const SizedBox(height: 40),
                  Container(
                    color: const Color(0xFF144535),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(Icons.shield, color: Color(0xFFC5A059), size: 50),
                        const SizedBox(height: 16),
                        Text("How is your Gold & Silver\nprotected?",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: creamBg)),
                        const SizedBox(height: 30),
                        SizedBox(
                          height: 160,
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
                        const SizedBox(height: 24),
                        Text("Know More",
                            style: GoogleFonts.plusJakartaSans(
                                color: creamBg,
                                fontSize: 14,
                                decoration: TextDecoration.underline)),
                        const SizedBox(height: 24),
                        Divider(
                            color: Colors.white24, indent: 40, endIndent: 40),
                        const SizedBox(height: 24),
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
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text("Support",
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600])),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 24),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E5), // Light cream
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.headset_mic,
                                size: 24, color: Color(0xFF1B4D3E)),
                            const SizedBox(width: 12),
                            Text("Need Help?",
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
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
                                horizontal: 16, vertical: 12),
                          ),
                          child: Row(children: const [
                            Text("Contact us"),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 16),
                          ]),
                        ),
                      ],
                    ),
                  ),

                  // WHITE SECURITY SECTION (New Reference)
                  const SizedBox(height: 40),
                  Container(
                    color: Colors.white, // Explicit white background
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),
                        Text("Your money\nis 100% secured!",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                height: 1.2)),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                              "Your asset is stored in secured vaults at Augmont and available to withdraw anytime",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  height: 1.5)),
                        ),
                        const SizedBox(height: 30),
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
                        const SizedBox(height: 40),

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

                        const SizedBox(height: 40),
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
                        const SizedBox(height: 30),
                        SizedBox(
                          height: 150,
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
                                    width: 120,
                                    height: 120,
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

                  const SizedBox(height: 80),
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
      padding: const EdgeInsets.all(8),
      decoration:
          const BoxDecoration(color: Color(0xFFFFF1C1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _emojiCard(String title, String price, String emoji) {
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFFFFF8E5),
          borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 60)))),
          const SizedBox(height: 8),
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D2D2D))),
          const SizedBox(height: 2),
          Text(price,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 11, color: Colors.grey[600])),
        ],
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
                    fontSize: 24,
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
                    fontSize: 20,
                    color: Color(0xFFC6A664),
                    fontWeight: FontWeight.bold)),
            Text("TANISHQ",
                style: GoogleFonts.cinzel(
                    fontSize: 14, color: Color(0xFFC6A664), letterSpacing: 1)),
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
                        fontSize: 12, fontWeight: FontWeight.bold)),
                Icon(Icons.filter_vintage, size: 10, color: Colors.amber),
                Text("ALUKKAS",
                    style: GoogleFonts.lato(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        );
        break;
      case "Mia":
        content = Text("Mia",
            style: GoogleFonts.sacramento(
                fontSize: 28,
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
                    fontSize: 10,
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
                    fontSize: 18,
                    color: Colors.red[800],
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
            Container(height: 2, width: 40, color: Colors.amber),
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
                    fontSize: 16,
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
                    fontSize: 12,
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
                    fontSize: 16,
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
                    fontSize: 18, color: Colors.black, letterSpacing: 1)),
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
            Icon(Icons.filter_vintage_outlined, color: Colors.purple, size: 16),
            Text("CARATLANE",
                style: GoogleFonts.lato(
                    fontSize: 10,
                    color: Colors.purple[900],
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold)),
          ],
        );
        break;
      default:
        content = Text(name,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 12, fontWeight: FontWeight.bold));
    }

    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      alignment: Alignment.center,
      child: content,
    );
  }

  Widget _iqCardUpdated(String title, Widget graphic, Color bgColor) {
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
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
                height: 100,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3D2A7).withOpacity(0.4),
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20)),
                ),
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF3E2723),
                      height: 1.2),
                ),
              )),
          Positioned(
            top: 16,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black.withOpacity(0.1),
              radius: 16,
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 24),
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
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 40, color: Colors.amber[700]),
            ],
          ),
          const Spacer(),
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(desc,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 10, color: Colors.grey[800]),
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
