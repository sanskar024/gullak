import 'package:flutter/material.dart';

class CollectionWidget extends StatelessWidget {
  final List<String> collectionText;

  final List<String> collectionImages;

  const CollectionWidget({
    super.key,
    required this.collectionText,
    required this.collectionImages,
  });

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight * 0.5,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 10),
        itemCount: collectionImages.length,
        separatorBuilder: (context, index) => SizedBox(width: 10),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => Column(
          children: [
            Expanded(
              child: Image(image: NetworkImage(collectionImages[index])),
            ),
            SizedBox(height: 10),
            Text(
              collectionText[index],
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
