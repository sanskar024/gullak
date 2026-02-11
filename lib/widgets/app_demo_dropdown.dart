import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/utils/app_theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppDemoDropdown extends StatelessWidget {
  AppDemoDropdown({super.key});

  final AppThemeController themeController = Get.find<AppThemeController>();

  final List<String> _items = const [
    'Fashion and apparel',
    'Fashion and apparel-2',
    'Food and beverages (specialty/food gifts)',
    'Electronics and tech accessories',
    'Jewellery and gold',
    'Gold and Jewellery 2',
    'Accessories store',
    'Gullak',
  ];

  final RxString selectedValue = 'Gullak'.obs;

  void _applyTheme(String value) {
    if (value == 'Fashion and apparel') {
      themeController.applyFashion();
    } else if (value == 'Fashion and apparel-2') {
      themeController.applyFashion();
    } else if (value == 'Food and beverages (specialty/food gifts)') {
      themeController.applyFood();
    } else if (value == 'Electronics and tech accessories') {
      themeController.applyElectronics();
    } else if (value == 'Jewellery and gold') {
      themeController.applyJewellery();
    } else if (value == 'Gold and Jewellery 2') {
      themeController.applyGoldAndJewellery2();
    } else if (value == 'Accessories store') {
      themeController.applyAccessories();
    } else if (value == 'Gullak') {
      themeController.applyGullak();
    }
  }

  final appcontroller = Get.find<AppScreenController>();

  final List<String> items = const [
    'Fashion and apparel',
    'Fashion and apparel-2',
    'Food and beverages (specialty/food gifts)',
    'Electronics and tech accessories',
    'Jewellery and gold',
    'Gold and Jewellery 2',
    'Accessories store',
    'Gullak',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              elevation: 0,
              menuMaxHeight: 300, // Limit height to avoid overflow
              borderRadius: BorderRadius.circular(10),
              value: appcontroller.selectedCategoryText.value.isEmpty
                  ? items.first
                  : appcontroller.selectedCategoryText.value,
              items: _items
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        child: Text(
                          c,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                appcontroller.selectedCategoryText.value = value;
                selectedValue.value = value;
                _applyTheme(value); // ðŸ”¥ change theme for entire app
              },
            ),
          ),
        ),
      ),
    );
  }
}
