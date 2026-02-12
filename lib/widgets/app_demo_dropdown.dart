import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/utils/app_theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDemoDropdown extends StatelessWidget {
  AppDemoDropdown({super.key});

  final AppThemeController themeController = Get.find<AppThemeController>();
  final appController = Get.find<AppScreenController>();

  // 1st Dropdown: Theme List (Architectural UI)
  final List<String> _themes = const [
    'Jewellery',
    'Fashion & Apparel',
    'Beauty & Cosmetics',
    'Food & Beverage',
    'Health & Wellness',
    'Gullak',
  ];

  // 2nd Dropdown: Product Source List (Data Context)
  final List<String> _sources = const [
    'Jewellery 1',
    'Jewellery 2',
    'Gullak',
    'Fashion and apparel',
    'Food and beverages',
    'Electronics',
    'Accessories store',
    'Beauty & Cosmetics data',
    'Life in July (Health)',
  ];

  void _applyTheme(String value) {
    if (value == 'Fashion & Apparel') {
      themeController.applyFashion();
    } else if (value == 'Food & Beverage') {
      themeController.applyFood();
    } else if (value == 'Jewellery') {
      themeController.applyGoldAndJewellery2();
    } else if (value == 'Gullak') {
      themeController.applyGullak();
    } else if (value == 'Beauty & Cosmetics') {
      themeController.applyFashion();
    } else if (value == 'Health & Wellness') {
      themeController.applyElectronics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel("Select Theme (UI Layout)"),
          const SizedBox(height: 8),
          _buildDropdown(
            value: appController.selectedTheme,
            items: _themes,
            onChanged: (val) {
              appController.selectedTheme.value = val!;
              _applyTheme(val);
            },
          ),
          const SizedBox(height: 20),
          _buildLabel("Select Product List (Data Source)"),
          const SizedBox(height: 8),
          _buildDropdown(
            value: appController.selectedProductSource,
            items: _sources,
            onChanged: (val) {
              appController.selectedProductSource.value = val!;
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Mix & Match: Choose any UI layout (Theme) and populate it with any store's products.",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.blue[800],
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildDropdown({
    required RxString value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            elevation: 4,
            menuMaxHeight: 400,
            borderRadius: BorderRadius.circular(12),
            value: items.contains(value.value) ? value.value : items.first,
            items: items
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(
                      c,
                      style: GoogleFonts.inter(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
