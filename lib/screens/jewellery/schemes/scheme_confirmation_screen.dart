import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:HSCustomerDemo/controllers/user_schemes_controller.dart';
import 'package:HSCustomerDemo/screens/jewellery/schemes/jewellery_schemes_dashboard.dart';

class SchemeConfirmationScreen extends StatelessWidget {
  final EnrolledScheme scheme;

  const SchemeConfirmationScreen({super.key, required this.scheme});

  @override
  Widget build(BuildContext context) {
    final Color maroon = const Color(0xFF832729);
    final Color gold = const Color(0xFFD4AF37);
    final Color darkBlue = const Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.offAll(() =>
              const JewellerySchemesDashboard()), // Go back to dashboard properly
        ),
        centerTitle: true,
        title: Text(
          "CONFIRMATION",
          style: GoogleFonts.inter(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // 1. Success Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green[50], // Very light green bg
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 30),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Payment Successful",
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "â‚¹ ${NumberFormat('#,##,###').format(scheme.monthlyAmount)}",
              style: GoogleFonts.playfairDisplay(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Credited to Scheme #${scheme.id}",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 30),

            // 2. Receipt Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildReceiptRow(
                      "Receipt ID", "#TAN-${scheme.id.substring(3)}"),
                  const SizedBox(height: 16),
                  _buildReceiptRow(
                      "Date",
                      DateFormat('MMM dd, yyyy, hh:mm a')
                          .format(DateTime.now())),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Payment Mode",
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.grey[600])),
                      Row(
                        children: [
                          Icon(Icons.payment,
                              size: 16,
                              color: Colors.grey[600]), // UPI Icon placeholder
                          const SizedBox(width: 6),
                          Text("UPI",
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 3. Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.download_outlined,
                        size: 18, color: Colors.grey[700]),
                    label: Text("Download\nInvoice",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.grey[800])),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to dashboard with active scheme updated
                      Get.offAll(() => const JewellerySchemesDashboard());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text("Done",
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // 4. Timeline / Scheme Progress Preview
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scheme.planName,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: maroon,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${scheme.totalInstallments} MONTH PLAN",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: maroon.withOpacity(0.6),
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("Total Saved",
                              style: GoogleFonts.inter(
                                  fontSize: 10, color: Colors.grey)),
                          Text(
                            "â‚¹ ${NumberFormat('#,##,###').format(scheme.monthlyAmount)}", // Only 1st installment paid
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: maroon,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Timeline items
                  _buildTimelineItem(
                    isCompleted: true,
                    isJustPaid: true,
                    installmentNo: 1,
                    date: DateTime.now(),
                    maroon: maroon,
                  ),
                  _buildTimelineItem(
                    isCompleted: false,
                    isJustPaid: false,
                    installmentNo: 2,
                    date: scheme.nextDueDate,
                    maroon: maroon,
                  ),
                  _buildTimelineItem(
                    isCompleted: false,
                    isJustPaid: false,
                    installmentNo: 3,
                    date: DateTime(scheme.nextDueDate.year,
                        scheme.nextDueDate.month + 1, scheme.nextDueDate.day),
                    maroon: maroon,
                    isLast: true, // Just show 3 preview items
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 5. Autopay Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2C), // Dark charcoal
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.savings, color: gold, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Autopay is safer",
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 13),
                        ),
                        Text(
                          "Never miss a maturity bonus",
                          style: GoogleFonts.inter(
                              color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text("Enable",
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
        Text(value,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      ],
    );
  }

  Widget _buildTimelineItem({
    required bool isCompleted,
    required bool isJustPaid,
    required int installmentNo,
    required DateTime date,
    required Color maroon,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCompleted ? maroon : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: isCompleted ? maroon : Colors.grey.shade300,
                        width: 2),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Center(
                          child: Text("$installmentNo",
                              style: GoogleFonts.inter(
                                  fontSize: 10, color: Colors.grey))),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted ? maroon : Colors.grey.shade200,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "${installmentNo}${_getOrdinal(installmentNo)} Installment",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: isJustPaid
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isJustPaid
                                  ? maroon
                                  : (isCompleted
                                      ? Colors.black87
                                      : Colors.grey[600]),
                            ),
                          ),
                          if (isJustPaid) ...[
                            const SizedBox(width: 6),
                            Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37),
                                    shape: BoxShape.circle))
                          ]
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isJustPaid
                            ? DateFormat('MMM dd, yyyy').format(date)
                            : (isCompleted
                                ? DateFormat('MMM dd, yyyy').format(date)
                                : "Due: ${DateFormat('MMM dd, yyyy').format(date)}"),
                        style:
                            GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isJustPaid
                          ? Colors.green[50]
                          : (isCompleted
                              ? maroon.withOpacity(0.1)
                              : Colors.grey[50]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isJustPaid
                          ? "Just Paid"
                          : (isCompleted ? "Paid" : "Pending"),
                      style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isJustPaid
                              ? Colors.green[700]
                              : (isCompleted ? maroon : Colors.grey[600])),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getOrdinal(int n) {
    if (n >= 11 && n <= 13) return "th";
    switch (n % 10) {
      case 1:
        return "st";
      case 2:
        return "nd";
      case 3:
        return "rd";
      default:
        return "th";
    }
  }
}
