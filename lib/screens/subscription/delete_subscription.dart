import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class DeleteSubscription extends StatefulWidget {
  final String productImage;
  final String productTitle;
  final String productVariant;
  final String productPrice;
  final String subscriptionid;
  final String type;

  const DeleteSubscription(
      {super.key,
      required this.productImage,
      required this.productTitle,
      required this.productVariant,
      required this.productPrice,
      required this.subscriptionid,
      required this.type});

  @override
  State<DeleteSubscription> createState() => _DeleteSubscriptionState();
}

class _DeleteSubscriptionState extends State<DeleteSubscription> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop(); // Or Get.back() if using GetX
            },
          ),
          title: Text(
            'Delete Subscriptions',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          titleSpacing: 3),
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SubscriptionCard2(
            productImage: widget.productImage,
            productTitle: widget.productTitle,
            productVariant: widget.productVariant,
            productPrice: widget.productPrice,
            type: widget.type,
          ),
          CancelReasonWidget(),
          Spacer(),
          CancelSubscriptionButton(
            subscriptionid: widget.subscriptionid,
          )
        ],
      ),
    );
  }
}

class CancelSubscriptionButton extends StatelessWidget {
  final String subscriptionid;

  const CancelSubscriptionButton({
    required this.subscriptionid,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: height * 0.015,
              left: width * 0.045,
              right: width * 0.045,
            ),
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: const BorderSide(
                  width: 1,
                  color: Color(0xFFE7E7E7),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () async {
                    try {
                      // Delete document from Firestore
                      await FirebaseFirestore.instance
                          .collection('p_subscriptions')
                          .doc(subscriptionid)
                          .update({"status": "deleted"});

                      // Close loader
                      //    Navigator.of(context).pop();

                      // Close bottom sheet
                      Get.back();

                      // Show success snackbar
                      Future.delayed(const Duration(milliseconds: 250), () {
                        showOverlaySnackbar(
                          context: Get.overlayContext!,
                          message: 'Subscription has been deleted successfully',
                          svgAssetPath: 'assets/icons/delete.svg',
                        );
                      });
                    } catch (e) {
                      // Close loader if open
                      Navigator.of(context).pop();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error deleting subscription: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: height * 0.065,
                    padding: EdgeInsets.all(width * 0.04),
                    decoration: ShapeDecoration(
                      color: const Color(0xFF0B9061),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(width * 0.03),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Cancel Subscription',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: width * 0.045,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: height * 0.03,
            color: Colors.white,
            child: Center(
              child: Container(
                width: width * 0.28,
                height: height * 0.01,
                decoration: ShapeDecoration(
                  color: const Color(0xFFD9D9D9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(width * 0.04),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showOverlaySnackbar({
  required BuildContext context,
  required String message,
  required String svgAssetPath, // e.g. 'assets/icons/delete.svg'
  Duration duration = const Duration(seconds: 2),
  bool useBlur = false, // set false to only use dark overlay
}) {
  final overlayState = Overlay.of(context);

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) {
      final w = MediaQuery.of(ctx).size.width;
      final h = MediaQuery.of(ctx).size.height;
      return Stack(
        children: [
          // Fullscreen translucent overlay + optional blur
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                // tapping outside can also dismiss
                entry.remove();
              },
              child: Container(
                color: Colors.black.withOpacity(0.25), // dim level
                child: useBlur
                    ? BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Container(color: Colors.transparent),
                      )
                    : null,
              ),
            ),
          ),

          // Bottom centered snackbar
          Positioned(
            left: w * 0.05,
            right: w * 0.05,
            bottom: h * 0.04,
            child: Material(
              color: Colors.transparent,
              child: Container(
                height: 42, // keeps your original height
                padding:
                    EdgeInsets.symmetric(horizontal: w * 0.025, vertical: 6),
                decoration: ShapeDecoration(
                  color: const Color(0xFFC80333),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 30,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        message,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: w * 0.037, // responsive font
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      svgAssetPath,
                      width: w * 0.046,
                      height: w * 0.046,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  overlayState.insert(entry);

  // Auto remove after duration
  Future.delayed(duration, () {
    if (entry.mounted) entry.remove();
  });
}

class CancelReasonWidget extends StatefulWidget {
  const CancelReasonWidget({super.key});

  @override
  State<CancelReasonWidget> createState() => _CancelReasonWidgetState();
}

class _CancelReasonWidgetState extends State<CancelReasonWidget> {
  int selectedIndex = 0;

  final List<String> reasons = [
    'Changing the product or subscription-frequency',
    'Placing orders from a different account',
    'Delivery charges are high',
    'Delivery issues - delayed/missed/damaged',
    'Prices are high',
    'Customer support is not helpful',
    'Out of town temporarily',
    'My reason is not listed',
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.01,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reason',
            style: GoogleFonts.inter(
              color: const Color(0xFF191919),
              fontSize: width * 0.039,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: height * 0.015),
          ...List.generate(reasons.length, (index) {
            final isSelected = selectedIndex == index;
            return Padding(
              padding: EdgeInsets.only(bottom: height * 0.012),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      reasons[index],
                      style: GoogleFonts.inter(
                        color: const Color(0xFF7F7F7F),
                        fontSize: width * 0.031,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                    child: Container(
                      width: width * 0.05,
                      height: width * 0.05,
                      decoration: ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            width: 1.5,
                            color: Color(0xFF999999),
                          ),
                          borderRadius: BorderRadius.circular(500),
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: width * 0.025,
                                height: width * 0.025,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0B9061),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class SubscriptionCard2 extends StatelessWidget {
  final String productImage;
  final String productTitle;
  final String productVariant;
  final String productPrice;
  final String type;

  const SubscriptionCard2(
      {super.key,
      required this.productImage,
      required this.productTitle,
      required this.productVariant,
      required this.productPrice,
      required this.type});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: width,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Header Row
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.015,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Subscription ',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF666666),
                        fontSize: width * 0.032,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: width * 0.02),
                    Text(
                      '${type}',
                      style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: width * 0.032,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  'COD',
                  style: GoogleFonts.nunitoSans(
                    color: const Color(0xFF0B9061),
                    fontSize: width * 0.045,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Product Row
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.015,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Container(
                  width: width * 0.25,
                  height: width * 0.25,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFE9EBEE),
                    image: (productImage.isNotEmpty)
                        ? DecorationImage(
                            image: NetworkImage(productImage),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: productImage.isEmpty
                      ? const Icon(Icons.image_not_supported,
                          color: Colors.grey)
                      : null,
                ),

                SizedBox(width: width * 0.04),

                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${productTitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF191919),
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: height * 0.004),
                      Text(
                        '${productVariant}',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF7F7F7F),
                          fontSize: width * 0.030,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: height * 0.008),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹${productPrice}/pack',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF191919),
                              fontSize: width * 0.040,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          /*  Row(
                            children: [
                              Text(
                                'MRP',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF666666),
                                  fontSize: width * 0.030,
                                ),
                              ),
                              SizedBox(width: width * 0.02),
                              Text(
                                '₹150',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF666666),
                                  fontSize: width * 0.030,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),*/
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
