class GoldRate {
  final double rate24k;
  final double rate22k;
  final double rateSilver; // New field for silver per gram
  final DateTime timestamp;

  GoldRate({
    required this.rate24k,
    required this.rate22k,
    required this.rateSilver,
    required this.timestamp,
  });

  factory GoldRate.fromGoldPriceZ(Map<String, dynamic> json) {
    // Current GoldPriceZ structure
    final rate24k = (json['gram_in_inr'] as num).toDouble();
    final rate22k = (rate24k / 24) * 22;
    // Assume existing json doesn't have silver yet, default to placeholder until service updated
    // Or if json comes from MetalPriceApi...
    // Wait, let's make this factory handle the MetalPrice structure or keep this separately.
    // For now, let's modify the class, and update the factory later.
    return GoldRate(
      rate24k: rate24k,
      rate22k: rate22k,
      rateSilver: 95.0, // Placeholder default
      timestamp: DateTime.now(),
    );
  }

  factory GoldRate.fromMetalPriceApi(Map<String, dynamic> json) {
    // Expected structure: { base: "INR", rates: { XAU: ..., XAG: ... } }
    final rates = json['rates'] as Map<String, dynamic>;
    final xauRate =
        (rates['XAU'] as num).toDouble(); // Ounces of Gold per 1 INR
    final xagRate =
        (rates['XAG'] as num).toDouble(); // Ounces of Silver per 1 INR

    // Price of 1 Ounce in INR = 1 / Rate
    final priceGoldOunce = 1 / xauRate;
    final priceSilverOunce = 1 / xagRate;

    // Price per Gram = Price per Ounce / 31.1035
    final priceGoldGram = priceGoldOunce / 31.1035;
    final priceSilverGram = priceSilverOunce / 31.1035;

    return GoldRate(
      rate24k: priceGoldGram,
      rate22k: (priceGoldGram / 24) * 22,
      rateSilver: priceSilverGram,
      timestamp: DateTime.now(),
    );
  }
}
