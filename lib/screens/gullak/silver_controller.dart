import 'dart:math';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/services/gold_rate_service.dart';

class SilverController extends GetxController {
  // State
  var silverRate = 95.0.obs; // Default ~95/gm
  var isRateLoading = false.obs;
  final GoldRateService _goldRateService = GoldRateService();
  var investmentType =
      'One Time'.obs; // Default to One Time as per similar page

  // SIP State
  var sipFrequency = 'Monthly'.obs;
  var sipAmount = 5000.0.obs;
  var sipDate = 1.obs; // Day of month 1-31

  // One Time State
  var oneTimeWeight = 1000.0.obs; // Grams

  // Results
  var projectedReturnsValue = 0.0.obs;
  var projectedReturnsWeight = 0.0.obs;
  var totalAmount = 0.0.obs; // For One Time "Total Amount" display

  // Constants
  final double annualReturnRate = 0.11; // 11% growth p.a.
  final double gstRate = 0.03; // 3% GST
  final int durationYears = 5;

  @override
  void onInit() {
    super.onInit();
    _fetchLiveRates();

    // Listeners
    ever(investmentType, (_) => calculate());
    ever(sipFrequency, (_) => calculate());
    ever(sipAmount, (_) => calculate());
    ever(sipDate, (_) => calculate());
    ever(oneTimeWeight, (_) => calculate());
  }

  Future<void> _fetchLiveRates() async {
    isRateLoading.value = true;
    try {
      final rate = await _goldRateService.fetchCurrentRate();
      if (rate.rateSilver > 0) {
        silverRate.value = rate.rateSilver;
      }
    } catch (e) {
      print("Error fetching silver rate: $e");
    } finally {
      isRateLoading.value = false;
      calculate();
    }
  }

  void calculate() {
    if (investmentType.value == 'SIP') {
      _calculateSIP();
    } else {
      _calculateOneTime();
    }
  }

  void _calculateOneTime() {
    // Input: Weight (gm)
    // Total Amount (Cost) = Weight * Rate * (1 + GST)
    // Projected Value = Weight * (Rate * (1+r)^5) ?
    // Or just Value * (1+r)^5 (compounded value)

    // 1. Current Cost
    double baseCost = oneTimeWeight.value * silverRate.value;
    totalAmount.value = baseCost * (1 + gstRate);

    // 2. Projected Returns (5 years)
    // Logic: You hold 'oneTimeWeight' grams.
    // Price appreciates by annualReturnRate.
    // Future Rate = Current Rate * (1 + r)^5
    // Future Value = Weight * Future Rate

    double futureRate =
        silverRate.value * pow(1 + annualReturnRate, durationYears);
    projectedReturnsValue.value = oneTimeWeight.value * futureRate;
    projectedReturnsWeight.value = oneTimeWeight.value; // Weight remains same
  }

  void _calculateSIP() {
    // Input: Amount (₹), Frequency
    // Accumulate grams over 5 years

    double r = annualReturnRate;
    double currentInstallment = sipAmount.value;
    double accumulatedGrams = 0.0;
    double futurePrice = silverRate.value; // Starts at current

    int periodsPerYear = 12;
    if (sipFrequency.value == 'Weekly') periodsPerYear = 52;
    if (sipFrequency.value == 'Daily') periodsPerYear = 365;

    double ratePerPeriod =
        r / periodsPerYear; // Growth of silver price per period

    // Simulate 5 years
    for (int year = 1; year <= durationYears; year++) {
      for (int i = 0; i < periodsPerYear; i++) {
        // Price increases
        futurePrice = futurePrice *
            (1 +
                ratePerPeriod /
                    100); // Wait, ratePerPeriod is usually fraction?
        // No, assuming constant growth curve: P_t = P_0 * (1+r)^t
        // Let's use standard compound formula for price at time t

        double t = (year - 1) + (i / periodsPerYear);
        double priceAtT = silverRate.value * pow(1 + r, t);

        // Grams bought = Amount / PriceAtT
        // Note: Real SIPs usually cut GST from amount first?
        // Or is amount purely for gold/silver?
        // Let's assume Amount includes GST for purchasing power?
        // Usually "Invested 5000" means you pay 5000. Gold bought is 5000 / (Rate * 1.03)

        double effectiveAmount = currentInstallment / (1 + gstRate);
        double gramsBought = effectiveAmount / priceAtT;
        accumulatedGrams += gramsBought;
      }
    }

    projectedReturnsWeight.value = accumulatedGrams;

    // Value at end of 5 years
    double finalPrice = silverRate.value * pow(1 + r, durationYears);
    projectedReturnsValue.value = accumulatedGrams * finalPrice;

    // Note: This logic results in slightly lower grams than simply Amount/CurrentRate * periods
    // because price is increasing. This is realistic.
  }

  // Setters
  void setSipAmount(double val) => sipAmount.value = val;
  void setOneTimeWeight(double val) => oneTimeWeight.value = val;
  void setFrequency(String val) => sipFrequency.value = val;
  void setSipDate(int day) => sipDate.value = day;

  // Formatters
  String get formattedSipAmount =>
      NumberFormat("##,##,###").format(sipAmount.value.toInt());
  String get formattedOneTimeWeight =>
      oneTimeWeight.value.toStringAsFixed(0); // e.g. 1000
  String get formattedTotalAmount =>
      NumberFormat("##,##,###").format(totalAmount.value.toInt());
  String get formattedProjectedValue =>
      NumberFormat("##,##,###.##").format(projectedReturnsValue.value);
  String get formattedProjectedWeight =>
      NumberFormat("##,##,###.##").format(projectedReturnsWeight.value);
}
