import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import 'dashed_divider.dart';

class PriceSummary2 extends StatelessWidget {
  final CartController controller = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("pricing_details")
          .doc("pricing")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("âš ï¸  No pricing details found"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;

        // Platform fee (commented intentionally â€” donâ€™t remove)
        // var platformFee = data["platform_fee"]["fee"] ?? 0;
        // var platformStatus = data["platform_fee"]["status"] ?? false;
        // platformFee = 0;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('shipping_rules')
              .where('is_active', isEqualTo: true)
              .snapshots(),
          builder: (context, shippingSnapshot) {
            if (shippingSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!shippingSnapshot.hasData ||
                shippingSnapshot.data!.docs.isEmpty) {
              return const Center(child: Text(""));
            }

            // Determine applicable rule
            final totalPrice = controller.totalPrice.value; // Use .value for Rx
            num shippingFee = 0;

            for (var doc in shippingSnapshot.data!.docs) {
              final rule = doc.data() as Map<String, dynamic>;
              final min = rule['min_price'] ?? 0;
              final max = rule['max_price'] ?? 0;
              final charge = rule['shipping_charge'] ?? 0;

              if (totalPrice >= min && totalPrice <= max) {
                shippingFee = charge;
                break;
              }
            }

            // If no rule matched â†’ Free
            final isFree = shippingFee == 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.2),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.fromLTRB(1, 16, 1, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Price Details',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),

                            _buildPriceRow(
                              'Price (${controller.cartItems.length} items)',
                              'â‚¹${controller.totalPrice}',
                              null,
                            ),

                            // âœ… Promo Discount
                            (controller.isfirstCoupnApplied.value ||
                                    controller.issecondCouponApplied.value)
                                ? Column(
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Text(
                                            'Promo Discount',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            controller.totalcouponvalue.value
                                                .toString(),
                                            style: const TextStyle(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),

                            const SizedBox(height: 8),

                            // âœ… Dynamic Shipping Fee from shipping_rules
                            _buildPriceRow(
                              'Shipping fee',
                              isFree ? '' : 'â‚¹$shippingFee',
                              isFree ? 'Free' : null,
                              isUnderlined: false,
                            ),

                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),
                            _buildPriceRow(
                              'TOTAL AMOUNT',
                              'â‚¹${controller.finaltotalPrice}',
                              null,
                              isTotal: true,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPriceRow(
    String label,
    String value1,
    String? value2, {
    bool isUnderlined = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : null,
            fontSize: isTotal ? 14 : 12,
          ),
        ),
        Row(
          children: [
            if (value1.isNotEmpty)
              Text(
                value1,
                style: TextStyle(
                  decoration: (label == "Shipping fee") ? null : null,
                  fontWeight: isTotal ? FontWeight.bold : null,
                  fontSize: isTotal ? 16 : 14,
                  color: (label == "Discount" || label == "TOTAL AMOUNT")
                      ? const Color.fromRGBO(11, 144, 97, 1)
                      : Colors.black,
                ),
              ),
            if (value2 != null) ...[
              const SizedBox(width: 8),
              Text(
                value2,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
