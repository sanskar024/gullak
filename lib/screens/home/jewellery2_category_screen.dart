import 'package:HSCustomerDemo/screens/home/jewellery2_product_listing_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Jewellery2CategoryScreen extends StatefulWidget {
  const Jewellery2CategoryScreen({super.key});

  @override
  State<Jewellery2CategoryScreen> createState() =>
      _Jewellery2CategoryScreenState();
}

class _Jewellery2CategoryScreenState extends State<Jewellery2CategoryScreen>
    with TickerProviderStateMixin {
  // Categories with high-quality Unsplash images
  // Using specific luxury shots
  final List<Map<String, String>> categories = [
    {
      'name': 'Earrings',
      'image':
          'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?w=800&q=80',
      'subtitle': 'Stunning Studs & Drops'
    },
    {
      'name': 'Rings',
      'image':
          'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=800&q=80',
      'subtitle': 'Forever Symbols'
    },
    {
      'name': 'Necklaces',
      'image':
          'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=800&q=80',
      'subtitle': 'Graceful Chains'
    },
    {
      'name': 'Bangles',
      'image':
          'https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=800&q=80',
      'subtitle': 'Traditional & Modern'
    },
    {
      'name': 'Pendants',
      'image':
          'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=800&q=80',
      'subtitle': 'Close to Heart'
    },
    {
      'name': 'Diamonds',
      'image':
          'https://images.unsplash.com/photo-1603561591411-07134e71a2a9?w=800&q=80',
      'subtitle': 'Brilliant Sparkle'
    },
    {
      'name': 'Gold Coins',
      'image':
          'https://images.unsplash.com/photo-1610375461246-83df859d849d?w=800&q=80',
      'subtitle': 'Pure Investment'
    },
    {
      'name': 'Platinum',
      'image':
          'https://images.unsplash.com/photo-1573408301185-9146fe634ad0?w=800&q=80',
      'subtitle': 'Rare & Eternal'
    },
  ];

  AnimationController? _fadeController;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _fadeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Lazy initialization to handle Hot Reload state
    if (_fadeController == null) _initController();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Ionicons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "COLLECTIONS",
          style: GoogleFonts.playfairDisplay(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.search_outline, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeController!,
        child: Column(
          children: [
            // Optional: Aesthetic Divider or Subtitle
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                "Explore by Category",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.grey[500],
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.70, // Tall, editorial look
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  // Staggered animation delay
                  final animation = CurvedAnimation(
                    parent: _fadeController!,
                    curve: Interval((index / categories.length) * 0.5, 1.0,
                        curve: Curves.easeOutCubic),
                  );

                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: animation,
                      child: _buildCategoryCard(category),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, String> category) {
    return GestureDetector(
      onTap: () {
        Get.to(() => Jewellery2ProductListingScreen(
              categoryName: category['name'] ?? 'Jewellery',
            ));
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(0), // Sharp, premium edges
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image with Zoom effect (static here, could be animated)
              CachedNetworkImage(
                imageUrl: category['image'] ?? '',
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[100],
                  child: Center(
                    child: Icon(Ionicons.image_outline,
                        color: Colors.grey[300], size: 30),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error_outline),
                ),
              ),

              // Gradient Overlay for readability
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.6),
                    ],
                    stops: const [0.5, 0.7, 1.0],
                  ),
                ),
              ),

              // Text Content
              Positioned(
                bottom: 16,
                left: 12,
                right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (category['name'] ?? '').toUpperCase(),
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                            width: 20,
                            height: 1,
                            color: Colors.white.withOpacity(0.7)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            category['subtitle'] ?? 'Collection',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w300,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Shop Arrow Icon (Top Right)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Ionicons.arrow_forward,
                    color: Colors.white,
                    size: 14,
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
