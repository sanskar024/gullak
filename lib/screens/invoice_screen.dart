import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';


class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice'),
        actions: [
          // Download Button
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              await _downloadInvoice(context);
            },
            tooltip: 'Download PDF',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Invoice Ready',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Click the download icon to save PDF'),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () async {
                await _downloadInvoice(context);
              },
              icon: const Icon(Icons.download),
              label: const Text('Download Invoice PDF'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadInvoice(BuildContext context) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Generate PDF
      final pdfBytes = await _generatePdf();

// Close loading
      Navigator.of(context).pop();

// Direct save/print instead of share
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        //name: 'invoice_INV-2024-001234.pdf', // optional: gives filename
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();

    // Define colors
    final slateGray800 = PdfColor.fromHex('#1e293b');
    final slateGray700 = PdfColor.fromHex('#334155');
    final slateGray300 = PdfColor.fromHex('#cbd5e1');
    final gray50 = PdfColor.fromHex('#f9fafb');
    final gray100 = PdfColor.fromHex('#f3f4f6');
    final gray200 = PdfColor.fromHex('#e5e7eb');
    final gray600 = PdfColor.fromHex('#4b5563');
    final gray700 = PdfColor.fromHex('#374151');
    final gray900 = PdfColor.fromHex('#111827');
    final green100 = PdfColor.fromHex('#dcfce7');
    final green700 = PdfColor.fromHex('#15803d');

    // Sample invoice data (replace with your actual data)
    final invoiceData = {
      'invoiceNumber': 'INV-2024-001234',
      'date': '2024-10-01',
      'orderId': 'ORD-789456',
      'deliveryDate': '2024-10-02',
      'deliveryTime': '10:00 AM - 12:00 PM',
      'paymentMethod': 'UPI',
      'paymentStatus': 'Paid',
      'customerName': 'Sarah Johnson',
      'customerPhone': '+91 98765 43210',
      'customerEmail': 'sarah.johnson@email.com',
      'customerAddress':
      'Apartment 4B, Green Valley Residency, MG Road, Bengaluru - 560001',
      'items': [
        {
          'name': 'Fresh Chicken Breast (500g)',
          'quantity': 2,
          'unitPrice': 180.0,
          'total': 360.0
        },
        {
          'name': 'Free Range Eggs (12 pcs)',
          'quantity': 1,
          'unitPrice': 120.0,
          'total': 120.0
        },
        {
          'name': 'Mutton Curry Cut (250g)',
          'quantity': 1,
          'unitPrice': 280.0,
          'total': 280.0
        },
        {
          'name': 'Fresh Fish Fillet (300g)',
          'quantity': 1,
          'unitPrice': 200.0,
          'total': 200.0
        },
        {
          'name': 'Country Eggs (6 pcs)',
          'quantity': 2,
          'unitPrice': 80.0,
          'total': 160.0
        },
      ],
      'subtotal': 1120.0,
      'deliveryCharges': 40.0,
      'discount': 60.0,
      'gstPercent': 5.0,
      'gstAmount': 58.0,
      'finalTotal': 1158.0,
    };


    final imageData = await rootBundle.load('assets/icons/cluck.jpeg'); // your JPEG path
    final image = pw.MemoryImage(Uint8List.view(imageData.buffer));
    final phoneBytes = await rootBundle.load('assets/icons/phone.png');
    final phoneImage = pw.MemoryImage(Uint8List.view(phoneBytes.buffer));
    final emailBytes = await rootBundle.load('assets/icons/email.png');
    final emailImage = pw.MemoryImage(Uint8List.view(emailBytes.buffer));
    final clockBytes = await rootBundle.load('assets/icons/clock.png');
    final clockImage = pw.MemoryImage(Uint8List.view(clockBytes.buffer));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => [
          // Header Section
          pw.Container(
            color: slateGray800,
            padding: const pw.EdgeInsets.all(32),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      width: 56,
                      height: 56,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(28),
                      ),
                      child: pw.Center(
                        child: pw.Image(
                          image,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 16),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Cluck & Egg',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Fresh - Natural - Delivered',
                          style: pw.TextStyle(fontSize: 12, color: slateGray300),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'INVOICE',
                      style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '#${invoiceData['invoiceNumber']}',
                      style: pw.TextStyle(fontSize: 12, color: slateGray300),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Company Info Bar
          pw.Container(
            color: slateGray700,
            padding: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Cluck & Egg Fresh Foods Pvt. Ltd.',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Image(phoneImage, width: 12, height: 12), // phone icon
                        pw.SizedBox(width: 5),
                        pw.Text(
                          '+91 80 2345 6789',
                          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                        ),
                      ],
                    ),
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Image(emailImage, width: 12, height: 12), // phone icon
                        pw.SizedBox(width: 5),
                        pw.Text(
                          'orders@cluckandegg.com',
                          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                        ),
                      ],
                    ),


                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Row(
                      children: [
                        pw.Text('Invoice Date: ',
                            style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                        pw.Text(invoiceData['date'] as String,
                            style: pw.TextStyle(fontSize: 10, color: slateGray300)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      children: [
                        pw.Text('Order ID: ',
                            style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.white)),
                        pw.Text(invoiceData['orderId'] as String,
                            style: pw.TextStyle(fontSize: 10, color: slateGray300)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Customer & Delivery Details
          pw.Container(
            padding: const pw.EdgeInsets.all(32),
            decoration: pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: gray200, width: 1)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Customer Details',
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: gray900)),
                      pw.SizedBox(height: 16),
                      _buildDetailRow('Name:', invoiceData['customerName'] as String,
                          gray600, gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow('Phone:', invoiceData['customerPhone'] as String,
                          gray600, gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow('Email:', invoiceData['customerEmail'] as String,
                          gray600, gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow('Address:',
                          invoiceData['customerAddress'] as String, gray600, gray900),
                    ],
                  ),
                ),
                pw.SizedBox(width: 32),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Delivery Information',
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: gray900)),
                      pw.SizedBox(height: 16),
                      _buildSimpleRow('Delivery Date:',
                          invoiceData['deliveryDate'] as String, gray600, gray900),
                      pw.SizedBox(height: 8),
                      _buildSimpleRow('Time Slot:',
                          invoiceData['deliveryTime'] as String, gray600, gray900),
                      pw.SizedBox(height: 8),
                      _buildSimpleRow('Payment Method:',
                          invoiceData['paymentMethod'] as String, gray600, gray900),
                      pw.SizedBox(height: 8),
                      pw.Row(
                        children: [
                          pw.Text('Payment Status:',
                              style: pw.TextStyle(fontSize: 10, color: gray600)),
                          pw.SizedBox(width: 8),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: pw.BoxDecoration(
                              color: green100,
                              borderRadius: pw.BorderRadius.circular(4),
                            ),
                            child: pw.Text(
                              invoiceData['paymentStatus'] as String,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: green700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Order Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Order Summary',
                    style: pw.TextStyle(
                        fontSize: 12, fontWeight: pw.FontWeight.bold, color: gray900)),
                pw.SizedBox(height: 24),

                // Items Table
                pw.Table(
                  border: pw.TableBorder(
                    bottom: pw.BorderSide(color: gray200, width: 2),
                    horizontalInside: pw.BorderSide(color: gray100, width: 1),
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(3),
                    1: const pw.FixedColumnWidth(60),
                    2: const pw.FixedColumnWidth(80),
                    3: const pw.FixedColumnWidth(80),
                  },
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                            bottom: pw.BorderSide(color: gray200, width: 2)),
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12),
                          child: pw.Text('Item Description',
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray700)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12),
                          child: pw.Text('Qty',
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray700)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12),
                          child: pw.Text('Unit Price',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray700)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 12),
                          child: pw.Text('Amount',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray700)),
                        ),
                      ],
                    ),
                    ...(invoiceData['items'] as List).map((item) => pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 16),
                          child: pw.Text(item['name'],
                              style: pw.TextStyle(fontSize: 10, color: gray900)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 16),
                          child: pw.Text('${item['quantity']}',
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(fontSize: 10, color: gray700)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 16),
                          child: pw.Text('${item['unitPrice'].toInt()}',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(fontSize: 10, color: gray700)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 16),
                          child: pw.Text('${item['total'].toInt()}',
                              textAlign: pw.TextAlign.right,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray900)),
                        ),
                      ],
                    )),
                  ],
                ),

                pw.SizedBox(height: 32),

                // Totals Section
                pw.Align(
                 alignment: pw.Alignment.centerLeft,
                  child: pw.Container(
                   // width: 250,
                    child: pw.Column(
                      children: [
                        _buildTotalRow('Subtotal:',
                            '${(invoiceData['subtotal'] as double).toInt()}',
                            gray600, gray900, false),
                        pw.SizedBox(height: 8),
                        _buildTotalRow('Delivery Charges:',
                            '${(invoiceData['deliveryCharges'] as double).toInt()}',
                            gray600, gray900, false),
                        pw.SizedBox(height: 8),
                        _buildTotalRow('Discount Applied:',
                            '-${(invoiceData['discount'] as double).toInt()}',
                            gray600, slateGray700, false),
                        pw.SizedBox(height: 8),
                        _buildTotalRow(
                            'GST (${(invoiceData['gstPercent'] as double).toInt()}%):',
                            '${(invoiceData['gstAmount'] as double).toInt()}',
                            gray600,
                            gray900,
                            false),
                        pw.SizedBox(height: 16),
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border(
                                top: pw.BorderSide(color: gray200, width: 1)),
                          ),
                          padding: const pw.EdgeInsets.only(top: 16),
                          child: _buildTotalRow('Final Total:',
                              '${(invoiceData['finalTotal'] as double).toInt()}',
                              gray900, slateGray700, true),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer Information
          pw.Container(
            color: gray50,
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Customer Support',
                              style: pw.TextStyle(
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray900)),
                          pw.SizedBox(height: 12),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Image(phoneImage, width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                '+91 80 2345 6789',
                                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Image(emailImage, width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                'orders@cluckandegg.com',
                                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Image(clockImage, width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                'Mon-Sun: 6:00 AM - 10:00 PM',
                                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                              ),
                            ],
                          ),

                        ],
                      ),
                    ),
                    pw.SizedBox(width: 32),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Terms & Policies',
                              style: pw.TextStyle(
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold,
                                  color: gray900)),
                          pw.SizedBox(height: 12),
                          pw.Text('- Quality guarantee on all fresh products',
                              style: pw.TextStyle(fontSize: 10, color: gray600)),
                          pw.SizedBox(height: 4),
                          pw.Text('- Fresh delivery within specified time slots',
                              style: pw.TextStyle(fontSize: 10, color: gray600)),
                          pw.SizedBox(height: 4),
                          pw.Text('-  Temperature controlled transportation',
                              style: pw.TextStyle(fontSize: 10, color: gray600)),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 32),

                // Thank You Message
                pw.Container(
                  padding: const pw.EdgeInsets.all(24),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(4),
                    border: pw.Border.all(color: gray200),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children:
                          [
                            pw.Text('Thank you for ordering with Cluck & Egg! ',
                                style: pw.TextStyle(
                                    fontSize: 11,
                                    fontWeight: pw.FontWeight.bold,
                                    color: slateGray700)),
                            pw.Image(
                              image,
                              height: 30,
                              width: 30
                            ),
                          ]
                      ),


                      pw.SizedBox(height: 4),

                      pw.Text('Fresh quality delivered to your doorstep',
                          style: pw.TextStyle(fontSize: 10, color: gray600)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Final Footer
          pw.Container(
            color: slateGray800,
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              children: [
                pw.Text('Farm Fresh - Naturally Raised - Ethically Sourced',
                    style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white)),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text('www.cluckandegg.com',
                        style: pw.TextStyle(fontSize: 10, color: slateGray300)),
                    pw.SizedBox(width: 24),
                    pw.Text('Download our app',
                        style: pw.TextStyle(fontSize: 10, color: slateGray300)),
                    pw.SizedBox(width: 24),
                    pw.Text('@CluckAndEggFresh',
                        style: pw.TextStyle(fontSize: 10, color: slateGray300)),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Text('This is a digitally generated invoice.',
                    style: pw.TextStyle(
                        fontSize: 9, color: PdfColor.fromHex('#94a3b8'))),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildDetailRow(
      String label, String value, PdfColor labelColor, PdfColor valueColor) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 70,
          child: pw.Text(label, style: pw.TextStyle(fontSize: 10, color: labelColor)),
        ),
        pw.Expanded(
          child: pw.Text(value, style: pw.TextStyle(fontSize: 10, color: valueColor)),
        ),
      ],
    );
  }

  pw.Widget _buildSimpleRow(
      String label, String value, PdfColor labelColor, PdfColor valueColor) {
    return pw.Row(
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 10, color: labelColor)),
        pw.SizedBox(width: 8),
        pw.Text(value, style: pw.TextStyle(fontSize: 10, color: valueColor)),
      ],
    );
  }

  pw.Widget _buildTotalRow(String label, String value, PdfColor labelColor,
      PdfColor valueColor, bool isBold) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.start,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: isBold ? 11 : 10,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: labelColor)),
        pw.Spacer(),
        pw.Text(value,
            style: pw.TextStyle(
                fontSize: isBold ? 11 : 10,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: valueColor)),
      ],
    );
  }
}
