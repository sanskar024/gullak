import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/store_name_controller.dart';

class JewellerySchemesScreen extends StatefulWidget {
  const JewellerySchemesScreen({super.key});

  @override
  State<JewellerySchemesScreen> createState() => _JewellerySchemesScreenState();
}

class _JewellerySchemesScreenState extends State<JewellerySchemesScreen> {
  final storeNameController = Get.put(StoreNameController());
  // Brand Colors
  final Color _maroonColor = const Color(0xFF832729);
  final Color _goldColor = const Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light grey background for contrast
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Golden Harvest Plans',
          style: GoogleFonts.libreBaskerville(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _maroonColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('Help', style: TextStyle(color: _maroonColor)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: _maroonColor,
                  borderRadius: BorderRadius.circular(12),
                  image: const DecorationImage(
                    image: NetworkImage(
                        'https://www.transparenttextures.com/patterns/cubes.png'), // Subtle texture pattern if available, or just color
                    fit: BoxFit.cover,
                    opacity: 0.1,
                  )),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    radius: 25,
                    child: Text('SJ',
                        style: GoogleFonts.libreBaskerville(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome, Sarah',
                          style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text('Gold Rate: \$72.45/g',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.white70)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _goldColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('+ Enroll New',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _maroonColor)),
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Dashboard Grid
            Row(
              children: [
                Expanded(
                    child: _buildInfoCard(
                        'Total Savings', '\$12,450', Icons.savings_outlined)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildInfoCard(
                        'Gold Accumulated', '14.2 g', Icons.scale_outlined)),
              ],
            ),

            const SizedBox(height: 24),
            Text('Your Active Plans',
                style: GoogleFonts.libreBaskerville(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 16),

            // Active Plan Card
            Obx(() => _buildPlanCard(
                '${storeNameController.storeName.value} Golden Harvest',
                'Monthly Installment: \$2,000',
                'Matures on: Dec 2025',
                0.6,
                '6/10 Months Paid')),
            const SizedBox(height: 16),
            _buildPlanCard('Swarnanidhi Scheme', 'Monthly Installment: \$5,000',
                'Matures on: Oct 2025', 0.8, '8/10 Months Paid'),

            const SizedBox(height: 30),

            // Transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions',
                    style: GoogleFonts.libreBaskerville(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                Text('View All',
                    style: GoogleFonts.inter(
                        fontSize: 14,
                        color: _maroonColor,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!)),
              child: Column(
                children: [
                  _buildTransactionItem(
                      'Installment Payment', 'Today, 10:30 AM', '\$2,000'),
                  const Divider(),
                  _buildTransactionItem(
                      'Installment Payment', 'Aug 1, 11:00 AM', '\$2,000'),
                  const Divider(),
                  _buildTransactionItem(
                      'New Account Opening', 'July 15, 09:00 AM', 'Success'),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _maroonColor, size: 28),
          const SizedBox(height: 12),
          Text(title,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
        ],
      ),
    );
  }

  Widget _buildPlanCard(String title, String subtitle1, String subtitle2,
      double progress, String progressText) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: _maroonColor, width: 4)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Active • Gold Plan',
                      style:
                          GoogleFonts.inter(fontSize: 12, color: Colors.green)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: _goldColor.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.stars, color: _goldColor),
              )
            ],
          ),
          const SizedBox(height: 16),
          Text(subtitle1,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.black87)),
          Text(subtitle2,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600])),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(_maroonColor),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(progressText,
                  style:
                      GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
              Text('${(progress * 100).toInt()}%',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _maroonColor)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                  foregroundColor: _maroonColor,
                  side: BorderSide(color: _maroonColor)),
              child: const Text('Pay Installment'),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTransactionItem(String title, String subtitle, String trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8)),
            child:
                const Icon(Icons.receipt_long, size: 20, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          Text(trailing,
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
        ],
      ),
    );
  }
}
