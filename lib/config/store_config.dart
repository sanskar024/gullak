class StoreConfig {
  // ===========================================================================
  // FEATURE FLAGS & MODES
  // ===========================================================================
  /// Set to FALSE for Live Mode (Real API calls with live gold prices)
  static const bool isDemoMode = false; // ✅ CURRENTLY LIVE

  // ===========================================================================
  // EXTERNAL APIS
  // ===========================================================================
  // GoldPriceZ API - Real-time gold prices in INR
  static const String goldRateApiUrl =
      "https://goldpricez.com/api/rates/currency/inr/measure/gram";

  static const String goldRateApiKey =
      "0972e1b06fe84dad07a29f4823e3a3690972e1b0";
}
