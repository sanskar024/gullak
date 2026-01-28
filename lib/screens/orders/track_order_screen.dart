import 'dart:core';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/screens/orders/expandable_item_card2.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class TrackOrderScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const TrackOrderScreen({Key? key, required this.order}) : super(key: key);
  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  bool isSelected = true;

  int getStepFromStatus(String? orderStatus, String? subStatus) {
    if (orderStatus == null) return 0;
    if (orderStatus == 'delivery' && subStatus == 'Delivery Assigned') return 1;
    if (orderStatus == 'delivery' && subStatus == 'Out for Delivery') return 2;
    if (orderStatus == 'delivery' && subStatus == 'Delivered') return 3;
    return 0;
  }

  final List<String> statuses = [
    "Order Confirmed",
    "Delivery Assigned",
    "Out for Delivery",
    "Delivered"
  ];

  int currentstep = 0;

  String formatted = "";
  int statusStage = 0;

  @override
  Widget build(BuildContext context) {
    final orderStatus = widget.order['order_status'];
    final subStatus = widget.order['subStatus'];

    if (orderStatus == null) {
      statusStage = 0;
    } else if (orderStatus == 'delivery' &&
        (subStatus == 'Delivery Assigned')) {
      statusStage = 1;
    } else if (orderStatus == 'delivery' && (subStatus == 'Out for Delivery')) {
      statusStage = 2;
    } else if (orderStatus == 'delivery' && (subStatus == 'Delivered')) {
      statusStage = 2;
    }

    String currentDateTimeString = widget.order['updated_at'];

    // Step 1: Parse the string to DateTime
    DateTime dateTime = DateTime.parse(currentDateTimeString);

    // Step 2: Format the DateTime
    formatted = DateFormat("dd MMM, hh:mm a").format(dateTime);

    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 234, 238, 242),
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Track order',
          textAlign: TextAlign.left,
          style: TextStyle(
              color: Color.fromRGBO(25, 25, 25, 1),
              fontFamily: 'Inter',
              fontSize: height * 0.025,
              letterSpacing: 0,
              fontWeight: FontWeight.normal,
              height: 1),
        ),
        actionsPadding: EdgeInsets.only(right: 8),
        actions: [
          IconButton(
            icon: Icon(Icons.download),
            onPressed: () async {
              await _downloadInvoice(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10,
            ),
            // _buildOrderIdCard(height,width,context),
            // _buildProducts(height,width,context),
            //Divider(),
            // _buildInstructions(height,width,context),
            //Divider(),
            // _buildNeedHelp(height,width,context,Colors.green),
            //  Divider(),
            orderTrackingForStream(
                height, width, widget.order['id'], currentstep),
            //  _buildOrderTracking(height,width,context),

            _buildOrderDetails2(height, width, context),

            _buildBillSummary2(height, width, context),
            //  _buildPaymentMethod(height,width,context),
            // Divider(),
            //_buildDownloadInvoice(height,width,context),
            //_buildNeedHelp(height,width,context,Color.fromRGBO(113, 73, 225, 1)),
            //Divider(),
            //  _buildTopPicksForYou(height, width, context),
            SizedBox(
              height: height * 0.01,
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
        SnackBar(content: Text('Cannot Download Now')),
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
    final now = DateTime.now();
    var order = widget.order ?? {};
    final random = Random().nextInt(9999); // 0â€“9999 random code

// Invoice number
    String datePart =
        "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
    String milliPart = now.millisecondsSinceEpoch.toString();
    String lastFive1 = milliPart.substring(milliPart.length - 5);

    String invoice = "INV-$datePart-$lastFive1";
// Current date
    String date =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

// Order ID (last 5 chars)
    String rawId = (order['id'] ?? '').toString();
    String lastFive2 =
        rawId.length > 5 ? rawId.substring(rawId.length - 5) : rawId;
    String orderId = "ORD-$lastFive2";

// Delivery details
    String deliverydate = (order['delivery_date'] ?? '').toString();
    String deliverytime = (order['delivery_time'] ?? '').toString();

// Payment details
    String paymenetmethod =
        (order['payment_type'] ?? '').toString() == "Pay Online"
            ? "UPI"
            : "Cash On Delivery";
    String paymentstatus = paymenetmethod == "UPI" ? "Paid" : "Not Paid";

// Customer details
    String customername = (order['address']?['name'] ?? '').toString();
    String email = (order['address']?['email'] ?? '').toString();
    String phone = (order['address']?['phone'] ?? '').toString();

// Address construction
    var address = order['address'] ?? {};
    List<String> parts = [];

// House
    if ((address['house'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['house'].toString());
    }
// Landmark
    if ((address['landmark'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['landmark'].toString());
    }
// Street
    if ((address['street'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['street'].toString());
    }

// City + State
    String cityState = '';
    if ((address['city'] ?? '').toString().trim().isNotEmpty) {
      cityState += address['city'].toString();
    }
    if ((address['state'] ?? '').toString().trim().isNotEmpty) {
      if (cityState.isNotEmpty) cityState += ', ';
      cityState += address['state'].toString();
    }
    if (cityState.isNotEmpty) {
      parts.add(cityState);
    }

// Pincode
    if ((address['pincode'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['pincode'].toString());
    }

// Final joined address
    String customerAddress = parts.join(', ');

//
    double subtotal =
        double.tryParse(order['products_price']?.toString() ?? '0') ?? 0.0;
    double othercharges =
        double.tryParse(order['other_charges']?.toString() ?? '0') ?? 0.0;
    double totalamount =
        double.tryParse(order['total_price']?.toString() ?? '0') ?? 0.0;

// ---- Firestore Items ----
    Future<List<Map<String, dynamic>>> fetchOrderItems(String orderId) async {
      final itemsSnapshot = await FirebaseFirestore.instance
          .collection('p_order_items')
          .where('order_id', isEqualTo: orderId)
          .get();

      List<Map<String, dynamic>> items = itemsSnapshot.docs.map((doc) {
        final data = doc.data();

        int quantity = int.tryParse((data['quantity'] ?? 0).toString()) ?? 0;
        double subtotal =
            double.tryParse((data['subtotal'] ?? 0).toString()) ?? 0.0;

        // Calculate unitPrice safely
        double unitPrice = quantity > 0 ? subtotal / quantity : 0.0;

        return {
          'name': (data['name'] ?? '').toString(),
          'quantity': quantity,
          'unitPrice': unitPrice,
          'total': subtotal,
        };
      }).toList();

      return items;
    }

// Usage
    List<Map<String, dynamic>> items = await fetchOrderItems(rawId);

    final invoiceData = {
      'invoiceNumber': invoice,
      'date': date,
      'orderId': orderId,
      'deliveryDate': deliverydate,
      'deliveryTime': deliverytime,
      'paymentMethod': paymenetmethod,
      'paymentStatus': paymentstatus,
      'customerName': customername,
      'customerPhone': phone,
      'customerEmail': email,
      'customerAddress': customerAddress,
      'items': items,
      'subtotal': subtotal,
      'otherCharges': othercharges,
      'finalTotal': totalamount,
    };

    final imageData =
        await rootBundle.load('assets/icons/cluck.jpeg'); // your JPEG path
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
                          style:
                              pw.TextStyle(fontSize: 12, color: slateGray300),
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
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
                        pw.Image(phoneImage,
                            width: 12, height: 12), // phone icon
                        pw.SizedBox(width: 5),
                        pw.Text(
                          '+91 80 2345 6789',
                          style: pw.TextStyle(
                              fontSize: 10, color: PdfColors.grey600),
                        ),
                      ],
                    ),
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Image(emailImage,
                            width: 12, height: 12), // phone icon
                        pw.SizedBox(width: 5),
                        pw.Text(
                          'orders@cluckandegg.com',
                          style: pw.TextStyle(
                              fontSize: 10, color: PdfColors.grey600),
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
                            style: pw.TextStyle(
                                fontSize: 10, color: slateGray300)),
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
                            style: pw.TextStyle(
                                fontSize: 10, color: slateGray300)),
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
              border:
                  pw.Border(bottom: pw.BorderSide(color: gray200, width: 1)),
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
                      _buildDetailRow(
                          'Name:',
                          invoiceData['customerName'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow(
                          'Phone:',
                          invoiceData['customerPhone'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow(
                          'Email:',
                          invoiceData['customerEmail'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      _buildDetailRow(
                          'Address:',
                          invoiceData['customerAddress'] as String,
                          gray600,
                          gray900),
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
                      _buildSimpleRow(
                          'Delivery Date:',
                          invoiceData['deliveryDate'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      _buildSimpleRow(
                          'Time Slot:',
                          invoiceData['deliveryTime'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      _buildSimpleRow(
                          'Payment Method:',
                          invoiceData['paymentMethod'] as String,
                          gray600,
                          gray900),
                      pw.SizedBox(height: 8),
                      pw.Row(
                        children: [
                          pw.Text('Payment Status:',
                              style:
                                  pw.TextStyle(fontSize: 10, color: gray600)),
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
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: gray900)),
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
                              padding:
                                  const pw.EdgeInsets.symmetric(vertical: 16),
                              child: pw.Text(item['name'],
                                  style: pw.TextStyle(
                                      fontSize: 10, color: gray900)),
                            ),
                            pw.Padding(
                              padding:
                                  const pw.EdgeInsets.symmetric(vertical: 16),
                              child: pw.Text('${item['quantity']}',
                                  textAlign: pw.TextAlign.center,
                                  style: pw.TextStyle(
                                      fontSize: 10, color: gray700)),
                            ),
                            pw.Padding(
                              padding:
                                  const pw.EdgeInsets.symmetric(vertical: 16),
                              child: pw.Text('${item['unitPrice'].toInt()}',
                                  textAlign: pw.TextAlign.right,
                                  style: pw.TextStyle(
                                      fontSize: 10, color: gray700)),
                            ),
                            pw.Padding(
                              padding:
                                  const pw.EdgeInsets.symmetric(vertical: 16),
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
                        _buildTotalRow(
                            'Subtotal:',
                            '${(invoiceData['subtotal'] as double).toInt()}',
                            gray600,
                            gray900,
                            false),
                        pw.SizedBox(height: 8),
                        _buildTotalRow(
                            'Other Charges:',
                            '${(invoiceData['otherCharges'] as double).toInt()}',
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
                          child: _buildTotalRow(
                              'Final Total:',
                              '${(invoiceData['finalTotal'] as double).toInt()}',
                              gray900,
                              slateGray700,
                              true),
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
                              pw.Image(phoneImage,
                                  width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                '+91 80 2345 6789',
                                style: pw.TextStyle(
                                    fontSize: 10, color: PdfColors.grey600),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Image(emailImage,
                                  width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                'orders@cluckandegg.com',
                                style: pw.TextStyle(
                                    fontSize: 10, color: PdfColors.grey600),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Image(clockImage,
                                  width: 12, height: 12), // phone icon
                              pw.SizedBox(width: 5),
                              pw.Text(
                                'Mon-Sun: 6:00 AM - 10:00 PM',
                                style: pw.TextStyle(
                                    fontSize: 10, color: PdfColors.grey600),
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
                              style:
                                  pw.TextStyle(fontSize: 10, color: gray600)),
                          pw.SizedBox(height: 4),
                          pw.Text(
                              '- Fresh delivery within specified time slots',
                              style:
                                  pw.TextStyle(fontSize: 10, color: gray600)),
                          pw.SizedBox(height: 4),
                          pw.Text('-  Temperature controlled transportation',
                              style:
                                  pw.TextStyle(fontSize: 10, color: gray600)),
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
                          children: [
                            pw.Text('Thank you for ordering with Cluck & Egg! ',
                                style: pw.TextStyle(
                                    fontSize: 11,
                                    fontWeight: pw.FontWeight.bold,
                                    color: slateGray700)),
                            pw.Image(image, height: 30, width: 30),
                          ]),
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
          child: pw.Text(label,
              style: pw.TextStyle(fontSize: 10, color: labelColor)),
        ),
        pw.Expanded(
          child: pw.Text(value,
              style: pw.TextStyle(fontSize: 10, color: valueColor)),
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

  Widget _buildOrderIdCard(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 15, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order ID: ${widget.order['id'] ?? " "}',
            textAlign: TextAlign.left,
            style: TextStyle(
                color: Color.fromRGBO(52, 64, 84, 1),
                fontFamily: 'Inter',
                fontSize: height * 0.016,
                letterSpacing:
                    0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.normal,
                height: 1),
          ),
          SizedBox(
            height: height * 0.01,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SvgPicture.asset(
                "assets/images/vehicle.svg",
                color: Color.fromRGBO(200, 3, 51, 1),
              ),
              SizedBox(
                width: width * 0.02,
              ),
              Text(
                'Estimated delivery: May 16, 2022',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(200, 3, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: height * 0.016,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              )
            ],
          ),
          SizedBox(
            height: height * 0.025,
          ),
          Divider()
        ],
      ),
    );
  }

  Widget _buildProducts(height, width, context) {
    var size = height * 0.07;
    final products =
        List<Map<String, dynamic>>.from(widget.order['productDetails']);
    return ExpandableItemCard2(
      products: products,
      order: widget.order,
    );
  }

  Widget _buildStepRow({
    required bool isCancelled,
    required double height,
    required double width,
    required String label,
    required bool isCompleted,
    required bool isLast,
    required int index, // 1-based
    required int currentStep, // 1-based
    required int totalSteps,
    required Color activeColor,
    required Color inactiveColor,
    required Color containerColor,
  }) {
    return Container(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? activeColor : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: isCompleted ? activeColor : inactiveColor,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : const SizedBox.shrink(),
              ),
              if (!isLast)
                Container(
                  width: 3,
                  height: height * 0.06,
                  color: index < currentStep ? activeColor : inactiveColor,
                ),
            ],
          ),
          SizedBox(width: width * 0.04),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 0, 0),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: height * 0.018,
                  fontWeight: FontWeight.w500,
                  color: isCompleted ? Colors.black : inactiveColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTracking(height, width, context, currentStep,
      {bool isCancelled = false}) {
    final List<String> normalStatuses = [
      "Order Confirmed",
      "Delivery Assigned",
      "Out for Delivery",
      "Delivered",
    ];

    final List<String> cancelledStatuses = [
      "Order Confirmed",
      "Order Cancelled",
    ];

    final labels = isCancelled ? cancelledStatuses : normalStatuses;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(
        children: List.generate(labels.length, (index) {
          final stepIndex = index;
          final bool isCompleted = stepIndex < currentStep;
          final bool isDone = stepIndex <= currentStep;
          final bool isCurrent = stepIndex == currentStep;
          final Color activeColor =
              isCancelled && labels[index] == 'Order Cancelled'
                  ? Colors.red
                  : AppColors.primaryGreen;
          const Color inactiveColor = Color.fromRGBO(109, 109, 109, 1);

          final Color containerColor =
              isCancelled && labels[index] == 'Order Cancelled'
                  ? Colors.red.shade100
                  : Colors.green.shade100;
          return _buildStepRow2(
            containerColor: containerColor,
            isCancelled: isCancelled,
            height: height,
            width: width,
            label: labels[index],
            isCompleted: isCompleted,
            isLast: index == labels.length - 1,
            index: stepIndex, // use 1-based step index
            currentStep: currentStep,
            totalSteps: labels.length,
            activeColor: activeColor,
            inactiveColor: inactiveColor,
          );
          // Container(
          //   color: color,
          //   child: Row(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Column(
          //         children: [
          //           Container(
          //             width: 24,
          //             height: 24,
          //             decoration: BoxDecoration(
          //               color:
          //                   isCompleted ? AppColors.primaryGreen : Colors.white,
          //               shape: BoxShape.circle,
          //               border: Border.all(
          //                 width: 2,
          //                 color: isCompleted
          //                     ? AppColors.primaryGreen
          //                     : Color.fromRGBO(109, 109, 109, 1),
          //               ),
          //             ),
          //             child: isCompleted
          //                 ? Icon(Icons.check, color: Colors.white, size: 16)
          //                 : SizedBox.shrink(),
          //           ),
          //           if (index != labels.length - 1)
          //             Container(
          //               width: 3,
          //               height: height * 0.06,
          //               color: index < currentStep
          //                   ? Color.fromRGBO(13, 118, 0, 1)
          //                   : Color.fromRGBO(109, 109, 109, 1),
          //             ),
          //         ],
          //       ),
          //       SizedBox(width: width * 0.04),
          //       Expanded(
          //         child: Padding(
          //           padding: const EdgeInsets.only(left: 0),
          //           child: Padding(
          //             padding: const EdgeInsets.fromLTRB(8, 4, 0, 0),
          //             child: (index != 1)
          //                 ? Text(
          //                     labels[index],
          //                     style: TextStyle(
          //                       fontSize: height * 0.018,
          //                       fontWeight: FontWeight.w500,
          //                       color: isCompleted
          //                           ? Colors.black
          //                           : Color.fromRGBO(109, 109, 109, 1),
          //                     ),
          //                   )
          //                 : Column(
          //                     crossAxisAlignment: CrossAxisAlignment.start,
          //                     children: [
          //                       Text(
          //                         labels[index],
          //                         style: TextStyle(
          //                           fontSize: height * 0.018,
          //                           fontWeight: FontWeight.w500,
          //                           color: isCompleted
          //                               ? Colors.black
          //                               : Color.fromRGBO(109, 109, 109, 1),
          //                         ),
          //                       ),
          //                       SizedBox(height: height * 0.005),
          //                     ],
          //                   ),
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // );
        }),
      ),
    );
  }

  Widget _buildStepRow2({
    required Color containerColor,
    required bool isCancelled,
    required double height,
    required double width,
    required String label,
    required bool isCompleted,
    required bool isLast,
    required int index,
    required int currentStep,
    required int totalSteps,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final Color lineColor = index < currentStep ? activeColor : inactiveColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // bullet + line
        Column(
          children: [
            // Circle
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isCompleted ? activeColor : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: isCompleted ? activeColor : inactiveColor,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : const SizedBox.shrink(),
            ),

            // Line (touching circle)
            if (!isLast)
              Container(
                width: 2,
                height: height * 0.045, // controls spacing between steps
                margin: const EdgeInsets.only(
                    top: 0), // â† pulls line up into circle
                color: index < currentStep ? activeColor : inactiveColor,
              ),
          ],
        ),

        SizedBox(width: width * 0.035), // â†“ slightly less horizontal gap
        // label
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2), // â†“ smaller top padding
            child: Text(
              label,
              style: TextStyle(
                fontSize: height * 0.016, // â†“ slightly smaller font
                fontWeight: FontWeight.w500,
                color: isCompleted ? const Color(0xFF222222) : inactiveColor,
                height: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstructions(height, width, context) {
    return Container(
      height: height * 0.06,
      width: width,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Add delivery instruction',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(76, 76, 76, 1),
                    fontFamily: 'Inter',
                    fontSize: 14,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              SizedBox(
                width: width * 0.05,
              ),
              Container(
                width: 1,
                height: 240,
                color: Colors.grey,
              ),
              SizedBox(
                width: width * 0.05,
              ),
              Text(
                'Cancel Order',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(76, 76, 76, 1),
                    fontFamily: 'Inter',
                    fontSize: 14,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              SizedBox(
                width: width * 0.05,
              ),
              Container(
                width: 1,
                height: 240,
                color: Colors.grey,
              ),
              SizedBox(
                width: width * 0.05,
              ),
              Text(
                'Buy Again',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(76, 76, 76, 1),
                    fontFamily: 'Inter',
                    fontSize: 14,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              SizedBox(
                width: width * 0.05,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getDayWithSuffix(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  Widget _buildOrderDetails2(
      double height, double width, BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('p_orders')
          .doc(widget.order['id'])
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final orderData = snapshot.data!.data() as Map<String, dynamic>;
        final deliveryDates = orderData['delivery_dates'] ?? [];

        String deliveryText = 'No delivery info';
        for (var d in deliveryDates) {
          if (d['delivery_date'] != null && d['delivery_time'] != null) {
            final deliveryDate =
                DateTime.fromMillisecondsSinceEpoch(d['delivery_date']);
            final dayWithSuffix = getDayWithSuffix(deliveryDate.day);
            final month = DateFormat('MMM').format(deliveryDate);

            final deliveryTimeRaw = d['delivery_time'];
            final timeParts = deliveryTimeRaw.split(':');
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            final formattedTime =
                DateFormat('h:mm a').format(DateTime(0, 0, 0, hour, minute));

            deliveryText = '$dayWithSuffix $month, $formattedTime';
            break;
          }
        }

        const Color subtitleColor = Color(0xFF666666); // grey
        const Color valueColor = Color(0xFF333333); // black-ish

        return SizedBox(
          width: double.infinity,
          child: Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Order Details',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.ibmPlexSans(
                      color: const Color(0xFF161616),
                      fontSize: height * 0.023,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  SizedBox(height: height * 0.025),

                  // Order ID
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order ID',
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: subtitleColor,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w400,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.order['id'] ?? "",
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: Colors.black,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w500,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: height * 0.005),

                  // Order Placed at
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order Placed at',
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: subtitleColor,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w400,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatted,
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: Colors.black,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w500,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status',
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: subtitleColor,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w400,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          orderData["order_status"] ?? '',
                          textAlign: TextAlign.left,
                          style: GoogleFonts.ibmPlexSans(
                            color: Colors.black,
                            fontSize: height * 0.015,
                            fontWeight: FontWeight.w500,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.005),

                  // Delivery Address
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Delivery Address',
                      textAlign: TextAlign.left,
                      style: GoogleFonts.ibmPlexSans(
                        color: subtitleColor,
                        fontSize: height * 0.015,
                        fontWeight: FontWeight.w400,
                        height: 1,
                      ),
                    ),
                  ),
                  SizedBox(
                    child: Text(
                      "${formatAddress(widget.order['address'])}",
                      style: GoogleFonts.ibmPlexSans(
                          color: Colors.black, fontWeight: FontWeight.w500),
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBillSummary(height, width, context) {
    var dashWidth = 7.0;
    var dashHeight = 1.0;
    var gap = 4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bill Summary',
            textAlign: TextAlign.left,
            style: TextStyle(
                color: Color.fromRGBO(22, 22, 22, 1),
                fontFamily: 'Inter',
                fontSize: height * 0.02,
                letterSpacing:
                    0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.w800,
                height: 1),
          ),
          SizedBox(
            height: height * 0.03,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Price '
                '(${(widget.order['order_details_count'])}'
                ' items )',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: height * 0.016,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    /*Text('â‚¹1599',
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.5),
                        fontSize: height*0.016,

                        decoration: TextDecoration.lineThrough,
                      ),
                    ),*/
                    SizedBox(
                      width: width * 0.02,
                    ),
                    Text(
                      'â‚¹${widget.order['products_price'] ?? ' '}',
                      style: TextStyle(
                          fontSize: height * 0.016,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          /*  SizedBox(height: height*0.01,),
          Padding(
            padding: const EdgeInsets.only(right: 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Discount', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.016,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                Spacer(),
                Text('-â‚¹300', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.016,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.bold,
                    height: 1
                ),),

              ],
            ),
          ),*/
          SizedBox(
            height: height * 0.01,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Other Charges',
                style: TextStyle(
                    //    decoration: TextDecoration.underline,
                    fontSize: height * 0.016,
                    height: 1),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Text(
                  'â‚¹${widget.order['other_charges'] ?? ''}',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: height * 0.016,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.bold,
                      height: 1),
                ),
              ),
            ],
          ),
          SizedBox(
            height: height * 0.01,
          ),
          /*  Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Shipping fee',
                style: TextStyle(
                    decoration: TextDecoration.underline,
                    fontSize: height*0.016,
                    height: 1.6
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Row(
                  children: [
                    Text('-40â‚¹', textAlign: TextAlign.left, style: TextStyle(
                        color: Color.fromRGBO(25, 25, 25, 1),
                        fontFamily: 'Inter',
                        fontSize: height*0.016,
                        letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                        height: 1
                    ),),
                    SizedBox(width: width*0.02,),
                    Text('Free', textAlign: TextAlign.left, style: TextStyle(
                        color: Color.fromRGBO(3, 153, 5, 1),
                        fontFamily: 'Inter',
                        fontSize: 14,
                        letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1
                    ),)
                  ],
                ),
              ),
            ],
          ),*/
          SizedBox(
            height: height * 0.02,
          ),
          Container(
            width: width * 0.91,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boxCount =
                    (constraints.maxWidth / (dashWidth + gap)).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(boxCount, (_) {
                    return Container(
                      width: dashWidth,
                      height: dashHeight,
                      color: Colors.grey,
                    );
                  }),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 13, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'TOTAL AMOUNT',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(13, 13, 13, 1),
                      fontFamily: 'Inter',
                      fontSize: height * 0.02,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1),
                ),
                Spacer(),
                Text(
                  'â‚¹${widget.order['total_price']}',
                  style: TextStyle(
                      fontSize: height * 0.023, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Incl. all taxes ad charges',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(102, 102, 102, 1),
                    fontFamily: 'Inter',
                    fontSize: height * 0.013,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              Spacer(),
              /*Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Container(
                  color : Color.fromRGBO(228, 237, 226, 1),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Saved â‚¹12,000', textAlign: TextAlign.center, style: TextStyle(
                        color: Color.fromRGBO(76, 175, 80, 1),
                        fontFamily: 'Inter',
                        fontSize: height*0.015,
                        letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1
                    ),),
                  ),
                ),
              )*/
            ],
          ),
          SizedBox(
            height: height * 0.02,
          ),
          Divider()
        ],
      ),
    );
  }

  Widget _buildBillSummary2(double height, double width, BuildContext context) {
    const Color subtitleColor = Color(0xFF666666);
    const Color valueColor = Color(0xFF222222);

    var dashWidth = 7.0;
    var dashHeight = 1.0;
    var gap = 4.0;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Bill Summary',
              textAlign: TextAlign.left,
              style: GoogleFonts.ibmPlexSans(
                color: const Color(0xFF161616),
                fontSize: height * 0.02,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
            SizedBox(height: height * 0.03),

            // Price row
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Price (${(widget.order['order_details_count'])} items)',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.ibmPlexSans(
                    color: subtitleColor,
                    fontSize: height * 0.016,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 13),
                  child: Text(
                    'â‚¹${widget.order['products_price'] ?? ''}',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.ibmPlexSans(
                      color: valueColor,
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: height * 0.01),

            // Other charges
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Other Charges',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.ibmPlexSans(
                    color: subtitleColor,
                    fontSize: height * 0.016,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 13),
                  child: Text(
                    'â‚¹${widget.order['other_charges'] ?? ''}',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.ibmPlexSans(
                      color: valueColor,
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: height * 0.02),

            // Dashed divider
            SizedBox(
              width: width * 0.91,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final boxCount =
                      (constraints.maxWidth / (dashWidth + gap)).floor();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(boxCount, (_) {
                      return Container(
                        width: dashWidth,
                        height: dashHeight,
                        color: Colors.grey,
                      );
                    }),
                  );
                },
              ),
            ),

            // Total amount
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 13, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Bill',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.ibmPlexSans(
                          color: valueColor,
                          fontSize: height * 0.02,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                      Text(
                        'Incl. all taxes and charges',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.ibmPlexSans(
                          color: subtitleColor,
                          fontSize: height * 0.013,
                          fontWeight: FontWeight.w400,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'â‚¹${widget.order['total_price']}',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.ibmPlexSans(
                      color: valueColor,
                      fontSize: height * 0.023,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),

            // Incl. taxes

            SizedBox(height: height * 0.005),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            textAlign: TextAlign.left,
            style: TextStyle(
                color: Color.fromRGBO(22, 22, 22, 1),
                fontFamily: 'Inter',
                fontSize: height * 0.02,
                letterSpacing:
                    0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.w800,
                height: 1),
          ),
          SizedBox(
            height: height * 0.025,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                  height: height * 0.06,
                  width: width * 0.12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: Colors
                          .grey, // You can change this to any color you want
                      width: 0.5, // Thin border
                    ),
                  ),
                  child: Image.asset("assets/images/money 2.png")),
              SizedBox(
                width: width * 0.06,
              ),
              Text(
                'Pay on Delivery(Cash/UPI)',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: 14,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              )
            ],
          ),
          SizedBox(
            height: height * 0.02,
          ),
          Divider()
        ],
      ),
    );
  }

  Widget _buildNeedHelp(height, width, context, color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 15, 12, 15),
      child: Container(
        decoration: BoxDecoration(),
        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Need help?',
              textAlign: TextAlign.left,
              style: TextStyle(
                  color: Color.fromRGBO(51, 51, 51, 1),
                  fontFamily: 'Inter',
                  fontSize: height * 0.019,
                  letterSpacing:
                      0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.bold,
                  height: 1),
            ),
            SizedBox(width: width * 0.04),
            Column(
              children: [
                Text(
                  'Contact Us',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: color,
                      fontFamily: 'Inter',
                      fontSize: height * 0.019,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1),
                ),
                Container(
                  width: width * 0.2,
                  height: 2,
                  color: color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPicksForYou(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Picks For You',
            textAlign: TextAlign.left,
            style: TextStyle(
                color: Color.fromRGBO(51, 51, 51, 1),
                // fontFamily: 'semibold',
                fontSize: height * 0.02,
                letterSpacing:
                    0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.w800,
                height: 1.1428571428571428),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: height * 0.18,
                            width: width * 0.36,
                            child: Image.asset("assets/images/iron_table.png")),
                        SizedBox(
                          height: height * 0.01,
                        ),
                        Text(
                          'Travel Steamer Iron for Clothe...',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(25, 25, 25, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        SizedBox(
                          height: height * 0.004,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'â‚¹189',
                              style: TextStyle(
                                fontSize: height * 0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(
                              width: width * 0.02,
                            ),
                            Text(
                              'â‚¹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height * 0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: height * 0.003,
                        ),
                        Text(
                          '- 10% Off',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(200, 3, 51, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.012,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star_border,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            SizedBox(
                              width: width * 0.013,
                            ),
                            Text(
                              '4,764',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                  color: Color.fromRGBO(102, 102, 102, 1),
                                  //    fontFamily: 'regular',
                                  fontSize: height * 0.011,
                                  letterSpacing:
                                      0 /*percentages not used in flutter. defaulting to zero*/,
                                  fontWeight: FontWeight.normal,
                                  height: 1),
                            )
                          ],
                        ),
                        SizedBox(
                          height: height * 0.006,
                        ),
                        Text(
                          '50+ bought in past month',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(102, 102, 102, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: width * 0.013,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: height * 0.18,
                            width: width * 0.36,
                            child: Image.asset("assets/images/iron_table.png")),
                        SizedBox(
                          height: height * 0.01,
                        ),
                        Text(
                          'Travel Steamer Iron for Clothe...',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(25, 25, 25, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        SizedBox(
                          height: height * 0.004,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'â‚¹189',
                              style: TextStyle(
                                fontSize: height * 0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(
                              width: width * 0.02,
                            ),
                            Text(
                              'â‚¹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height * 0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: height * 0.003,
                        ),
                        Text(
                          '- 10% Off',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(200, 3, 51, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.012,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star_border,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            SizedBox(
                              width: width * 0.013,
                            ),
                            Text(
                              '4,764',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                  color: Color.fromRGBO(102, 102, 102, 1),
                                  //    fontFamily: 'regular',
                                  fontSize: height * 0.011,
                                  letterSpacing:
                                      0 /*percentages not used in flutter. defaulting to zero*/,
                                  fontWeight: FontWeight.normal,
                                  height: 1),
                            )
                          ],
                        ),
                        SizedBox(
                          height: height * 0.006,
                        ),
                        Text(
                          '50+ bought in past month',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(102, 102, 102, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: width * 0.013,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: height * 0.18,
                            width: width * 0.36,
                            child: Image.asset("assets/images/iron_table.png")),
                        SizedBox(
                          height: height * 0.01,
                        ),
                        Text(
                          'Travel Steamer Iron for Clothe...',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(25, 25, 25, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        SizedBox(
                          height: height * 0.004,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'â‚¹189',
                              style: TextStyle(
                                fontSize: height * 0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(
                              width: width * 0.02,
                            ),
                            Text(
                              'â‚¹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height * 0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: height * 0.003,
                        ),
                        Text(
                          '- 10% Off',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(200, 3, 51, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.012,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            Icon(
                              Icons.star_border,
                              color: Colors.orange,
                              size: height * 0.02,
                            ),
                            SizedBox(
                              width: width * 0.013,
                            ),
                            Text(
                              '4,764',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                  color: Color.fromRGBO(102, 102, 102, 1),
                                  //    fontFamily: 'regular',
                                  fontSize: height * 0.011,
                                  letterSpacing:
                                      0 /*percentages not used in flutter. defaulting to zero*/,
                                  fontWeight: FontWeight.normal,
                                  height: 1),
                            )
                          ],
                        ),
                        SizedBox(
                          height: height * 0.006,
                        ),
                        Text(
                          '50+ bought in past month',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              color: Color.fromRGBO(102, 102, 102, 1),
                              // fontFamily: 'regular',
                              fontSize: height * 0.011,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: width * 0.013,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDownloadInvoice(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 15, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Download Invoice',
            textAlign: TextAlign.left,
            style: TextStyle(
                color: Color.fromRGBO(22, 22, 22, 1),
                fontFamily: 'Inter',
                fontSize: height * 0.02,
                letterSpacing:
                    0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.w800,
                height: 1),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
            child: Container(
              height: height * 0.07,
              width: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                color: Color.fromRGBO(245, 245, 245, 1),
                border: Border.all(
                  color: Color.fromRGBO(232, 232, 232, 1),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Download Invoice',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'Inter',
                          fontSize: 14,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                    Spacer(),
                    Image.asset("assets/images/download.png")
                  ],
                ),
              ),
            ),
          ),
          Divider()
        ],
      ),
    );
  }

  String formatAddress(Map<String, dynamic> address) {
    List<String> parts = [];

    if ((address['house'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['house']);
    }
    if ((address['street'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['street']);
    }
    if ((address['landmark'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['landmark']);
    }

    if ((address['city'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['city']);
    }
    if ((address['state'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['state']);
    }

    parts.add('India');

    return parts.join(', ');
  }

  Widget orderTrackingForStream(
      double height, double width, String orderId, int currentStep) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('p_order_items')
          .where('order_id', isEqualTo: orderId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = snapshot.data!.docs;
        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("No items found for this order."),
          );
        }

        // Fetch order document to get delivery_dates
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('p_orders')
              .doc(orderId)
              .get(),
          builder: (context, orderSnapshot) {
            List<Map<String, dynamic>> deliveryDates = [];

            if (orderSnapshot.hasData && orderSnapshot.data!.exists) {
              final orderData =
                  orderSnapshot.data!.data() as Map<String, dynamic>?;
              if (orderData != null && orderData['delivery_dates'] != null) {
                deliveryDates = List<Map<String, dynamic>>.from(
                  orderData['delivery_dates']
                      .map((item) => Map<String, dynamic>.from(item)),
                );
              }
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index].data() as Map<String, dynamic>;
                final docId = items[index].id;

                final productId = item['product_id'] ?? '';
                final productName = item['name'] ?? 'Unnamed Product';
                final orderStatus = item['order_item_status'];
                final subStatus = item['order_item_substatus'];
                final price = item['subtotal']?.toString() ?? '--';
                final bool isCancelled = orderStatus == 'cancelled';
                final int step = isCancelled
                    ? 4
                    : getStepFromStatus(orderStatus, subStatus) + 1;

                // Try both document ID and 'id' field
                final orderItemId = item['id'] ?? docId;
                // final int step = getStepFromStatus(orderStatus, subStatus) + 1;

                // Debug print
                print('Order Item ID: $orderItemId');
                print(
                    'Available delivery dates: ${deliveryDates.map((d) => d['order_item_id']).toList()}');

                // Find matching delivery date for this order item
                String arrivingText = 'Arriving soon';
                final matchingDelivery = deliveryDates.firstWhere(
                  (delivery) => delivery['order_item_id'] == orderItemId,
                  orElse: () => {},
                );

                // âœ… UPDATED LOGIC
                if (matchingDelivery.isNotEmpty &&
                    matchingDelivery['delivery_date'] != null &&
                    (matchingDelivery['delivery_time_start'] != null ||
                        matchingDelivery['delivery_time_end'] != null)) {
                  arrivingText = formatDeliveryDateRange(
                    matchingDelivery['delivery_date'],
                    matchingDelivery['delivery_time_start'],
                    matchingDelivery['delivery_time_end'],
                  );
                }

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: Container(
                      decoration: ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            width: 1,
                            color: Color.fromARGB(255, 255, 255, 255),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        childrenPadding: const EdgeInsets.only(
                            bottom: 12, left: 8, right: 8),
                        trailing: Transform.rotate(
                          angle: 1.57,
                          child: const Icon(Icons.chevron_right_rounded,
                              color: Color(0xFF666666)),
                        ),
                        title: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product image
                            FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('T_products')
                                  .doc(productId)
                                  .get(),
                              builder: (context, productSnapshot) {
                                String imageUrl = "https://placehold.co/70x70";
                                if (productSnapshot.hasData &&
                                    productSnapshot.data!.exists) {
                                  final productData = productSnapshot.data!
                                      .data() as Map<String, dynamic>?;
                                  if (productData != null &&
                                      productData['img'] != null &&
                                      productData['img']
                                          .toString()
                                          .isNotEmpty) {
                                    imageUrl = productData['img'];
                                  }
                                }

                                return Container(
                                  width: 70,
                                  height: 70,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: ShapeDecoration(
                                    image: DecorationImage(
                                      image: NetworkImage(imageUrl),
                                      fit: BoxFit.contain,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 12),

                            // Product details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    productName,
                                    style: GoogleFonts.ibmPlexSans(
                                      color: Color.fromARGB(255, 45, 45, 45),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (arrivingText == 'Arriving soon')
                                        ? arrivingText
                                        : 'Delivery on $arrivingText',
                                    style: const TextStyle(
                                      color: Color(0xFF0B9061),
                                      fontSize: 14,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (price == '0') ? 'Free' : 'â‚¹$price',
                                    style: GoogleFonts.ibmPlexSans(
                                      color: Color(0xFF191919),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Expanded timeline
                        children: [
                          _buildOrderTracking(height, width, context, step,
                              isCancelled: isCancelled),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// âœ… Helper: formats date + start-end time
  String formatDeliveryDateRange(int deliveryDate, String? start, String? end) {
    final date = DateTime.fromMillisecondsSinceEpoch(deliveryDate);
    final dayWithSuffix = getDayWithSuffix(date.day);
    final month = DateFormat('MMM').format(date);

    String formatTime(String? t) {
      if (t == null || t.isEmpty) return '';
      final parts = t.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return DateFormat('h:mm a').format(DateTime(0, 0, 0, hour, minute));
    }

    final startFormatted = formatTime(start);
    final endFormatted = formatTime(end);

    String timeRange = '';
    if (startFormatted.isNotEmpty && endFormatted.isNotEmpty) {
      timeRange = '$startFormatted - $endFormatted';
    } else if (startFormatted.isNotEmpty) {
      timeRange = startFormatted;
    }

    return '$dayWithSuffix $month, $timeRange';
  }

// Helper function to format delivery date
  String formatDeliveryDate(dynamic deliveryDate, String deliveryTime) {
    try {
      // Convert milliseconds to DateTime
      DateTime date = DateTime.fromMillisecondsSinceEpoch(deliveryDate as int);

      // Format date as "18th Oct"
      String day = date.day.toString();
      String suffix = getDaySuffix(date.day);
      String month = DateFormat('MMM').format(date);

      // Format time as "8:00AM"
      String formattedTime = deliveryTime;
      if (deliveryTime.contains(':')) {
        final timeParts = deliveryTime.split(':');
        int hour = int.parse(timeParts[0]);
        String minute = timeParts[1];
        String period = hour >= 12 ? 'PM' : 'AM';
        if (hour > 12) hour -= 12;
        if (hour == 0) hour = 12;
        formattedTime = '$hour:$minute$period';
      }

      return '$day$suffix $month $formattedTime';
    } catch (e) {
      return 'Arriving soon';
    }
  }

// Helper function to get day suffix (st, nd, rd, th)
  String getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
