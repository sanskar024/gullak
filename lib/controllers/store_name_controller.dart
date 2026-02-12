import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StoreNameController extends GetxController {
  final _box = GetStorage();

  // Default store names for each category
  final Map<String, String> _defaultNames = {
    'Fashion and apparel': 'KALKI',
    'fashion': 'KALKI',
    'Food and beverages (specialty/food gifts)': 'Tasty Bites',
    'food': 'Tasty Bites',
    'beverage': 'Tasty Bites',
    'Electronics and tech accessories': 'Tech Hub',
    'electronics': 'Tech Hub',
    'tech': 'Tech Hub',
    'Jewellery and gold': 'Tanishq',
    'jewellery': 'Tanishq',
    'Gold and Jewellery 2': 'Kalyan',
    'Accessories store': 'Accessories Hub',
    'accessories': 'Accessories Hub',
    'Jewellery': 'Tanishq',
    'Fashion & Apparel': 'KALKI',
    'Beauty & Cosmetics': 'Nykaa',
    'beauty': 'Nykaa',
    'cosmetics': 'Nykaa',
    'Food & Beverage': 'Tasty Bites',
    'Health & Wellness': 'Life in July',
    'health': 'Life in July',
    'Gullak': 'Gullak',
    'gullak': 'Gullak',
  };

  // Observable map to store names per category
  final RxMap<String, String> storeNames = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadStoreNames();
  }

  void _loadStoreNames() {
    // Clear legacy single storeName key if exists
    if (_box.hasData('storeName')) {
      _box.remove('storeName');
    }

    // Load stored names or use defaults for each category
    for (var category in _defaultNames.keys) {
      final storageKey = _getStorageKey(category);
      final storedName = _box.read(storageKey);
      if (storedName != null && storedName is String) {
        storeNames[category] = storedName;
      } else {
        storeNames[category] = _defaultNames[category]!;
      }
    }
  }

  // Create a safe storage key from category name
  String _getStorageKey(String category) {
    return 'store_name_${category.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
  }

  // Get store name for a specific category
  String getStoreName(String category) {
    final name = storeNames[category];
    if (name != null) {
      return name;
    }
    return _defaultNames[category] ?? 'Store';
  }

  // Update store name for a specific category
  void updateStoreName(String category, String newName) {
    storeNames[category] = newName;
    final storageKey = _getStorageKey(category);
    _box.write(storageKey, newName);
    storeNames.refresh();
  }

  // BACKWARD COMPATIBLE: Returns store name for currently selected category
  RxString get storeName {
    try {
      final appController = Get.find<AppScreenController>();
      final currentCategory = appController.selectedCategoryText.value;
      return getStoreName(currentCategory).obs;
    } catch (e) {
      // Fallback if AppScreenController is not available
      return 'Store'.obs;
    }
  }

  // Reset all store names to defaults
  void resetToDefaults() {
    for (var category in _defaultNames.keys) {
      storeNames[category] = _defaultNames[category]!;
      final storageKey = _getStorageKey(category);
      _box.remove(storageKey);
    }
    storeNames.refresh();
  }
}
