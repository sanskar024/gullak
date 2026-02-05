import 'package:HSCustomerDemo/kalki/base_screen.dart';
import 'package:HSCustomerDemo/kalki/cart/cart_screen.dart';
import 'package:HSCustomerDemo/kalki/cart/widgets/top_text_widget.dart';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:material_symbols_icons/symbols.dart';

class FashionHome extends StatefulWidget {
  const FashionHome({super.key});

  @override
  State<FashionHome> createState() => _FashionHome();
}

class _FashionHome extends State<FashionHome> {
  int _pageIndex = 0;
  final List<Widget> _pages = [BaseScreen(), CartScreen()];
  final storeNameController = Get.find<StoreNameController>();

  // Category key for this home screen
  static const String categoryKey = 'Fashion and apparel';

  bool _nextPage = true;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 35,
          flexibleSpace: TopTextWidget(),
          bottom: AppBar(
            toolbarHeight: 70,
            leadingWidth: 50,
            leading: Padding(
              padding: const EdgeInsets.only(left: 10.0, top: 20, bottom: 20),
              child: IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Symbols.menu,
                    color: Colors.black,
                  )),
            ),
            title: Obx(() {
              // Get store name for this specific category
              final storeName = storeNameController.getStoreName(categoryKey).toUpperCase();
              final spacedName = storeName.split('').join(' ');
              return Column(
                children: [
                  Text(spacedName,
                      style: TextStyle(fontSize: 26, color: Colors.black)),
                  Text("F A S H I O N",
                      style: TextStyle(fontSize: 10, color: Colors.black)),
                ],
              );
            }),
            actions: [
              IconButton(
                  onPressed: () {},
                  icon: Icon(Symbols.settings, color: Colors.black)),
            ],
            backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          ),
        ),
        body: IndexedStack(index: _pageIndex, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
          onTap: (value) {
            setState(() {
              if (value < _pageIndex) {
                _nextPage = true;
              } else {
                _nextPage = false;
              }

              _pageIndex = value;
            });
          },
          currentIndex: _pageIndex,
          selectedItemColor: AppColors.primaryGreen,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedItemColor: Colors.grey,
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(icon: Icon(Symbols.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Symbols.account_circle),
              label: 'Account',
            ),
            BottomNavigationBarItem(
              icon: Icon(Symbols.shopping_bag),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Symbols.favorite),
              label: 'Favorite',
            ),
          ],
        ),
      ),
    );
  }
}
