import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class TopText {
  final IconData icon;
  final String text;

  const TopText({required this.icon, required this.text});
}

class TopTextWidget extends StatelessWidget {
  final topTextItems = const [
    TopText(icon: Symbols.shopping_bag, text: "Free Shipping within India"),
    TopText(icon: Symbols.shopping_bag, text: "Free Shipping within India"),
    TopText(icon: Symbols.shopping_bag, text: "Free Shipping within India"),
    TopText(icon: Symbols.shopping_bag, text: "Free Shipping within India"),
  ];

  const TopTextWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color.fromARGB(255, 0, 0, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: CarouselSlider.builder(
          itemCount: topTextItems.length,
          itemBuilder: (context, index, realIndex) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                topTextItems[index].icon,
                color: const Color.fromARGB(255, 255, 255, 255),
                size: 20,
              ),
              SizedBox(width: 10),
              Text(
                topTextItems[index].text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 255, 255, 255),
                ),
              ),
            ],
          ),
          options: CarouselOptions(autoPlay: true),
        ),
      ),
    );
  }
}
