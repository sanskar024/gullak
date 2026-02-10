import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/services/gold_rate_service.dart';
import '../../../models/gold_rate.dart';

class CoinDeliveryController extends GetxController {
  final GoldRateService _goldRateService = GoldRateService();

  // State
  var selectedMetal = 'Gold'.obs; // 'Gold' or 'Silver'
  var liveGoldRate24k = 0.0.obs;
  var liveSilverRate = 0.0.obs;
  var isLoading = false.obs;

  // Selected Coin for "Add"
  // tracking quantity of each weight variant?
  // Key: Weight (e.g. "0.1"), Value: Quantity
  var cartItems = <String, int>{}.obs;

  // Delivery Info
  var deliveryAddress = ''.obs;
  var deliveryName = ''.obs;

  // Constants
  // Making charges approx 8-15% depending on weight.
  // We can use a map for realistic pricing curve.
  // Smaller coins have higher making charges % usually.
  final double gstRate = 0.03;

  @override
  void onInit() {
    super.onInit();
    fetchRates();
  }

  Future<void> fetchRates() async {
    isLoading.value = true;
    try {
      final rate = await _goldRateService.fetchCurrentRate();
      liveGoldRate24k.value = rate.rate24k;
      liveSilverRate.value = rate.rateSilver;
    } catch (e) {
      print("Error fetching rates: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Price Calculation
  double getPrice(String metal, double weightArgs) {
    double baseRate =
        (metal == 'Gold') ? liveGoldRate24k.value : liveSilverRate.value;

    // Making Charges Curve (Approximate Industry Standard)
    // Gold: ~15% for <1g, ~10% for 1-5g, ~8% for >5g
    // Silver: ~25% for small, ~15% for large
    double makingChargePercent = 0.10;

    if (metal == 'Gold') {
      if (weightArgs < 1.0)
        makingChargePercent = 0.20; // High premium for very small
      else if (weightArgs < 5.0)
        makingChargePercent = 0.12;
      else
        makingChargePercent = 0.08;
    } else {
      // Silver
      if (weightArgs < 20.0)
        makingChargePercent = 0.30;
      else
        makingChargePercent = 0.15;
    }

    double baseCost = baseRate * weightArgs;
    double withMaking = baseCost * (1 + makingChargePercent);
    double withGST = withMaking * (1 + gstRate);

    // Round to nearest rupee or realistic cent
    return withGST;
  }

  String formatPrice(double price) {
    return NumberFormat("##,##,###")
        .format(price.toInt()); // Round to int for clean UI
  }

  // Cart Logic
  void addToCart(String weightKey) {
    cartItems[weightKey] = (cartItems[weightKey] ?? 0) + 1;
  }

  void removeFromCart(String weightKey) {
    if (cartItems.containsKey(weightKey)) {
      if (cartItems[weightKey]! > 1) {
        cartItems[weightKey] = cartItems[weightKey]! - 1;
      } else {
        cartItems.remove(weightKey);
      }
    }
  }

  int getQuantity(String weightKey) {
    return cartItems[weightKey] ?? 0;
  }

  int get totalItems {
    return cartItems.values.fold(0, (sum, qty) => sum + qty);
  }

  double get cartTotalValue {
    double total = 0.0;
    cartItems.forEach((weightStr, qty) {
      // Parse weight "0.1gm" -> 0.1
      try {
        double w = double.parse(weightStr.replaceAll(RegExp(r'[^0-9.]'), ''));
        double price = getPrice(selectedMetal.value, w);
        total += price * qty;
      } catch (e) {
        print("Error calc cart total: $e");
      }
    });
    return total;
  }
}
