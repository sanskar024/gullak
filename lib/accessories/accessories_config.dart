import 'package:flutter/material.dart';

class AccessoriesConfig {
  static const String storeName = "DAKSHIS";
  static const String logoPath =
      "assets/images/accessories/logo.png"; // Placeholder

  // Announcement Banner
  static const String announcementText =
      "Order Now | Get Flat ₹50/- Discount on 1st Order | Hurry Up!!";
  static const Color announcementBgColor = Color(0xFFFF0000);
  static const Color announcementTextColor = Colors.white;

  // Trust Badges
  static const List<String> trustBadges = [
    "Best Quality at the Most Affordable Price 🙏",
    "10 Lakh+ Happy Customers ❤️",
    "India's No.1 Spiritual Brand ✨",
  ];

  // Hero Section
  static const String heroTitle = "Dakshis Spiritual World";
  static const String heroSubtitle = "Siddhi / Energized";
  static const String heroTagline = "Not Just a Product, A Divine Connection";
  static const String heroButtonText = "SHOP NOW";

  // Sections
  static const String section1Title = "NEW YEAR PICKS";
  static const String section1Subtitle = "UNDER ₹300";
  static const String section2Title = "Sacred Rudraksha";
  static const String section3Title = "Divine Collection";
  static const String section4Title = "Spiritual Universe";

  // Category Thumbnails
  static const String categoryKarungaliImg =
      "assets/images/accessories/Divine_Karungali.png";
  static const String categoryRudrakshaImg =
      "assets/images/accessories/Divine_Rudraksha.png";
  static const String categoryNecklaceImg =
      "assets/images/accessories/Divine_Necklace.png";
  static const String categoryBraceletImg =
      "assets/images/accessories/Divine_Bracelet.png";

  // Typography
  static const String primaryFont = 'Bodoni Moda';
  static const String secondaryFont = 'Inter';

  // Footer Content
  static const String founderName = "Aniket";
  static const String founderQuote =
      "Dakshis was born with a simple dream to make spirituality affordable for everyone. We bring the best quality Rudraksha, Karungali, and sacred jewelry at prices every devotee can trust. At Dakshis, you don't just wear ornaments, you carry blessings, faith, and positivity.";
  static const String foundedYear = "2023";
  static const String instagramHandle = "@dakshis.com_";
  static const String customerSupport = "+91 8866845523";

  static const List<Map<String, dynamic>> under300Products = [
    {
      'name': 'DIVINE HANUMAN LOCKET WITH CHAIN',
      'salePrice': 299,
      'regularPrice': 1999,
      'discount': 85,
      'image': 'assets/images/accessories/DIVINE_HANUMAN_LOCKET_WITH_CHAIN.png',
    },
    {
      'name': 'Mahabali Hanuman Necklace',
      'salePrice': 299,
      'regularPrice': 1999,
      'discount': 85,
      'image': 'assets/images/accessories/Mahabali_Hanuman_Necklace.png',
    },
    {
      'name': 'Divine OM Locket With Chain',
      'salePrice': 299,
      'regularPrice': 1299,
      'discount': 77,
      'image': 'assets/images/accessories/Divine_OM_Locket_With_Chain.png',
    },
    {
      'name': 'Hanuman With Gada Locket With Silver Plated Chain',
      'salePrice': 299,
      'regularPrice': 999,
      'discount': 70,
      'image':
          'assets/images/accessories/Hanuman_With_Gada_Locket_With_Silver_Plated_Chain.png',
    },
  ];

  static const List<Map<String, dynamic>> divineCollectionProducts = [
    {
      'name': 'Divine Murugan Trishul Karungali Malai',
      'salePrice': 499,
      'regularPrice': 1499,
      'discount': 67,
      'image':
          'assets/images/accessories/Divine_Murugan_Trishul_Karungali_Malai.png',
    },
    {
      'name': 'Karungali Jaap Mala & Bracelet Combo',
      'salePrice': 699,
      'regularPrice': 1999,
      'discount': 65,
      'image':
          'assets/images/accessories/Karungali_Jaap_Mala_Bracelet_Combo.png',
    },
    {
      'name': 'Original Karungali Malai 108 Beads - Certified',
      'salePrice': 499,
      'regularPrice': 1999,
      'discount': 75,
      'image':
          'assets/images/accessories/Original_Karungali_Malai_108_Beads_Ebony_Wood_-_Ce.png',
    },
    {
      'name': 'Karungali Damaru Bracelet',
      'salePrice': 499,
      'regularPrice': 1999,
      'discount': 75,
      'image': 'assets/images/accessories/Karungali_Damaru_Bracelet.png',
    },
    {
      'name': 'Karungali Silver Cap Malai - Certified',
      'salePrice': 499,
      'regularPrice': 1999,
      'discount': 75,
      'image':
          'assets/images/accessories/Karungali_Silver_Cap_Malai_-_Certified.png',
    },
    {
      'name': 'Karungali Rudraksha Bracelet',
      'salePrice': 498,
      'regularPrice': 1299,
      'discount': 62,
      'image': 'assets/images/accessories/Karungali_Rudraksha_Bracelet.png',
    },
    {
      'name': 'Lord Murugan Blessing Combo',
      'salePrice': 699,
      'regularPrice': 1999,
      'discount': 65,
      'image': 'assets/images/accessories/Lord_Murugan_Blessing_Combo.png',
    },
    {
      'name': 'Silver Plated Rudraksha Karungali Mala',
      'salePrice': 499,
      'regularPrice': 1299,
      'discount': 62,
      'image':
          'assets/images/accessories/Silver_Plated_Rudraksha_Karungali_Mala.png',
    },
    {
      'name': 'Silver Plated Karungali Mala + Bracelet Combo',
      'salePrice': 799,
      'regularPrice': 1499,
      'discount': 47,
      'image':
          'assets/images/accessories/Silver_Plated_Karungali_Mala_Bracelet_Combo.png',
    },
    {
      'name': 'Karungali Malai with Silver Murugan Pendant',
      'salePrice': 599,
      'regularPrice': 1299,
      'discount': 54,
      'image':
          'assets/images/accessories/Karungali_Malai_with_Silver_Murugan_Pendant.png',
    },
  ];

  static const List<Map<String, dynamic>> allProducts = [
    ...under300Products,
    ...divineCollectionProducts,
  ];
}
