import 'package:HSCustomerDemo/kalki/home_screen.dart';
import 'package:HSCustomerDemo/screens/carts/cart_screen.dart';
import 'package:HSCustomerDemo/screens/home/new_home_screen.dart';
import 'package:HSCustomerDemo/screens/home/fashion_home_screen.dart';
import 'package:HSCustomerDemo/screens/home/jewellery_home_screen.dart';
import 'package:HSCustomerDemo/screens/home/jewellery2_home_screen.dart';
import 'package:HSCustomerDemo/screens/orders/my_orders_screen.dart';
import 'package:HSCustomerDemo/screens/subscription/mysubscriptions.dart';
import 'package:HSCustomerDemo/services/notification_services.dart';
import 'package:HSCustomerDemo/widgets/subscription_calender.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';
import 'package:HSCustomerDemo/controllers/category_controller.dart';
import 'package:HSCustomerDemo/controllers/homepage_controller.dart';
import 'package:HSCustomerDemo/screens/subscription/home_page_subscription.dart';
import 'package:HSCustomerDemo/screens/home/homepage.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/category_screen.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ionicons/ionicons.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/profile/profile_screen.dart';
import 'package:HSCustomerDemo/screens/profile/profile_screen2.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import '../../controllers/product_details_cotroller.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/category_product.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/jewellery_schemes_dashboard.dart';
import 'package:HSCustomerDemo/screens/gold_sip/gold_schemes_screen.dart';
import 'package:HSCustomerDemo/screens/gold_sip/gold_schemes_screen.dart';
import 'package:HSCustomerDemo/screens/home/accessories_home_screen.dart';
import 'package:HSCustomerDemo/screens/gullak/gullak_home_screen.dart';

var cartsize = 0.obs;
var guestcartsize = 0.obs;

class HomeMenu extends StatefulWidget {
  const HomeMenu({super.key});

  @override
  State<HomeMenu> createState() => _HomeMenuState();
}

