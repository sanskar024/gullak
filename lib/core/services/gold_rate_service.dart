import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/store_config.dart';
import '../../models/gold_rate.dart';

class GoldRateService {
  // ===========================================================================
  // SILVER API — MetalPriceApi (UNTOUCHED — DO NOT CHANGE)
  // ===========================================================================
  static const String _silverApiKey = 'ed389bc3aec5d845bb4240fe7f55e967';
  static const String _silverBaseUrl =
      'https://api.metalpriceapi.com/v1/latest';

  // ===========================================================================
  // GOLD API — GoldPriceZ (from StoreConfig)
  // ===========================================================================
  // Gold API key and URL come from StoreConfig:
  //   StoreConfig.goldRateApiKey  = '0972e1b06fe84dad07a29f4823e3a3690972e1b0'
  //   StoreConfig.goldRateApiUrl  = 'https://goldpricez.com/api/rates/currency/inr/measure/gram'

  // ===========================================================================
  // CACHE KEYS
  // ===========================================================================
  static const String _cacheKeyRate = 'cached_gold_rate_v3';
  static const String _cacheKeyTime = 'cached_gold_time_v3';
  static const Duration _cacheDuration = Duration(minutes: 5);

  /// Main entry point — called by all controllers (DigitalGoldController,
  /// SilverController, GoldSipController).
  Future<GoldRate> fetchCurrentRate() async {
    if (StoreConfig.isDemoMode) {
      return _generateDemoRate();
    }

    try {
      // 1. Check Cache first
      final cachedRate = await _getCachedRate();
      if (cachedRate != null) {
        print(
            '✅ Returning cached rate (Age: ${DateTime.now().difference(cachedRate.timestamp).inMinutes} min)');
        return cachedRate;
      }

      // 2. Fetch GOLD from GoldPriceZ + SILVER from MetalPriceApi in parallel
      print('🌐 Fetching live GOLD rate from GoldPriceZ API...');
      print('🌐 Fetching live SILVER rate from MetalPriceApi...');

      final results = await Future.wait([
        _fetchGoldFromGoldPriceZ(),
        _fetchSilverFromMetalPriceApi(),
      ]);

      final double rate24k = results[0] as double;
      final double rate22k = (rate24k / 24) * 22;
      final double rateSilver = results[1] as double;

      final rate = GoldRate(
        rate24k: rate24k,
        rate22k: rate22k,
        rateSilver: rateSilver,
        timestamp: DateTime.now(),
      );

      print(
          '✅ Live gold rate fetched successfully: ₹${rate24k.toStringAsFixed(2)}/g (24K)');
      print(
          '✅ Live silver rate fetched successfully: ₹${rateSilver.toStringAsFixed(2)}/g');

      await _cacheRate(rate);
      return rate;
    } catch (e) {
      print('❌ GoldRateService Exception: $e');

      // Try to return stale/expired cache if network fails
      final staleRate = await _getStaleCache();
      if (staleRate != null) {
        print('⚠️ Network failed. Returning stale cache.');
        return staleRate;
      }

      // Final Fallback
      print('🔄 Using fallback rates');
      return _getFallbackRate();
    }
  }

  // ===========================================================================
  // GOLD — GoldPriceZ API
  // ===========================================================================
  /// Fetches the live 24K gold rate per gram in INR from GoldPriceZ.
  /// Returns the rate as a [double].
  Future<double> _fetchGoldFromGoldPriceZ() async {
    final uri = Uri.parse(StoreConfig.goldRateApiUrl);
    final headers = {
      'X-API-KEY': StoreConfig.goldRateApiKey,
      'Accept': 'application/json',
    };

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      dynamic data = json.decode(response.body);
      // Handle double-encoded JSON (API sometimes returns stringified JSON)
      if (data is String) data = json.decode(data);

      final rate24k = (data['gram_in_inr'] as num).toDouble();
      return rate24k;
    } else {
      throw Exception(
          'GoldPriceZ API error: ${response.statusCode} - ${response.body}');
    }
  }

  // ===========================================================================
  // SILVER — MetalPriceApi (UNTOUCHED LOGIC)
  // ===========================================================================
  /// Fetches the live silver rate per gram in INR from MetalPriceApi.
  /// Returns the silver price per gram as a [double].
  Future<double> _fetchSilverFromMetalPriceApi() async {
    final uri = Uri.parse(
        '$_silverBaseUrl?api_key=$_silverApiKey&base=INR&currencies=XAG');

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      dynamic data = json.decode(response.body);
      if (data is String) data = json.decode(data);

      final rates = data['rates'] as Map<String, dynamic>;
      final xagRate = (rates['XAG'] as num).toDouble();

      // Price of 1 Ounce of Silver in INR = 1 / xagRate
      final priceSilverOunce = 1 / xagRate;
      // Price per Gram = Price per Ounce / 31.1035
      final priceSilverGram = priceSilverOunce / 31.1035;

      return priceSilverGram;
    } else {
      throw Exception(
          'MetalPriceApi error: ${response.statusCode} - ${response.body}');
    }
  }

  // ===========================================================================
  // CACHING
  // ===========================================================================
  Future<GoldRate?> _getCachedRate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_cacheKeyRate) ||
        !prefs.containsKey(_cacheKeyTime)) {
      return null;
    }

    final timestampStr = prefs.getString(_cacheKeyTime);
    if (timestampStr == null) return null;

    final timestamp = DateTime.parse(timestampStr);
    if (DateTime.now().difference(timestamp) > _cacheDuration) {
      return null; // Cache expired
    }

    final rateJson = json.decode(prefs.getString(_cacheKeyRate)!);
    return GoldRate(
      rate24k: (rateJson['rate24k'] as num).toDouble(),
      rate22k: (rateJson['rate22k'] as num).toDouble(),
      rateSilver: (rateJson['rateSilver'] as num?)?.toDouble() ?? 95.0,
      timestamp: timestamp,
    );
  }

  Future<GoldRate?> _getStaleCache() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_cacheKeyRate)) return null;

    final rateJson = json.decode(prefs.getString(_cacheKeyRate)!);
    final timestampStr =
        prefs.getString(_cacheKeyTime) ?? DateTime.now().toIso8601String();

    return GoldRate(
      rate24k: (rateJson['rate24k'] as num).toDouble(),
      rate22k: (rateJson['rate22k'] as num).toDouble(),
      rateSilver: (rateJson['rateSilver'] as num?)?.toDouble() ?? 95.0,
      timestamp: DateTime.parse(timestampStr),
    );
  }

  Future<void> _cacheRate(GoldRate rate) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = {
      'rate24k': rate.rate24k,
      'rate22k': rate.rate22k,
      'rateSilver': rate.rateSilver,
    };
    await prefs.setString(_cacheKeyRate, json.encode(jsonMap));
    await prefs.setString(_cacheKeyTime, rate.timestamp.toIso8601String());
  }

  // ===========================================================================
  // FALLBACKS
  // ===========================================================================
  GoldRate _generateDemoRate() {
    return GoldRate(
      rate24k: 7200.0,
      rate22k: 6600.0,
      rateSilver: 95.0,
      timestamp: DateTime.now(),
    );
  }

  GoldRate _getFallbackRate() {
    return GoldRate(
      rate24k: 7650.0, // Default fallback
      rate22k: 7012.0,
      rateSilver: 95.0,
      timestamp: DateTime.now(),
    );
  }
}
