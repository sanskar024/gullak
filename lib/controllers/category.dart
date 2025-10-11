import 'package:flutter/cupertino.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class CategoryController extends GetxController {
  RxBool showSearch = false.obs;
  TextEditingController searchController = TextEditingController();
  RxString searchText = ''.obs;

  void toggleSearch() {
    showSearch.value = !showSearch.value;

    if (!showSearch.value) {
      // Clear the text if search bar is hidden
      searchController.clear();
      searchText.value = '';
    }
  }


  void onSearchChanged(String value) {
    searchText.value = value.trim().toLowerCase();
  }
}
