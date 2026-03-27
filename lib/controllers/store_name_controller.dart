import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StoreNameController extends GetxController {
  final _box = GetStorage();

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

  final RxMap<String, String> storeNames = <String, String>{}.obs;

  // ✅ SINGLE reactive variable (important)
  final RxString _currentStoreName = 'Store'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadStoreNames();

    // 🔥 Listen to category changes
    try {
      final appController = Get.find<AppScreenController>();

      ever(appController.selectedCategoryText, (category) {
        _updateCurrentStoreName(category);
      });

      // initial set
      _updateCurrentStoreName(appController.selectedCategoryText.value);
    } catch (_) {}
  }

  void _loadStoreNames() {
    if (_box.hasData('storeName')) {
      _box.remove('storeName');
    }

    for (var category in _defaultNames.keys) {
      final storageKey = _getStorageKey(category);
      final storedName = _box.read(storageKey);

      storeNames[category] =
          (storedName != null && storedName is String)
              ? storedName
              : _defaultNames[category]!;
    }
  }

  String _getStorageKey(String category) {
    return 'store_name_${category.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
  }

  String getStoreName(String category) {
    return storeNames[category] ?? _defaultNames[category] ?? 'Store';
  }

  void updateStoreName(String category, String newName) {
    storeNames[category] = newName;

    final storageKey = _getStorageKey(category);
    _box.write(storageKey, newName);

    // 🔥 update current if same category
    try {
      final appController = Get.find<AppScreenController>();
      if (appController.selectedCategoryText.value == category) {
        _currentStoreName.value = newName;
      }
    } catch (_) {}
  }

  // ✅ SAME FUNCTION NAME (fixed internally)
  RxString get storeName {
    return _currentStoreName;
  }

  void _updateCurrentStoreName(String category) {
    _currentStoreName.value = getStoreName(category);
  }

  void resetToDefaults() {
    for (var category in _defaultNames.keys) {
      storeNames[category] = _defaultNames[category]!;
      final storageKey = _getStorageKey(category);
      _box.remove(storageKey);
    }

    // update current also
    try {
      final appController = Get.find<AppScreenController>();
      _updateCurrentStoreName(appController.selectedCategoryText.value);
    } catch (_) {}
  }
}