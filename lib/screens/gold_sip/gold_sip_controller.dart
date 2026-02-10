import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/gold_rate_service.dart';
import '../../models/gold_rate.dart';

class GoldSipController extends GetxController {
  // --- Live Rate Logic ---
  var liveGoldRate =
      7250.0.obs; // Current rate per gram (24K) - Default Fallback
  var liveGoldRate22k = 6645.0.obs; // Calculated 22K rate
  var isRateLoading = false.obs;
  var lastUpdatedTime = "".obs;

  Timer? _refreshTimer;
  final GoldRateService _goldRateService = GoldRateService();

  // --- Portfolio State ---
  var investedAmount = 15000.0.obs;
  var currentValuation = 16240.0.obs;
  var totalGoldGrams = 2.24.obs;
  var nextSipDate = DateTime.now().add(const Duration(days: 14)).obs;

  // --- Calculator State ---
  var calcAmount = 5000.0.obs;
  var calcYears = 5.0.obs;
  var projectedReturns = 0.0.obs;
  var totalInvested = 0.0.obs;
  var wealthGained = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchGoldRate(); // Initial fetch
    _startAutoRefresh();
    calculateProjection();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  // --- API Fetching Logic ---
  Future<void> fetchGoldRate() async {
    isRateLoading.value = true;
    try {
      final rate = await _goldRateService.fetchCurrentRate();
      _updateRates(rate);
    } catch (e) {
      print("❌ Error fetching gold rate: $e");
    } finally {
      isRateLoading.value = false;
    }
  }

  void _updateRates(GoldRate rate) {
    liveGoldRate.value = rate.rate24k;
    liveGoldRate22k.value = rate.rate22k;
    lastUpdatedTime.value = DateFormat('HH:mm').format(rate.timestamp);

    // Update portfolio valuation based on live rate?
    // currentValuation.value = totalGoldGrams.value * liveGoldRate.value;
  }

  void _startAutoRefresh() {
    // Refresh every 5 minutes to respect API limits
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      fetchGoldRate();
    });
  }

  // --- Calculator Logic ---
  void updateCalcAmount(double val) {
    calcAmount.value = val;
    calculateProjection();
  }

  void updateCalcYears(double val) {
    calcYears.value = val;
    calculateProjection();
  }

  void calculateProjection() {
    // CAGR Formula: FV = P * [({1 + i}^n - 1) / i] * (1 + i)
    // Monthly Rate (approx 11% annual)
    double monthlyRate = 0.11 / 12;
    int months = (calcYears.value * 12).round();

    double p = calcAmount.value;
    double i = monthlyRate;

    double fv = p * ((pow(1 + i, months) - 1) / i) * (1 + i);

    projectedReturns.value = fv;
    totalInvested.value = p * months;
    wealthGained.value = fv - totalInvested.value;
  }

  String get formattedNextSipDate {
    return DateFormat('dd MMM yyyy').format(nextSipDate.value);
  }
}
