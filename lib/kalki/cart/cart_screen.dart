import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  final double imageSize = 140;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView(
            children: [
              SizedBox(height: 20),

              Align(
                alignment: Alignment.center,
                child: Text(
                  "Cart",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 30),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Image.network(
                      scale: 2.6,
                      width: imageSize,
                      height: imageSize,
                      alignment: Alignment.topCenter,
                      fit: BoxFit.cover,
                      "https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/multicolour_silk_kurta_jacket_set_for_men_with_intricate_thread-sg327527-1-nosto_8.jpg?v=1759735667",
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 150,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Multicolour Silk Kurta Jacket Set For Men With Intricate Thread Work",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                            "Size:M, Color:Beige",
                          ),
                        ),
                        const SizedBox(height: 10),

                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Rs 2000",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.add_circle_outline_outlined),
                      ),
                      Text(
                        "1",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.remove_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),

              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Image.network(
                      scale: 2.6,
                      width: imageSize,
                      height: imageSize,
                      alignment: Alignment.topCenter,
                      fit: BoxFit.cover,
                      "https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/multicolour_silk_kurta_jacket_set_for_men_with_intricate_thread-sg327527-1-nosto_8.jpg?v=1759735667",
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 150,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Multicolour Silk Kurta Jacket Set For Men With Intricate Thread Work",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                            "Size:M, Color:Beige",
                          ),
                        ),
                        const SizedBox(height: 10),

                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Rs 2000",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.add_circle_outline_outlined),
                      ),
                      Text(
                        "1",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.remove_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),

              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Image.network(
                      scale: 2.6,
                      width: imageSize,
                      height: imageSize,
                      alignment: Alignment.topCenter,
                      fit: BoxFit.cover,
                      "https://ik.imagekit.io/4sjmoqtje/tr:w-370,c-at_max/cdn/shop/files/multicolour_silk_kurta_jacket_set_for_men_with_intricate_thread-sg327527-1-nosto_8.jpg?v=1759735667",
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 150,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Multicolour Silk Kurta Jacket Set For Men With Intricate Thread Work",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                            "Size:M, Color:Beige",
                          ),
                        ),
                        const SizedBox(height: 10),

                        SizedBox(
                          width: 200,
                          child: Text(
                            overflow: TextOverflow.clip,
                            "Rs 2000",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.add_circle_outline_outlined),
                      ),
                      Text(
                        "1",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.remove_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
