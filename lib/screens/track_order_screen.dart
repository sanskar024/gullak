import 'dart:core';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';
import 'expandable_item_card2.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class TrackOrderScreen extends StatefulWidget
{

  final Map<String, dynamic> order;

  const TrackOrderScreen({Key? key,required this.order}) : super(key: key);
  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  bool isSelected = true;

  int getStepFromStatus(String? orderStatus, String? subStatus) {
    if (orderStatus == null) return 0;
    if (orderStatus == 'Delivery' && subStatus == 'Delivery Assigned') return 1;
    if (orderStatus == 'Delivery' && subStatus == 'Out for Delivery') return 2;
    if (orderStatus == 'Delivery' && subStatus == 'Delivered') return 3;
    return 0;
  }

  final List<String> statuses = [
    "Order Confirmed",
    "Delivery Assigned",
    "Out for Delivery",
    "Delivered"
  ];

  int currentstep = 0;



  String formatted="";
  int statusStage = 0;


  @override
  Widget build(BuildContext context) {


    final orderStatus = widget.order['order_status'];
    final subStatus = widget.order['subStatus'];

    if (orderStatus == null) {
      statusStage = 0;
    } else if (orderStatus == 'Delivery' &&
        (subStatus == 'Delivery Assigned')) {
      statusStage = 1;
    }
    else if (orderStatus == 'Delivery' &&
        (subStatus == 'Out for Delivery')) {
      statusStage = 2;
    }
    else if (orderStatus == 'Delivery' &&
        (subStatus == 'Delivered')) {
      statusStage = 2;
    }










    String currentDateTimeString = widget.order['updated_at'];

    // Step 1: Parse the string to DateTime
    DateTime dateTime = DateTime.parse(currentDateTimeString);

    // Step 2: Format the DateTime
    formatted = DateFormat("dd MMM, hh:mm a").format(dateTime);

    var height = MediaQuery
        .of(context)
        .size
        .height;
    var width = MediaQuery
        .of(context)
        .size
        .width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title:  Text('Track order', textAlign: TextAlign.left, style: TextStyle(
            color: Color.fromRGBO(25, 25, 25, 1),
            fontFamily: 'Inter',
            fontSize: height*0.025,
            letterSpacing: 0,
            fontWeight: FontWeight.normal,
            height: 1
        ),),
        actionsPadding: EdgeInsets.only(right: 8),

      /*  actions: [
          IconButton(

            icon: Icon(Icons.download),
            onPressed: () async {
              await _downloadInvoice(context);
            },
          ),
        ],*/
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(),
           // _buildOrderIdCard(height,width,context),
            _buildProducts(height,width,context),
            //Divider(),
           // _buildInstructions(height,width,context),
            //Divider(),
           // _buildNeedHelp(height,width,context,Colors.green),
          //  Divider(),
           orderTrackingForStream(height, width, widget.order['id'], currentstep),
          //  _buildOrderTracking(height,width,context),
            Divider(),
            _buildOrderDetails(height,width,context),
            Divider(),
            _buildBillSummary(height,width,context),
          //  _buildPaymentMethod(height,width,context),
           // Divider(),
            //_buildDownloadInvoice(height,width,context),
            //_buildNeedHelp(height,width,context,Color.fromRGBO(113, 73, 225, 1)),
            //Divider(),
          //  _buildTopPicksForYou(height, width, context),
            SizedBox(height: height*0.01,),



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
    final random = Random().nextInt(9999); // 0–9999 random code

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
    String paymentstatus =
    paymenetmethod == "UPI" ? "Paid" : "Not Paid";

// Customer details
    String customername =
    (order['address']?['name'] ?? '').toString();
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
    double subtotal = double.tryParse(order['products_price']?.toString() ?? '0') ?? 0.0;
    double othercharges = double.tryParse(order['other_charges']?.toString() ?? '0') ?? 0.0;
    double totalamount = double.tryParse(order['total_price']?.toString() ?? '0') ?? 0.0;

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
      'deliveryTime':  deliverytime,
      'paymentMethod': paymenetmethod,
      'paymentStatus': paymentstatus,
      'customerName':  customername,
      'customerPhone': phone,
      'customerEmail': email,
      'customerAddress':
         customerAddress,
      'items': items,
      'subtotal': subtotal,
      'otherCharges': othercharges,
      'finalTotal': totalamount,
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
                        _buildTotalRow('Other Charges:',
                            '${(invoiceData['otherCharges'] as double).toInt()}',
                            gray600, gray900, false),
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

  Widget  _buildOrderIdCard(height,width,context)
  {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12,15,8,10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order ID: ${widget.order['id'] ?? " "}', textAlign: TextAlign.left, style: TextStyle(
              color: Color.fromRGBO(52, 64, 84, 1),
              fontFamily: 'Inter',
              fontSize: height*0.016,
              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.normal,
              height: 1
          ),),
          SizedBox(height: height*0.01,),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SvgPicture.asset("assets/images/vehicle.svg",color:Color.fromRGBO(200, 3, 51, 1),),
              SizedBox(width: width*0.02,),
              Text('Estimated delivery: May 16, 2022', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(200, 3, 51, 1),
                  fontFamily: 'Inter',
                  fontSize: height*0.016,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),)
            ],
          ),
          SizedBox(height: height*0.025,),
          Divider()
        ],
      ),
    );
  }
  Widget  _buildProducts(height,width,context)
  {
    var size=height*0.07;
    final products = List<Map<String, dynamic>>.from(widget.order['productDetails']);
    return  ExpandableItemCard2(products:products, order: widget.order,);
  }
  Widget _buildOrderTracking(height,width,context,currentStep)
  {

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(
        children: List.generate(statuses.length, (index) {
          final bool isCompleted = index < currentStep;
          final bool isCurrent = index == currentStep - 1;

          return Container(

            color:
            isCurrent ? Color.fromRGBO(13, 118, 0, 0.13) :
            Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isCompleted ? AppColors.primaryGreen : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 2,
                          color: isCompleted
                              ? AppColors.primaryGreen
                              : Color.fromRGBO(109, 109, 109, 1),
                        ),
                      ),
                      child: isCompleted
                          ? Icon(Icons.check, color: Colors.white, size: 16)
                          : SizedBox.shrink(),
                    ),
                    if (index != statuses.length - 1)
                      Container(
                        width: 3,
                        height: height * 0.06,
                        color: index < currentStep
                            ? Color.fromRGBO(13, 118, 0, 1)
                            : Color.fromRGBO(109, 109, 109, 1),
                      ),
                  ],
                ),
                SizedBox(width: width*0.04),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 0),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4,0,0),
                      child: (index != 1)
                          ? Text(
                        statuses[index],
                        style: TextStyle(
                          fontSize: height * 0.018,
                          fontWeight: FontWeight.w500,
                          color: isCompleted
                              ? Colors.black
                              : Color.fromRGBO(109, 109, 109, 1),
                        ),
                      )
                          : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statuses[index],
                            style: TextStyle(
                              fontSize: height * 0.018,
                              fontWeight: FontWeight.w500,
                              color: isCompleted
                                  ? Colors.black
                                  : Color.fromRGBO(109, 109, 109, 1),
                            ),
                          ),
                          SizedBox(height: height * 0.005),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget   _buildInstructions(height,width,context)
  {
    return Container(
      height: height*0.06,
      width: width,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text('Add delivery instruction', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(76, 76, 76, 1),
                  fontFamily: 'Inter',
                  fontSize: 14,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),

              SizedBox(width: width*0.05,),
              Container(
                width: 1,
                height: 240,
                color: Colors.grey,
              ),
              SizedBox(width: width*0.05,),
              Text('Cancel Order', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(76, 76, 76, 1),
                  fontFamily: 'Inter',
                  fontSize: 14,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),
              SizedBox(width: width*0.05,),
              Container(
                width: 1,
                height: 240,
                color: Colors.grey,
              ),
              SizedBox(width: width*0.05,),
              Text('Buy Again', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(76, 76, 76, 1),
                  fontFamily: 'Inter',
                  fontSize: 14,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),
              SizedBox(width: width*0.05,),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderDetails(height,width,context)
  {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12,16,8,8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Details', textAlign: TextAlign.left, style: TextStyle(
              color: Color.fromRGBO(22, 22, 22, 1),
              fontFamily: 'Inter',
              fontSize: height*0.02,
              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.w800,
              height: 1
          ),),
          SizedBox(height: height*0.03,),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Order ID', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(102, 102, 102, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                SizedBox(width: width*0.22,),
                Text(widget.order['id']??"", textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(51, 51, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
              ],
            ),
          ),
          Container(
              width: width*0.8,
              child: Divider(
                thickness: 0.5,
              )
          ),
          SizedBox(height: height*0.02,),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Order Placed', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(102, 102, 102, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                SizedBox(width: width*0.13,),
                Text(formatted, textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(51, 51, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),

              ],
            ),
          ),
          Container(
              width: width*0.8,
              child: Divider(thickness: 0.5,)
          ),
          SizedBox(height: height*0.02,),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Arrived at', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(102, 102, 102, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                SizedBox(width: width*0.18,),
                Text('Order Confirmed', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(51, 51, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),

              ],
            ),
          ),
          Container(
              width: width*0.8,
              child: Divider(thickness: 0.5,)
          ),
          SizedBox(height: height*0.02,),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery address', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(102, 102, 102, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.017,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                SizedBox(width: width*0.07,),
                Text( formatAddress(widget.order['address']), textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(51, 51, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.016,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1.2
                ),),

              ],
            ),
          ),

        ],
      ),
    );
  }
  Widget _buildBillSummary(height,width,context)
  {
    var dashWidth=7.0;
    var dashHeight=1.0;
    var gap=4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12,16,8,8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill Summary', textAlign: TextAlign.left, style: TextStyle(
              color: Color.fromRGBO(22, 22, 22, 1),
              fontFamily: 'Inter',
              fontSize: height*0.02,
              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.w800,
              height: 1
          ),),
          SizedBox(height: height*0.03,),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text('Price '
                  '(${(widget.order['order_details_count'])}'
                  ' items )', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontFamily: 'Inter',
                  fontSize: height*0.016,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    /*Text('₹1599',
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.5),
                        fontSize: height*0.016,

                        decoration: TextDecoration.lineThrough,
                      ),
                    ),*/
                    SizedBox(width: width*0.02,),
                    Text('₹${widget.order['products_price'] ?? ' '}',
                      style: TextStyle(
                          fontSize: height*0.016,
                          fontWeight: FontWeight.bold
                      ),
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
                Text('-₹300', textAlign: TextAlign.left, style: TextStyle(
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
          SizedBox(height: height*0.01,),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Other Charges',
                style: TextStyle(
                //    decoration: TextDecoration.underline,
                    fontSize: height*0.016,
                    height: 1
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Text('₹${widget.order['other_charges']??''}', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.016,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.bold,
                    height: 1
                ),),
              ),
            ],
          ),
          SizedBox(height: height*0.01,),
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
                    Text('-40₹', textAlign: TextAlign.left, style: TextStyle(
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
          SizedBox(height: height*0.02,),
          Container(
            width: width*0.91,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boxCount = (constraints.maxWidth / (dashWidth + gap)).floor();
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
            padding: const EdgeInsets.fromLTRB(0,12,13,0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('TOTAL AMOUNT', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(13, 13, 13, 1),
                    fontFamily: 'Inter',
                    fontSize: height*0.02,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                Spacer(),
                Text('₹${widget.order['total_price']}',
                  style: TextStyle(
                      fontSize: height*0.023,
                      fontWeight: FontWeight.bold
                  ),
                ),


              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,

            children: [
              Text('Incl. all taxes ad charges', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(102, 102, 102, 1),
                  fontFamily: 'Inter',
                  fontSize: height*0.013,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),),
              Spacer(),
              /*Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Container(
                  color : Color.fromRGBO(228, 237, 226, 1),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Saved ₹12,000', textAlign: TextAlign.center, style: TextStyle(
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
          SizedBox(height: height*0.02,),
          Divider()
        ],
      ),
    );
  }
  Widget  _buildPaymentMethod(height,width,context)
  {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10,10,0,0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment Method', textAlign: TextAlign.left, style: TextStyle(
              color: Color.fromRGBO(22, 22, 22, 1),
              fontFamily: 'Inter',
              fontSize: height*0.02,
              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.w800,
              height: 1
          ),),
          SizedBox(height: height*0.025,),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                  height: height*0.06,
                  width: width*0.12,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: Colors.grey,  // You can change this to any color you want
                      width: 0.5,          // Thin border
                    ),
                  ),
                  child: Image.asset("assets/images/money 2.png")
              ),
              SizedBox(width: width*0.06,),
              Text('Pay on Delivery(Cash/UPI)', textAlign: TextAlign.left, style: TextStyle(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontFamily: 'Inter',
                  fontSize: 14,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.normal,
                  height: 1
              ),)
            ],
          ),
          SizedBox(height: height*0.02,),
          Divider()
        ],
      ),
    );
  }
  Widget  _buildNeedHelp(height,width,context,color)
  {
    return   Padding(
      padding: const EdgeInsets.fromLTRB(12,15,12,15),
      child: Container(
        decoration: BoxDecoration(

        ),
        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children:[
            Text('Need help?', textAlign: TextAlign.left, style: TextStyle(
                color: Color.fromRGBO(51, 51, 51, 1),
                fontFamily: 'Inter',
                fontSize: height*0.019,
                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                fontWeight: FontWeight.bold,
                height: 1
            ),),
            SizedBox(width : width*0.04),
            Column(
              children: [
                Text('Contact Us', textAlign: TextAlign.left, style: TextStyle(
                    color: color,
                    fontFamily: 'Inter',
                    fontSize: height*0.019,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                Container(
                  width: width*0.2,
                  height: 2,
                  color:color,
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
  Widget _buildTopPicksForYou(height, width, context)
  {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8,10,8,15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Picks For You', textAlign: TextAlign.left, style: TextStyle(
              color: Color.fromRGBO(51, 51, 51, 1),
              // fontFamily: 'semibold',
              fontSize: height*0.02,
              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.w800,
              height: 1.1428571428571428
          ),),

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
                            height: height*0.18,
                            width: width*0.36,
                            child: Image.asset("assets/images/iron_table.png")
                        ),
                        SizedBox(height: height*0.01,),
                        Text('Travel Steamer Iron for Clothe...', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        SizedBox(height: height*0.004,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('₹189',
                              style: TextStyle(
                                fontSize: height*0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(width: width*0.02,),
                            Text('₹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height*0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),

                          ],
                        ),
                        SizedBox(height: height*0.003,),
                        Text('- 10% Off', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(200, 3, 51, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.012,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star_border,color: Colors.orange,size: height*0.02,),
                            SizedBox(width: width*0.013,),
                            Text('4,764', textAlign: TextAlign.left, style: TextStyle(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                //    fontFamily: 'regular',
                                fontSize: height*0.011,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                        SizedBox(height: height*0.006,),
                        Text('50+ bought in past month', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(102, 102, 102, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),)

                      ],
                    ),
                  ),
                ),
                SizedBox(width: width*0.013,),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: height*0.18,
                            width: width*0.36,
                            child: Image.asset("assets/images/iron_table.png")
                        ),
                        SizedBox(height: height*0.01,),
                        Text('Travel Steamer Iron for Clothe...', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        SizedBox(height: height*0.004,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('₹189',
                              style: TextStyle(
                                fontSize: height*0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(width: width*0.02,),
                            Text('₹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height*0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),

                          ],
                        ),
                        SizedBox(height: height*0.003,),
                        Text('- 10% Off', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(200, 3, 51, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.012,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star_border,color: Colors.orange,size: height*0.02,),
                            SizedBox(width: width*0.013,),
                            Text('4,764', textAlign: TextAlign.left, style: TextStyle(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                //    fontFamily: 'regular',
                                fontSize: height*0.011,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                        SizedBox(height: height*0.006,),
                        Text('50+ bought in past month', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(102, 102, 102, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),)

                      ],
                    ),
                  ),
                ),
                SizedBox(width: width*0.013,),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: height*0.18,
                            width: width*0.36,
                            child: Image.asset("assets/images/iron_table.png")
                        ),
                        SizedBox(height: height*0.01,),
                        Text('Travel Steamer Iron for Clothe...', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(25, 25, 25, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        SizedBox(height: height*0.004,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('₹189',
                              style: TextStyle(
                                fontSize: height*0.016,
                                //    fontFamily: 'regular'
                              ),
                            ),
                            SizedBox(width: width*0.02,),
                            Text('₹199',
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.5),
                                fontSize: height*0.016,
                                //fontFamily: 'regular',
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),

                          ],
                        ),
                        SizedBox(height: height*0.003,),
                        Text('- 10% Off', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(200, 3, 51, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.012,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star,color: Colors.orange,size: height*0.02,),
                            Icon(Icons.star_border,color: Colors.orange,size: height*0.02,),
                            SizedBox(width: width*0.013,),
                            Text('4,764', textAlign: TextAlign.left, style: TextStyle(
                                color: Color.fromRGBO(102, 102, 102, 1),
                                //    fontFamily: 'regular',
                                fontSize: height*0.011,
                                letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1
                            ),)
                          ],
                        ),
                        SizedBox(height: height*0.006,),
                        Text('50+ bought in past month', textAlign: TextAlign.left, style: TextStyle(
                            color: Color.fromRGBO(102, 102, 102, 1),
                            // fontFamily: 'regular',
                            fontSize: height*0.011,
                            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1
                        ),)

                      ],
                    ),
                  ),
                ),
                SizedBox(width: width*0.013,),

              ],
            ),
          )
        ],
      ),
    );
  }
 Widget  _buildDownloadInvoice(height,width,context)
 {
   return Padding(
     padding: const EdgeInsets.fromLTRB(10,15,0,0),
     child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Text('Download Invoice', textAlign: TextAlign.left, style: TextStyle(
             color: Color.fromRGBO(22, 22, 22, 1),
             fontFamily: 'Inter',
             fontSize: height*0.02,
             letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
             fontWeight: FontWeight.w800,
             height: 1
         ),),
        Padding(
          padding: const EdgeInsets.fromLTRB(0,20,20,20),
          child: Container(
            height: height*0.07,
            width: width,
            decoration: BoxDecoration(
              borderRadius : BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              color : Color.fromRGBO(245, 245, 245, 1),
              border : Border.all(
                color: Color.fromRGBO(232, 232, 232, 1),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('Download Invoice', textAlign: TextAlign.left, style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 14,
                      letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.normal,
                      height: 1
                  ),),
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

    // Newline after basic address
    parts.add('\n');

    if ((address['city'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['city']);
    }
    if ((address['state'] ?? '').toString().trim().isNotEmpty) {
      parts.add(address['state']);
    }

    parts.add('India');

    return parts.join(', ');
  }
  Widget orderTrackingForStream(double height, double width, String orderId, int currentStep) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('p_orders')
          .doc(orderId) // listen to order by ID directly
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Center(child: CircularProgressIndicator());
        }

        final orderData = snapshot.data!.data() as Map<String, dynamic>;

        final orderStatus = orderData['order_status'];
        final subStatus = orderData['subStatus'];

        var currentStep = getStepFromStatus(orderStatus, subStatus);
        currentStep += 1;

        return _buildOrderTracking(height, width, context, currentStep);
      },
    );
  }

}