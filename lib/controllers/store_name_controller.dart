import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StoreNameController extends GetxController {
  final _box = GetStorage();
  final RxString storeName = 'Tanishq'.obs;

  @override
  void onInit() {
    super.onInit();
    // Load from storage if exists
    final storedName = _box.read('storeName');
    if (storedName != null) {
      storeName.value = storedName;
    }
  }

  void updateStoreName(String newName) {
    storeName.value = newName;
    _box.write('storeName', newName); // Persist
  }
}