class _HomeMenuState extends State<HomeMenu> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService.initializeNotification();
    });
  }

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
            : _buildModernBottomNav(context, controller, cartcontroller),
      ),
      body: Obx(
        () => AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Container(
            key: ValueKey(
                '${controller.selectedMenu.value}_${controller.selectedTheme.value}_${controller.selectedProductSource.value}'),
            color: Colors.white,
            child: controller.currentScreen,
          ),
        ),
      ),
    );
  }

  // Modern Bottom Navigation Bar for Gold and Jewellery 2
  Widget _buildModernBottomNav(
    BuildContext context,
    AppScreenController controller,
    CartController cartController,
  ) {
    final height = MediaQuery.of(context).size.height;
    final user = FirebaseAuth.instance.currentUser;
    final primaryColor = Theme.of(context).primaryColor;

    // Use modern design only for Gold and Jewellery 2
    if (controller.selectedCategoryText.value == 'Gold and Jewellery 2') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildModernNavItem(
                  icon: Ionicons.home_outline,
                  activeIcon: Ionicons.home,
                  label: 'Home',
                  index: 0,
                  controller: controller,
                  primaryColor: primaryColor,
                ),
                _buildModernNavItem(
                  icon: Ionicons.receipt_outline,
                  activeIcon: Ionicons.receipt,
                  label: 'Orders',
                  index: 1,
                  controller: controller,
                  primaryColor: primaryColor,
                ),
                _buildModernNavItem(
                  icon: Ionicons.diamond_outline,
                  activeIcon: Ionicons.diamond,
                  label: 'Schemes',
                  index: 2,
                  controller: controller,
                  primaryColor: primaryColor,
                ),
                _buildModernNavItem(
                  icon: Ionicons.person_outline,
                  activeIcon: Ionicons.person,
                  label: 'Profile',
                  index: 3,
                  controller: controller,
                  primaryColor: primaryColor,
                ),
                _buildModernNavItem(
                  icon: Ionicons.bag_handle_outline,
                  activeIcon: Ionicons.bag_handle,
                  label: 'Cart',
                  index: 4,
                  controller: controller,
                  primaryColor: primaryColor,
                  badgeCount: user == null
                      ? guestcartsize.value
                      : cartController.cartItems.length,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Ultra-modern design for Accessories Store
    if (controller.selectedCategoryText.value == 'Accessories store') {
      return Container(
        decoration: BoxDecoration(
          color: Colors
              .white, // Changed from black to white for better integration
          border: Border(
              top: BorderSide(color: Colors.black.withOpacity(0.05), width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAccessoriesNavItem(
                  icon: FontAwesomeIcons.house,
                  label: "Home",
                  index: 0,
                  controller: controller,
                ),
                _buildAccessoriesNavItem(
                  icon: FontAwesomeIcons.receipt,
                  label: "Orders",
                  index: 1,
                  controller: controller,
                ),
                _buildAccessoriesNavItem(
                  icon: FontAwesomeIcons.bolt, // Symbolizing "Energized"
                  label: "Energized",
                  index: 2,
                  controller: controller,
                ),
                _buildAccessoriesNavItem(
                  icon: FontAwesomeIcons.user,
                  label: "Profile",
                  index: 3,
                  controller: controller,
                ),
                _buildAccessoriesNavItem(
                  icon: FontAwesomeIcons.bagShopping,
                  label: "Cart",
                  index: 4,
                  controller: controller,
                  badgeCount: user == null
                      ? guestcartsize.value
                      : cartController.cartItems.length,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Gullak Bottom Nav
    if (controller.selectedCategoryText.value == 'Gullak') {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2))),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildGullakNavItem(
              icon: Icons.home_filled,
              label: "Home",
              index: 0,
              controller: controller,
            ),
            _buildGullakNavItem(
              icon: Icons.savings, // Gullak icon placeholder
              label: "Gullaks",
              index: 1,
              controller: controller,
            ),
            _buildGullakNavItem(
              icon: Icons.pie_chart_outline,
              label: "Dashboard",
              index: 2,
              controller: controller,
            ),
            _buildGullakNavItem(
              icon: Icons.person_outline,
              label: "Profile",
              index: 3,
              controller: controller,
            ),
          ],
        ),
      );
    }

    // Fallback to old design for other stores
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              final isSelected = states.contains(WidgetState.selected);
              return TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontFamily: 'regular',
                fontSize: 10,
              );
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
              Get.find<HomePageController>().searchText.value = '';
              FocusManager.instance.primaryFocus?.unfocus();
            }
            controller.selectedMenu.value = index;
          },
          destinations: [
            buildCustomDestination(
              context,
              'assets/icons/bottombar/home.svg',
              'assets/icons/bottombar/home_selected.svg',
              'Home',
              0,
              controller,
            ),
            buildCustomDestination(
              context,
              'assets/icons/bottombar/myorders.svg',
              'assets/icons/bottombar/myorders_selected.svg',
              'My Orders',
              1,
              controller,
            ),
            buildCustomDestination(
              context,
              'assets/icons/bottombar/subscription.svg',
              'assets/icons/bottombar/subscription_selected.svg',
              'Subscription',
              2,
              controller,
            ),
            buildCustomDestination(
              context,
              'assets/icons/bottombar/category.svg',
              'assets/icons/bottombar/category_selected.svg',
              'Profile',
              3,
              controller,
            ),
            buildCustomDestination(
              context,
              'assets/icons/bottombar/cart.svg',
              'assets/icons/bottombar/cart_selected.svg',
              'Cart',
              4,
              controller,
            ),
          ],
        ),
      ),
    );
  }

  // Modern Navigation Item
  Widget _buildModernNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required AppScreenController controller,
    required Color primaryColor,
    int badgeCount = 0,
  }) {
    return Obx(() {
      final isSelected = controller.selectedMenu.value == index;
      // Darker grey for unselected state to avoid "greyed out" look
      final color =
          isSelected ? const Color(0xFF1A1A1A) : const Color(0xFF757575);

      return GestureDetector(
        onTap: () {
          if (index == 0) {
            Get.find<HomePageController>().searchText.value = '';
            FocusManager.instance.primaryFocus?.unfocus();
          }
          controller.selectedMenu.value = index;
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            horizontal: isSelected ? 18 : 12, // More padding for selected
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(
                    0xFFF5F5F5) // Lighter background for better contrast
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: isSelected
                ? Border.all(color: Colors.black.withOpacity(0.05))
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: isSelected ? 1.1 : 1.0),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Icon(
                          isSelected ? activeIcon : icon,
                          color: color,
                          size: 24,
                        ),
                      );
                    },
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A1A1A),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : badgeCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: isSelected ? 11 : 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                  fontFamily: 'Inter',
                  letterSpacing: isSelected
                      ? 0
                      : 0.2, // Tighter letter spacing for selected
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Ultra-modern Accessories Nav Item
  Widget _buildAccessoriesNavItem({
    required IconData icon,
    required String label,
    required int index,
    required AppScreenController controller,
    int badgeCount = 0,
  }) {
    return Obx(() {
      final isSelected = controller.selectedMenu.value == index;

      // Darker unselected color to avoid "greyed out" look, but still secondary
      final color = isSelected
          ? Colors.black
          : Colors.black
              .withOpacity(0.55); // Increased from 0.3 for better visibility

      return GestureDetector(
        onTap: () {
          if (index == 0) {
            Get.find<HomePageController>().searchText.value = '';
            FocusManager.instance.primaryFocus?.unfocus();
          }
          controller.selectedMenu.value = index;
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.black.withOpacity(0.04)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: isSelected ? 1.15 : 1.0),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Icon(
                          icon,
                          color: color,
                          size: 19,
                        ),
                      );
                    },
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFC5A059), // Refined Gold/Tan
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : badgeCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                style: GoogleFonts.inter(
                  color: color,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      );
    });
  }

  NavigationDestination buildCustomDestination(
    BuildContext context,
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
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.transparent,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Stack(children: [
              SvgPicture.asset(
                color: Theme.of(context).primaryColor,
                isSelected ? selectedIcon : icon,
                height: (label == "My Orders" && isSelected == true) ? 40 : 25,
              ),
              Positioned(
                  right: 0,
                  top: 0,
                  child: (label == "Cart")
                      ? Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Obx(
                            () => Text(
                              (user == null)
                                  ? "${guestcartsize.value}"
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

  Widget _buildGullakNavItem({
    required IconData icon,
    required String label,
    required int index,
    required AppScreenController controller,
  }) {
    return Obx(() {
      final isSelected = controller.selectedMenu.value == index;
      final color = isSelected ? const Color(0xFF1B4D3E) : Colors.grey;

      return GestureDetector(
        onTap: () {
          controller.selectedMenu.value = index;
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class AppScreenController extends GetxController {
  static AppScreenController get instance => Get.find();

  final Rx<int> selectedMenu = 0.obs;
  RxInt passedIndex = 0.obs;

  // 1st Dropdown: Select Theme (UI Layout)
  RxString selectedTheme = 'Gullak'.obs;

  // 2nd Dropdown: Product List (Data Source)
  RxString selectedProductSource = 'Gullak'.obs;

  // For compatibility with existing code that uses selectedCategoryText
  RxString get selectedCategoryText => selectedProductSource;

  RxString selCategoryKey = 'all'.obs;

  // Fixed screens
  final ordersScreen = MyOrdersScreen(isComingFromSubscribe: false);
  final subscriptionsScreen = MySubscriptions();
  final profileScreen = ProfileScreen();
  final cartScreen = CartScreen();

  // Mapping the 5 requested main themes to UI layouts
  Widget get homeScreen {
    switch (selectedTheme.value) {
      case 'Jewellery':
        return Jewellery2HomeScreen(); // Premium black/gold layout

      case 'Fashion & Apparel':
        return const AjioHomeScreen();
        // return const FashionHomeScreen(); // Modern fashion layout

      case 'Beauty & Cosmetics':
        return const FashionHomeScreen(); // Now dynamic

      case 'Food & Beverage':
        return const  HomePage();
        // return const AjioHomeScreen(); // Specialized layout from new_home_screen.dart

      case 'Health & Wellness':
        return const FashionHomeScreen(); // Now dynamic

      case 'Gullak':
        return const GullakHomeScreen(); // Specialized Gullak layout

      default:
        // Also support selection via old keys if needed
        if (selectedTheme.value == 'Jewellery and gold')
          return JewelleryHomeScreen();
        if (selectedTheme.value == 'Accessories store')
          return AccessoriesHomeScreen();
        return HomePage();
    }
  }

  // Current screen for bottom navigation
  Widget get currentScreen {
    switch (selectedMenu.value) {
      case 0:
        return homeScreen; // dynamic home based on selectedTheme
      case 1:
        return ordersScreen;
      case 2:
        // Content for index 2 can also depend on theme or source
        if (selectedTheme.value == 'Jewellery' ||
            selectedProductSource.value.contains('Jewellery')) {
          return const JewellerySchemesDashboard();
        }
        return subscriptionsScreen;
      case 3:
        return profileScreen;
      case 4:
        return cartScreen;
      default:
        return homeScreen;
    }
  }

  // Get current theme keyword for filtering database queries
  String get currentThemeFilter {
    String source = selectedProductSource.value.toLowerCase();

    // Mapping for known database themes to simple keywords
    if (source.contains('fashion')) return 'fashion';
    if (source.contains('food') || source.contains('beverage')) return 'food';
    if (source.contains('electronics') || source.contains('tech'))
      return 'electronics';
    if (source.contains('jewellery and gold')) return 'jewellery';
    if (source.contains('gold and jewellery 2')) return 'jewellery';
    if (source.contains('jewellery')) return 'jewellery';
    if (source.contains('accessories')) return 'accessories';
    if (source.contains('beauty') || source.contains('cosmetic'))
      return 'beauty';
    if (source.contains('health') || source.contains('july')) return 'health';
    if (source.contains('gullak')) return 'gullak';

    return source; // Return the raw source if it's something specific we haven't mapped
  }

  // Compatibility getter
  RxString get currentTheme => RxString(currentThemeFilter);
}
