import 'dart:math';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/services/gold_rate_service.dart';

class DigitalGoldController extends GetxController {
  // --- Live Rate Logic ---
  final GoldRateService _goldRateService = GoldRateService();
  var goldRate = 7650.0.obs; // Default fallback, previously liveGoldRate24k
  var lastUpdatedTime = "".obs;
  var isRateLoading = false.obs;

  // --- User Selection State ---
  var investmentType = 'SIP'.obs; // 'SIP' or 'One Time'
  var frequency = 'Daily'.obs; // 'Daily', 'Weekly', 'Monthly'

  // SIP specifics
  var amount = 150.0.obs;

  // One Time specifics
  var oneTimeWeight = 2.0.obs; // in grams

  var isStepUpEnabled = false.obs;
  var stepUpPercentage = 10.0.obs;

  // --- Calculation Results ---
  var returns = 0.0.obs; // previously projectedReturns
  var investedAmount = 0.0.obs; // previously totalInvested
  var wealthGained = 0.0.obs;
  var payableAmount = 0.0.obs; // New for One Time

  // Constants
  final double annualReturnRate = 0.11; // 11% p.a.
  final int duratinYears = 5;

  @override
  void onInit() {
    super.onInit();
    _fetchGoldRate();

    // Listen for changes to recalculate
    ever(investmentType, (_) => calculateReturns());
    ever(frequency, (_) => calculateReturns());
    ever(amount, (_) => calculateReturns());
    ever(isStepUpEnabled, (_) => calculateReturns());
    ever(oneTimeWeight, (_) => calculateReturns());
  }

  Future<void> _fetchGoldRate() async {
    isRateLoading.value = true;
    try {
      final rate = await _goldRateService.fetchCurrentRate();
      goldRate.value = rate.rate24k;
      lastUpdatedTime.value = DateFormat('HH:mm').format(rate.timestamp);
    } catch (e) {
      print("Error fetching rate: $e");
    } finally {
      isRateLoading.value = false;
      calculateReturns(); // Trigger initial calc after rate is fetched
    }
  }

  void updateAmount(double val) {
    amount.value = val;
  }

  void toggleStepUp(bool? val) {
    isStepUpEnabled.value = val ?? false;
  }

  void setOneTimeWeight(double quantity) {
    oneTimeWeight.value = quantity;
  }

  void setFrequency(String freq) {
    frequency.value = freq;
  }

  void calculateReturns() {
    if (investmentType.value == 'One Time') {
      _calculateOneTime();
    } else {
      _calculateSIP();
    }
  }

  void _calculateOneTime() {
    // Investment is the value of gold purchased (Weight * Rate)
    // Payable is Investment + GST (3%)

    double investedVal = oneTimeWeight.value * goldRate.value;
    double gst = investedVal * 0.03;

    investedAmount.value = investedVal;
    payableAmount.value = investedVal + gst;

    // Projected Returns (FV) = P * (1 + r)^n
    double fv = investedVal * pow(1 + annualReturnRate, duratinYears);
    returns.value = fv;

    wealthGained.value = fv - investedVal;
  }

  void _calculateSIP() {
    double r = annualReturnRate; // annual rate
    double currentInstallment = amount.value;

    // Determine periods per year
    int periodsPerYear;
    if (frequency.value == 'Daily') {
      periodsPerYear = 365;
    } else if (frequency.value == 'Weekly') {
      periodsPerYear = 52;
    } else {
      periodsPerYear = 12; // Monthly
    }

    double ratePerPeriod = r / periodsPerYear;

    double fv = 0.0;
    double totalInv = 0.0;

    // If Step Up is enabled, we increase the installment amount annually
    for (int year = 1; year <= duratinYears; year++) {
      // For each period in this year
      for (int period = 1; period <= periodsPerYear; period++) {
        // Add investment
        fv = (fv + currentInstallment) * (1 + ratePerPeriod);
        totalInv += currentInstallment;
      }

      // Apply Step Up at the end of the year if enabled
      if (isStepUpEnabled.value) {
        currentInstallment =
            currentInstallment * (1 + (stepUpPercentage.value / 100));
      }
    }

    returns.value = fv;
    investedAmount.value = totalInv;
    wealthGained.value = fv - totalInv;
  }

  // Comparison helper for Edit Step-Up Screen
  double calculateSipReturnsForComparison(double stepUpPercent) {
    double r = annualReturnRate;
    double currentInstallment = amount.value;

    // Determine periods per year
    int periodsPerYear;
    if (frequency.value == 'Daily') {
      periodsPerYear = 365;
    } else if (frequency.value == 'Weekly') {
      periodsPerYear = 52;
    } else {
      periodsPerYear = 12; // Monthly
    }

    double ratePerPeriod = r / periodsPerYear;
    double fv = 0.0;

    for (int year = 1; year <= duratinYears; year++) {
      for (int period = 1; period <= periodsPerYear; period++) {
        fv = (fv + currentInstallment) * (1 + ratePerPeriod);
      }
      // Apply Step Up
      if (stepUpPercent > 0) {
        currentInstallment = currentInstallment * (1 + (stepUpPercent / 100));
      }
    }
    return fv;
  }

  String get formattedReturns =>
      NumberFormat("##,##,###").format(returns.value.round());
  String get formattedInvested =>
      NumberFormat("##,##,###").format(investedAmount.value.round());
  String get formattedEarnings =>
      NumberFormat("##,##,###").format(wealthGained.value.round());
  String get formattedPayable =>
      NumberFormat("##,##,###.##").format(payableAmount.value);
  String get formattedAmount =>
      NumberFormat("##,###").format(amount.value.round());
}
