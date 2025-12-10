import 'package:cluckandegg/screens/carts/cart_screen.dart';
import 'package:cluckandegg/screens/orders/my_orders_screen.dart';
import 'package:cluckandegg/screens/subscription/mysubscriptions.dart';

import 'package:cluckandegg/widgets/subscription_calender.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cluckandegg/controllers/cart_controller.dart';
import 'package:cluckandegg/controllers/category_controller.dart';
import 'package:cluckandegg/controllers/homepage_controller.dart';
import 'package:cluckandegg/screens/subscription/home_page_subscription.dart';
import 'package:cluckandegg/screens/home/homepage.dart';
import 'package:cluckandegg/screens/products/product_details_screen/category_screen.dart';
import 'package:cluckandegg/screens/products/product_details_screen/product_details.dart';
import 'package:cluckandegg/screens/products/product_details_screen/product_details_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cluckandegg/screens/profile/profile_screen.dart';
import 'package:cluckandegg/screens/profile/profile_screen2.dart';
import 'package:cluckandegg/utils/app_colors.dart';

import '../../controllers/product_details_cotroller.dart';
import '../products/product_details_screen/category_product.dart';

var cartsize = 0.obs;
var guestcartsize = 0.obs;

class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    print(FirebaseAuth.instance.currentUser?.uid);
    final controller = Get.find<AppScreenController>();
    final homecontroller = Get.put(HomePageController());
    final cartcontroller = Get.find<CartController>();
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: Obx(
        () => controller.selectedMenu.value == 5
            ? const SizedBox.shrink()
            : Container(
                decoration: BoxDecoration(
                  color:
                      //THelperFunctions.isDarkMode(context)
                      // ? TColors.black
                      //    :
                      Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, -2), // Shadow at the top
                    ),
                  ],
                ),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
                      (states) {
                        final isSelected =
                            states.contains(WidgetState.selected);
                        return TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            //color: isSelected ? Colors.green : Colors.grey,
                            fontFamily: 'regular',
                            fontSize: 10);
                      },
                    ),
                  ),
                  child: NavigationBar(
                    height: height * 0.08,
                    selectedIndex: controller.selectedMenu.value,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    indicatorColor: Colors.transparent,
                    onDestinationSelected: (index) {
                      if (index == 0) {
                        homecontroller.searchText.value = '';
                        FocusManager.instance.primaryFocus?.unfocus();
                      }

                      controller.selectedMenu.value = index;
                    },
                    destinations: [
                      buildCustomDestination(
                        'assets/icons/bottombar/home.svg',
                        'assets/icons/bottombar/home_selected.svg',
                        'Home',
                        0,
                        controller,
                      ),
                      buildCustomDestination(
                        'assets/icons/bottombar/myorders.svg',
                        'assets/icons/bottombar/myorders_selected.svg',
                        'My Orders',
                        1,
                        controller,
                      ),
                      buildCustomDestination(
                        'assets/icons/bottombar/subscription.svg',
                        'assets/icons/bottombar/subscription_selected.svg',
                        'Subscription',
                        2,
                        controller,
                      ),
                      buildCustomDestination(
                        'assets/icons/bottombar/category.svg',
                        'assets/icons/bottombar/category_selected.svg',
                        'Profile',
                        3,
                        controller,
                      ),
                      buildCustomDestination(
                        'assets/icons/bottombar/cart.svg',
                        'assets/icons/bottombar/cart_selected.svg',
                        'Cart',
                        4,
                        controller,
                      ),
                    ],
                  ),
                ),
              ),
      ),
      body: Obx(() => controller.screens[controller.selectedMenu.value]),
    );
  }

  NavigationDestination buildCustomDestination(
    String icon,
    String selectedIcon,
    String label,
    int index,
    AppScreenController controller,
  ) {
    final isSelected = controller.selectedMenu.value == index;
    final cartController = Get.find<CartController>();
    var user = FirebaseAuth.instance.currentUser;

    return NavigationDestination(
      label: label,
      icon: Stack(children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 4,
              width: 46,
              decoration: BoxDecoration(
                color: isSelected ? Color(0xFF0D7600) : Colors.transparent,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Stack(children: [
              SvgPicture.asset(
                isSelected ? selectedIcon : icon,
                height: (label == "'My Orders" && isSelected == true) ? 40 : 25,
              ),
              Positioned(
                  right: 0,
                  top: 0,
                  child: (label == "Cart")
                      ? Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(13, 118, 0, 1),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Obx(
                            () => Text(
                              (user == null)
                                  ? "${guestcartsize}"
                                  : "${cartController.cartItems.length}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          height: 0,
                          width: 0,
                        ))
            ]),
          ],
        ),
      ]),
    );
  }
}

class AppScreenController extends GetxController {
  static AppScreenController get instance => Get.find();

  final Rx<int> selectedMenu = 0.obs;
  RxInt passedIndex = 0.obs;

  RxString selCategoryKey = 'all'.obs;
  final screens = [
    HomePage(),
    MyOrdersScreen(
      isComingFromSubscribe: false,
    ),
    MySubscriptions(),
    ProfileScreen(),
    CartScreen(),
  ];
}
