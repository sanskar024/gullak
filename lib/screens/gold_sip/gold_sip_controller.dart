import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoldSipController extends GetxController {
  // --- Live Rate Logic ---
  var liveGoldRate =
      7250.0.obs; // Current rate per gram (24K) - Default Fallback
  var liveGoldRate22k = 6645.0.obs; // Calculated 22K rate
  var isRateLoading = false.obs;
  var lastUpdatedTime = "".obs;

  Timer? _refreshTimer;

  // API Config
  static const String _apiUrl =
      "https://goldpricez.com/api/rates/currency/inr/measure/gram";
  static const String _apiKey = "0972e1b06fe84dad07a29f4823e3a3690972e1b0";
  static const String _cacheKeyRate = "cached_gold_rate_24k";
  static const String _cacheKeyTime = "cached_gold_rate_time";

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
      // 1. Check Cache first (valid for 5 minutes)
      final prefs = await SharedPreferences.getInstance();
      final lastTimeStr = prefs.getString(_cacheKeyTime);
      final cachedRate = prefs.getDouble(_cacheKeyRate);

      if (lastTimeStr != null && cachedRate != null) {
        final lastTime = DateTime.parse(lastTimeStr);
        final diff = DateTime.now().difference(lastTime);
        if (diff.inMinutes < 5) {
          // Use Cache
          _updateRates(cachedRate);
          isRateLoading.value = false;
          print("✅ Using cached gold rate: $cachedRate");
          return;
        }
      }

      // 2. Fetch from API
      print("🌐 Fetching live gold rate from API...");
      final response = await http.get(
        Uri.parse(_apiUrl),
        headers: {"X-API-KEY": _apiKey, "Accept": "application/json"},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // Handle double-encoded JSON if necessary, though report says it returns clean JSON usually
        dynamic jsonResponse = json.decode(response.body);
        if (jsonResponse is String) {
          jsonResponse = json.decode(jsonResponse);
        }

        final double rate24k = (jsonResponse['gram_in_inr'] as num).toDouble();

        // 3. Cache the new rate
        await prefs.setDouble(_cacheKeyRate, rate24k);
        await prefs.setString(_cacheKeyTime, DateTime.now().toIso8601String());

        _updateRates(rate24k);
        print("✅ Live gold rate fetched: $rate24k");
      } else {
        print("⚠️ API Error: ${response.statusCode}");
        // Fallback to cache if available, else use default
        if (cachedRate != null) _updateRates(cachedRate);
      }
    } catch (e) {
      print("❌ Error fetching gold rate: $e");
      // Fallback
    } finally {
      isRateLoading.value = false;
    }
  }

  void _updateRates(double rate24k) {
    liveGoldRate.value = rate24k;
    // 22K Calculation: (24K Price / 24) * 22
    liveGoldRate22k.value = (rate24k / 24) * 22;
    lastUpdatedTime.value = DateFormat('HH:mm').format(DateTime.now());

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
