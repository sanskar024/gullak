import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class JewellerySplashLoader extends StatefulWidget {
  const JewellerySplashLoader({Key? key}) : super(key: key);

  @override
  State<JewellerySplashLoader> createState() => _JewellerySplashLoaderState();
}

class _JewellerySplashLoaderState extends State<JewellerySplashLoader> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 500; // Start high for infinite scrolling loop

  // Using the requested image assets for a premium look
  final List<String> displayImages = [
    'assets/icons/EarringsSplashScreen.png',
    'assets/icons/RingSplashScreen.png',
    'assets/icons/NecklaceSplashScreen.png',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _currentPage,
      viewportFraction: 0.35, // 3 items visible, 1 focused in center
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    // Even faster carousel rotation (1.0 seconds interval)
    _timer = Timer.periodic(const Duration(milliseconds: 1000), (Timer timer) {
      if (_pageController.hasClients) {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration:
              const Duration(milliseconds: 500), // Very fast slide (500ms)
          curve: Curves.easeInOutQuart,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rose Gold/Maroon bracket color color
    final Color bracketColor = const Color(0xFFC48B8B);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // 1. Precise Brackets Frame (Tall, Thin, Rounded)
                SizedBox(
                  width: 140,
                  height: 190,
                  child: CustomPaint(
                    painter: BracketPainter(color: bracketColor),
                  ),
                ),

                // 2. Continuous Carousel of Request Images
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final imgPath =
                          displayImages[index % displayImages.length];

                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          double value = 0.0;
                          if (_pageController.position.haveDimensions) {
                            value = _pageController.page! - index;
                            value = (1 - (value.abs() * 0.8)).clamp(0.0, 1.0);
                          } else {
                            value = (index == _currentPage) ? 1.0 : 0.0;
                          }

                          return Center(
                            child: Opacity(
                              opacity: (value * 0.7 + 0.3).clamp(0.3, 1.0),
                              child: Transform.scale(
                                scale:
                                    0.8 + (value * 0.3), // Center focused item
                                child: Image.asset(
                                  imgPath,
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.diamond,
                                          size: 40, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BracketPainter extends CustomPainter {
  final Color color;
  BracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const double cornerSize = 15.0;
    const double radius = 10.0;

    Path leftPath = Path();
    leftPath.moveTo(cornerSize, 0);
    leftPath.lineTo(radius, 0);
    leftPath.quadraticBezierTo(0, 0, 0, radius);
    leftPath.lineTo(0, size.height - radius);
    leftPath.quadraticBezierTo(0, size.height, radius, size.height);
    leftPath.lineTo(cornerSize, size.height);

    Path rightPath = Path();
    rightPath.moveTo(size.width - cornerSize, 0);
    rightPath.lineTo(size.width - radius, 0);
    rightPath.quadraticBezierTo(size.width, 0, size.width, radius);
    rightPath.lineTo(size.width, size.height - radius);
    rightPath.quadraticBezierTo(
        size.width, size.height, size.width - radius, size.height);
    rightPath.lineTo(size.width - cornerSize, size.height);

    canvas.drawPath(leftPath, paint);
    canvas.drawPath(rightPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
