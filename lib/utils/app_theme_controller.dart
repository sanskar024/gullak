import 'package:HSCustomerDemo/accessories/accessories_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppThemeController extends GetxController {
  late ThemeData fashionTheme;
  late ThemeData foodTheme;
  late ThemeData electronicsTheme;
  late ThemeData jewelleryTheme;
  late ThemeData goldJewellery2Theme;
  late ThemeData accessoriesTheme;
  late ThemeData gullakTheme;

  // Active theme for the whole app
  Rx<ThemeData> currentTheme = ThemeData.light().obs;

  @override
  void onInit() {
    super.onInit();

    fashionTheme = ThemeData(
      fontFamily: 'HostGrotesk', // keep same font
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color.fromARGB(255, 36, 105, 170),
      ),
      primaryColor: const Color.fromARGB(255, 36, 105, 170),
      appBarTheme: const AppBarTheme(
        backgroundColor: const Color.fromARGB(255, 36, 105, 170),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 36, 105, 170),
          foregroundColor: Colors.white,
        ),
      ),
    );

    foodTheme = ThemeData(
      fontFamily: 'HostGrotesk',
      colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 144, 115, 11)),
      primaryColor: const Color.fromARGB(255, 144, 115, 11),
      appBarTheme: const AppBarTheme(
        backgroundColor: const Color.fromARGB(255, 144, 115, 11),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 144, 115, 11),
          foregroundColor: Colors.white,
        ),
      ),
    );

    electronicsTheme = ThemeData(
      fontFamily: 'HostGrotesk',
      colorScheme:
          ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 3, 6, 8)),
      primaryColor: const Color.fromARGB(255, 177, 20, 138),
      appBarTheme: const AppBarTheme(
        backgroundColor: const Color.fromARGB(255, 177, 20, 138),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 177, 20, 138),
          foregroundColor: Colors.white,
        ),
      ),
    );

    jewelleryTheme = ThemeData(
      fontFamily: 'HostGrotesk',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF832729), // Tanishq Maroon
        primary: const Color(0xFF832729),
        secondary: const Color(0xFFD4AF37), // Gold
      ),
      primaryColor: const Color(0xFF832729), // Tanishq Maroon
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF832729), // Maroon Text/Icons
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF832729),
          foregroundColor: Colors.white,
        ),
      ),
    );

    goldJewellery2Theme = ThemeData(
      // Modern elegant theme
      fontFamily:
          'Inter', // Or standard serif if available, but Inter is in project
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF000000), // Black primary
        primary: const Color(0xFF000000),
        secondary: const Color(0xFFD4AF37), // Gold accents
        surface: const Color(0xFFFFFFFF),
      ),
      primaryColor: const Color(0xFF000000),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle:
              const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero), // Square buttons
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Colors.black),
        titleLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );

    accessoriesTheme = AccessoriesTheme.theme;

    gullakTheme = ThemeData(
      fontFamily:
          'Plus Jakarta Sans', // Using Plus Jakarta Sans as seen in other screens
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1B4D3E), // Dark Green
        primary: const Color(0xFF1B4D3E),
        secondary: const Color(0xFFD4AF37), // Gold
        surface: const Color(0xFFFFF8E1), // Light Cream
        background: const Color(0xFFFFF8E1),
      ),
      primaryColor: const Color(0xFF1B4D3E),
      scaffoldBackgroundColor: const Color(0xFFFFF8E1),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFF8E1),
        foregroundColor: Color(0xFF1B4D3E),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1B4D3E),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Color(0xFF1B4D3E)),
        titleLarge:
            TextStyle(color: Color(0xFF1B4D3E), fontWeight: FontWeight.bold),
      ),
    );

    // default theme
    currentTheme.value = foodTheme;
  }

  void applyFashion() {
    currentTheme.value = fashionTheme;
    Get.changeTheme(fashionTheme);
  }

  void applyFood() {
    currentTheme.value = foodTheme;
    Get.changeTheme(foodTheme);
  }

  void applyElectronics() {
    currentTheme.value = electronicsTheme;
    Get.changeTheme(electronicsTheme);
  }

  void applyJewellery() {
    currentTheme.value = jewelleryTheme;
    Get.changeTheme(jewelleryTheme);
  }

  void applyGoldAndJewellery2() {
    currentTheme.value = goldJewellery2Theme;
    Get.changeTheme(goldJewellery2Theme);
  }

  void applyAccessories() {
    currentTheme.value = accessoriesTheme;
    Get.changeTheme(accessoriesTheme);
  }

  void applyGullak() {
    currentTheme.value = gullakTheme;
    Get.changeTheme(gullakTheme);
  }
}
