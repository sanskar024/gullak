import 'package:flutter/material.dart';

class StaticImageWidget extends StatelessWidget {
  const StaticImageWidget({
    super.key,
    required this.heightFactor,
    required this.padding,
    required this.staticImages,
  });

  final double heightFactor;
  final double padding;
  final List<String> staticImages;

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
