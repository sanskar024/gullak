import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class DisplayCarousalWidget extends StatelessWidget {
  const DisplayCarousalWidget({
    super.key,
    required this.screenHeight,
    required this.carousalImages,
  });

  final double screenHeight;
  final List<String> carousalImages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: CarouselSlider.builder(
        itemCount: carousalImages.length,
        itemBuilder: (context, index, realIndex) {
          return SizedBox(
            width: double.infinity,
            child: Image(
              fit: BoxFit.cover,
              image: NetworkImage(carousalImages[index]),
            ),
          );
        },
        options: CarouselOptions(
          viewportFraction: 1,
          aspectRatio: 1,
          autoPlay: true,
          height: screenHeight * 0.6,
          autoPlayInterval: const Duration(seconds: 4),
        ),
      ),
    );
  }
}
