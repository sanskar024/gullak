import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppThemeController extends GetxController {
  late ThemeData fashionTheme;
  late ThemeData foodTheme;
  late ThemeData electronicsTheme;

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
}
