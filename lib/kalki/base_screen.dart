import 'package:HSCustomerDemo/kalki/widgets/category_tab.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class BaseScreen extends StatelessWidget {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SearchBar(
              leading: Icon(Symbols.search),
              hintText: "Search For Suits",
              elevation: WidgetStatePropertyAll(0),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
            ),
          ),
          const SizedBox(height: 10),
          const CategoryTab(),
        ],
      ),
    );
  }
}
