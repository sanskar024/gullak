import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/main.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/screens/orders/track_order_screen.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/myorders_controller.dart';
import 'package:HSCustomerDemo/screens/orders/expandable_item_card2.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';
import 'package:ionicons/ionicons.dart';

class MyOrdersScreen extends StatefulWidget {
  final bool isComingFromSubscribe;

  const MyOrdersScreen({
    super.key,
    required this.isComingFromSubscribe,
  });

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final myorderscontroller = Get.put<MyOrdersController>(MyOrdersController());
  final appcontroller = Get.find<AppScreenController>();
  String formatted = "";

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    myorderscontroller.fetchOrdersWithProductDetails();

    return PopScope(
      canPop: false, // blocks the back button
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (widget.isComingFromSubscribe)
            Get.back();
          else
            appcontroller.selectedMenu.value = 0;
        }
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 234, 238, 242),
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            'My Orders',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          // bottom: PreferredSize(

          //   preferredSize: const Size.fromHeight(1.0), // height of the divider
          //   child: Divider(
          //     color: Colors.black.withOpacity(0.2),
          //     thickness: 0.7,
          //   ),
          // ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0), // height of the divider
            child: Divider(
              color: Colors.black.withOpacity(0.2),
              thickness: 0.7,
            ),
          ),
        ),
        body: Obx(
          () => (myorderscontroller.myorderslist.isEmpty)
              ? Center(
                  child: Container(
                      color: Colors.white,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: height * 0.2,
                              ),
                              SvgPicture.asset(
                                  "assets/images/emptymyorders.svg"),
                              SizedBox(
                                height: height * 0.03,
                              ),
                              Text(
                                "Oops! You didn't place any order yet",
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF090A0A),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(
                                height: height * 0.01,
                              ),
                              Text(
                                "Order Placed Will Show Up Here",
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF090A0A),
                                  fontSize: 14,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: InkWell(
                                  onTap: () {
                                    appcontroller.selectedMenu.value = 0;
                                  },
                                  child: Container(
                                    width: width - 40,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 0, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      borderRadius: BorderRadius.circular(
                                          8), // Rounded corners
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Discover Products",
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ],
                      )),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //  Divider(thickness: 0.5,),

                      /* _buildSearchAndFilter(height,width,context),*/
                      _buildOrders(height, width, context),
                      //  _buildListOfDeliveryItems(height,width,context),

                      //  _buildItem(height,width,context,"Arriving Tomorrow",
                      //    Color.fromRGBO(13, 118, 0, 1)),

                      //_buildplus20(height,width,context),
                      //_buildItem(height,width,context,"Cancelled on 12 Mar, 2025",Color.fromRGBO(237, 0, 0, 1)),
                      //_buildItem(height,width,context,"Order not placed", Color.fromRGBO(253, 131, 25, 1)),

                      //_buildDeliveryItem2(height,width,context),
                      //_buildDeliveryItem(height,width,context),
                      SizedBox(
                        height: 100,
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  String getdate(String datefromdb) {
    String currentDateTimeString = datefromdb;

    // Step 1: Parse the string to DateTime
    DateTime dateTime = DateTime.parse(currentDateTimeString);

    // Step 2: Format the DateTime
    return DateFormat("dd MMM, hh:mm a").format(dateTime);
  }

  Widget _buildOrders(height, width, context) {
    return ListView.builder(
        physics: ScrollPhysics(), // add this
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: myorderscontroller.myorderslist.length,
        itemBuilder: (context, index) {
          final order = myorderscontroller.myorderslist[index];
          final products =
              List<Map<String, dynamic>>.from(order['productDetails']);

          final item = myorderscontroller.myorderslist[index];
          return (products.length > 1)
              ? ExpandableItemCard2(products: products, order: order)
              : _buildItemIntern2(
                  height,
                  width,
                  context,
                  "Arriving Tomorrow",
                  Color.fromRGBO(13, 118, 0, 1),
                  products,
                  order,
                  order["order_details_count"]);
          // : _buildItemIntern(height, width, context, "Arriving Tomorrow",
          //     Color.fromRGBO(13, 118, 0, 1), products, order);
        });
  }

  Widget _buildSearchAndFilter(height, width, context) {
    GlobalKey _buttonKey = GlobalKey();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: height * 0.06,
            width: width * 0.63,
            child: TextField(
              style: TextStyle(
                fontSize: height * 0.016,
              ),
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.black, // Thin black border
                    width: 0.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.black,
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
          Spacer(),
          GestureDetector(
            key: _buttonKey,
            onTap: () {
              _showPopupAboveButton(context, _buttonKey);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    "assets/images/filter.svg",
                    height: height * 0.03,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Filter',
                    style: TextStyle(
                      //color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildplus20(height, width, context) {
    var size = height * 0.07;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                width: size + 40, // Adjust depending on overlap
                height: size,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      child: CircleAvatar(
                        radius: size / 2,
                        backgroundImage:
                            AssetImage('assets/images/iron_table.png'),
                      ),
                    ),
                    Positioned(
                      left: size * 0.3,
                      child: CircleAvatar(
                        radius: size / 2,
                        backgroundImage:
                            AssetImage('assets/images/iron_table.png'),
                      ),
                    ),
                    Positioned(
                      left: size * 0.6,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[200],
                          border: Border.all(
                              color: Color.fromRGBO(13, 118, 0, 1), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            '+20',
                            style: TextStyle(
                              color: Color.fromRGBO(13, 118, 0, 1),
                              fontWeight: FontWeight.bold,
                              fontSize: size * 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fresh Products',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(102, 102, 102, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.016,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                    SizedBox(
                      height: height * 0.005,
                    ),
                    Text(
                      'Arriving on April 20, 2025',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(13, 118, 0, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.015,
                          letterSpacing:
                              0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1),
                    ),
                    SizedBox(
                      height: height * 0.005,
                    ),
                    Text(
                      'â‚¹ 3,389',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                          color: Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.018,
                          letterSpacing: 0,
                          fontWeight: FontWeight.normal,
                          height: 1 /*PERCENT not supported*/
                          ),
                    )
                  ],
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 15),
                child: Icon(
                  Icons.keyboard_arrow_up,
                  size: height * 0.035,
                  color: Colors.black38,
                ),
              ),
            ],
          ),
          Container(
              width: width * 0.9,
              child: Divider(
                thickness: 0.5,
              ))
        ],
      ),
    );
  }

  String formatDeliveryInfo(int? timestamp, String? timeStr) {
    if (timestamp == null) return 'Delivery info unavailable';

    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final day = date.day;
    final suffix = (day == 1 || day == 21 || day == 31)
        ? 'st'
        : (day == 2 || day == 22)
            ? 'nd'
            : (day == 3 || day == 23)
                ? 'rd'
                : 'th';

    final formattedDate = DateFormat('MMM').format(date); // e.g. Oct
    String formattedTime = '';

    // If delivery_time string exists (like "8:00"), format to 8:00 AM/PM
    if (timeStr != null && timeStr.isNotEmpty) {
      try {
        final parsedTime = DateFormat('HH:mm').parse(timeStr);
        formattedTime = DateFormat('h:mm a').format(parsedTime);
      } catch (e) {
        formattedTime = timeStr; // fallback
      }
    }

    return '$day$suffix $formattedDate ${formattedTime.isNotEmpty ? formattedTime : ''}'
        .trim();
  }

  int? _toEpochMillis(dynamic maybeTimestamp) {
    if (maybeTimestamp == null) return null;
    if (maybeTimestamp is int) return maybeTimestamp;
    // Firestore Timestamp support
    try {
      final ts = maybeTimestamp as Timestamp;
      return ts.millisecondsSinceEpoch;
    } catch (_) {
      return null;
    }
  }

  String getDayWithSuffix(int day) {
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

  String formatDeliveryDateRange(int deliveryDate, String? start, String? end) {
    final date = DateTime.fromMillisecondsSinceEpoch(deliveryDate);
    final dayWithSuffix = getDayWithSuffix(date.day);
    print("Dateeeee: ${date.day}");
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

    return '${date.day.toString().padLeft(2, "0")}$dayWithSuffix $month';
  }

  Widget _buildItem(height, width, context, string, color, product, order) {
    // Normalize delivery_dates list
    final deliveryDates = (order['delivery_dates'] != null)
        ? List<Map<String, dynamic>>.from(
            order['delivery_dates'].map((d) => Map<String, dynamic>.from(d)))
        : <Map<String, dynamic>>[];

    print(deliveryDates);

    Map<String, dynamic>? deliveryInfo;

    // âœ… If exactly one element exists, take that directly (as you intended)
    if (deliveryDates.length == 1) {
      deliveryInfo = deliveryDates[0];
    } else if (deliveryDates.isNotEmpty) {
      // Defensive fallback (if future updates allow multiple items)
      final orderItemId = order['id'] ?? order['order_item_id'];
      deliveryInfo = deliveryDates.firstWhere(
        (d) => d['order_item_id'] == orderItemId,
        orElse: () => <String, dynamic>{},
      );
      if (deliveryInfo.isEmpty) deliveryInfo = null;
    } else {
      deliveryInfo = null;
    }

    // Safely convert timestamp-like value
    final rawDeliveryDate = deliveryInfo?['delivery_date'];
    final deliveryDate = _toEpochMillis(rawDeliveryDate);

    // Handle different time field structures
    final deliveryTime =
        deliveryInfo?['delivery_time'] ?? deliveryInfo?['delivery_time_start'];
    final deliveryTimeStart = deliveryInfo?['delivery_time_start'];
    final deliveryTimeEnd = deliveryInfo?['delivery_time_end'];

    // âœ… Proper formatting logic
    String formattedDelivery = 'Arriving soon';
    if (deliveryDate != null &&
        (deliveryTimeStart != null || deliveryTimeEnd != null)) {
      formattedDelivery = formatDeliveryDateRange(
        deliveryDate,
        deliveryTimeStart,
        deliveryTimeEnd,
      );
    } else if (deliveryDate != null) {
      formattedDelivery = formatDeliveryInfo(deliveryDate, deliveryTime);
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrackOrderScreen(order: order),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 1, 10, 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(10),
                  child: Image.network(
                    product[0]['img'],
                    fit: BoxFit.contain,
                    height: height * 0.09,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                    ),
                  ),
                ),
                SizedBox(width: width * 0.05),
                Container(
                  width: width * 0.6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        '${product[0]['name']}',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: const Color.fromRGBO(102, 102, 102, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.015,
                          fontWeight: FontWeight.normal,
                        ),
                        maxLines: 2,
                        softWrap: true,
                      ),
                      SizedBox(height: height * 0.005),
                      Text(
                        'Delivery: $formattedDelivery',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: AppColors.primaryGreen,
                          fontFamily: 'Inter',
                          fontSize: height * 0.016,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      SizedBox(height: height * 0.005),
                      Text(
                        'â‚¹${order['total_price']}',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: const Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.016,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      Text(
                        getdate(order['updated_at']) ?? " ",
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: const Color.fromRGBO(102, 102, 102, 1),
                          fontFamily: 'Inter',
                          fontSize: height * 0.016,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Status: ${order["order_status"]}",
                          style: TextStyle(
                              color: order["order_status"] == "cancelled"
                                  ? Colors.red
                                  : Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w500),
                        ),
                      )
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                  size: height * 0.035,
                ),
              ],
            ),
            SizedBox(
              width: width * 0.9,
              child: const Divider(thickness: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemIntern(
      height, width, context, string, color, product, order) {
    // Normalize delivery_dates list
    final deliveryDates = (order['delivery_dates'] != null)
        ? List<Map<String, dynamic>>.from(
            order['delivery_dates'].map((d) => Map<String, dynamic>.from(d)))
        : <Map<String, dynamic>>[];

    Map<String, dynamic>? deliveryInfo;

    // âœ… If exactly one element exists, take that directly (as you intended)
    if (deliveryDates.length == 1) {
      deliveryInfo = deliveryDates[0];
    } else if (deliveryDates.isNotEmpty) {
      // Defensive fallback (if future updates allow multiple items)
      final orderItemId = order['id'] ?? order['order_item_id'];
      deliveryInfo = deliveryDates.firstWhere(
        (d) => d['order_item_id'] == orderItemId,
        orElse: () => <String, dynamic>{},
      );
      if (deliveryInfo.isEmpty) deliveryInfo = null;
    } else {
      deliveryInfo = null;
    }

    // Safely convert timestamp-like value
    final rawDeliveryDate = deliveryInfo?['delivery_date'];
    final deliveryDate = _toEpochMillis(rawDeliveryDate);

    // Handle different time field structures
    final deliveryTime =
        deliveryInfo?['delivery_time'] ?? deliveryInfo?['delivery_time_start'];
    final deliveryTimeStart = deliveryInfo?['delivery_time_start'];
    final deliveryTimeEnd = deliveryInfo?['delivery_time_end'];

    // âœ… Proper formatting logic
    String formattedDelivery = 'Arriving soon';
    if (deliveryDate != null &&
        (deliveryTimeStart != null || deliveryTimeEnd != null)) {
      formattedDelivery = formatDeliveryDateRange(
        deliveryDate,
        deliveryTimeStart,
        deliveryTimeEnd,
      );
    } else if (deliveryDate != null) {
      formattedDelivery = formatDeliveryInfo(deliveryDate, deliveryTime);
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrackOrderScreen(order: order),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 20.0, left: 10, right: 10),
        child: Card(
          elevation: 5,
          color: const Color.fromARGB(212, 255, 255, 255),
          shadowColor: Colors.black26,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(10),
                        child: Image.network(
                          product[0]['img'],
                          fit: BoxFit.cover,
                          height: height * 0.08,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: width * 0.02),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: width * 0.5,
                                child: Text(
                                  '${product[0]['name']}',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: const Color.fromARGB(255, 0, 0, 0),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.019,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 2,
                                  softWrap: true,
                                ),
                              ),
                              SizedBox(height: height * 0.005),
                              Row(
                                children: [
                                  Text(
                                    'View Details',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontFamily: 'Inter',
                                      fontSize: height * 0.016,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                  Icon(
                                    size: 18,
                                    Icons.keyboard_double_arrow_right_outlined,
                                    color: Colors.orange,
                                  )
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.005),
                SizedBox(
                  width: width * 0.9,
                  child: const Divider(thickness: 1),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                                text: TextSpan(
                                    text: "Orderd At : ",
                                    style: TextStyle(
                                      color: const Color.fromARGB(255, 0, 0, 0),
                                      fontFamily: 'Inter',
                                      fontSize: height * 0.016,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                  TextSpan(
                                    text: getdate(order['updated_at']),
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                          177, 102, 102, 102),
                                      fontFamily: 'Inter',
                                      fontSize: height * 0.016,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                ])),
                            SizedBox(height: height * 0.007),
                            RichText(
                              softWrap: true,
                              text: TextSpan(
                                  text: "Delivery : ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                    fontSize: height * 0.016,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "${formattedDelivery.capitalize}",
                                      style: TextStyle(
                                          color: Colors.green,
                                          fontSize: height * 0.016,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ]),
                            ),
                            SizedBox(height: height * 0.007),
                            RichText(
                              text: TextSpan(
                                  text: "Status : ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                    fontSize: height * 0.016,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: order["order-status"] != null
                                          ? "${order["order_status"].toString().capitalize}"
                                          : "Order Recieved",
                                      style: TextStyle(
                                          color: order["order_status"] ==
                                                  "cancelled"
                                              ? const Color.fromARGB(
                                                  209, 244, 67, 54)
                                              : Colors.green,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ]),
                            ),
                          ],
                        ),
                        RichText(
                          softWrap: true,
                          text: TextSpan(
                              text: "",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                                fontSize: height * 0.016,
                              ),
                              children: [
                                TextSpan(
                                  text: "â‚¹${order["total_price"]}",
                                  style: TextStyle(
                                      color: const Color.fromARGB(
                                          255, 56, 130, 59),
                                      fontSize: height * 0.02,
                                      fontWeight: FontWeight.w500),
                                ),
                              ]),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemIntern2(
      height, width, context, string, color, product, order, order_count) {
// Normalize delivery_dates list
    final deliveryDates = (order['delivery_dates'] != null)
        ? List<Map<String, dynamic>>.from(
            order['delivery_dates'].map((d) => Map<String, dynamic>.from(d)))
        : <Map<String, dynamic>>[];

    Map<String, dynamic>? deliveryInfo;

    // âœ… If exactly one element exists, take that directly (as you intended)
    if (deliveryDates.length == 1) {
      deliveryInfo = deliveryDates[0];
    } else if (deliveryDates.isNotEmpty) {
      // Defensive fallback (if future updates allow multiple items)
      final orderItemId = order['id'] ?? order['order_item_id'];
      deliveryInfo = deliveryDates.firstWhere(
        (d) => d['order_item_id'] == orderItemId,
        orElse: () => <String, dynamic>{},
      );
      if (deliveryInfo.isEmpty) deliveryInfo = null;
    } else {
      deliveryInfo = null;
    }

    // Safely convert timestamp-like value
    final rawDeliveryDate = deliveryInfo?['delivery_date'];
    final deliveryDate = _toEpochMillis(rawDeliveryDate);

    // Handle different time field structures
    final deliveryTime =
        deliveryInfo?['delivery_time'] ?? deliveryInfo?['delivery_time_start'];
    final deliveryTimeStart = deliveryInfo?['delivery_time_start'];
    final deliveryTimeEnd = deliveryInfo?['delivery_time_end'];

    // âœ… Proper formatting logic
    String formattedDelivery = 'Arriving soon';
    if (deliveryDate != null &&
        (deliveryTimeStart != null || deliveryTimeEnd != null)) {
      formattedDelivery = formatDeliveryDateRange(
        deliveryDate,
        deliveryTimeStart,
        deliveryTimeEnd,
      );
    } else if (deliveryDate != null) {
      formattedDelivery = formatDeliveryInfo(deliveryDate, deliveryTime);
    }

    return Card(
      margin: EdgeInsets.only(top: 10, right: 10, left: 10),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.black12, width: 1)),
      shadowColor: Colors.black12,
      child: Column(
        children: [
          Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [
                  const Color.fromARGB(255, 234, 238, 242),
                  Colors.green.shade100
                ]),
              ),
              width: double.infinity,
              child: Column(
                children: [
                  // order["order_status"] == "cancelled"
                  //     ? Padding(
                  //         padding: const EdgeInsets.all(10.0),
                  //         child: Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             Row(
                  //               children: [
                  //                 Padding(
                  //                   padding: const EdgeInsets.only(right: 8.0),
                  //                   child: Icon(
                  //                     Ionicons.checkmark_circle_outline,
                  //                     color: Colors.green.shade700,
                  //                   ),
                  //                 ),
                  //                 Text(
                  //                   "Refund Pending",
                  //                   style: GoogleFonts.ibmPlexSans(
                  //                       color: Colors.green.shade700),
                  //                 ),
                  //               ],
                  //             ),
                  //             Row(
                  //               children: [
                  //                 Text("View Details"),
                  //                 Icon(
                  //                   Ionicons.chevron_forward,
                  //                   size: 16,
                  //                 )
                  //               ],
                  //             ),
                  //           ],
                  //         ),
                  //       )
                  //     : SizedBox.shrink(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadiusGeometry.circular(20)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                TrackOrderScreen(order: order),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Order ${order["order_status"].toString().capitalize}",
                                          style: GoogleFonts.ibmPlexSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 5.0),
                                          child: Icon(
                                            size: 19,
                                            order["orders_status"] !=
                                                    "cancelled"
                                                ? Ionicons.close_circle_outline
                                                : Ionicons
                                                    .checkmark_circle_outline,
                                            color: order["orders_status"] !=
                                                    "cancelled"
                                                ? Colors.grey
                                                : Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      "Placed at ${getdate(order['updated_at'])}",
                                      style: GoogleFonts.ibmPlexSans(
                                          fontSize: 12.5,
                                          color: Colors.grey.shade900),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      textAlign: TextAlign.center,
                                      "â‚¹${order["total_price"]}",
                                      style: GoogleFonts.ibmPlexSans(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 17),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Container(
                                        decoration: ShapeDecoration(
                                            shape: CircleBorder(
                                                side: BorderSide(
                                                    color: Colors.black26))),
                                        child: Padding(
                                          padding: const EdgeInsets.all(2.0),
                                          child: Icon(
                                            Ionicons.chevron_forward,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12.0),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        fit: BoxFit.cover,
                                        width: 70,
                                        height: 70,
                                        product[0]["img"],
                                        scale: 4,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: width * 0.6,
                                          child: Text(
                                            "${product[0]["name"]}",
                                            style: GoogleFonts.ibmPlexSans(
                                                letterSpacing: 0,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        Text(
                                          // "Pack of no.1",
                                          "Pack of ${order_count.toString().trim()}",
                                          style: GoogleFonts.ibmPlexSans(
                                              fontSize: 13,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildDeliveryItem(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset("assets/images/iron_table.png",
                  height: height * 0.09),
              SizedBox(
                width: width * 0.02,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel Steamer Iron for Clothes, 1200W Port...',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(25, 25, 25, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.015,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Text(
                    'Delivered on Nov 20,  2024',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(13, 118, 0, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.013,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.orange,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.orange,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.orange,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.orange,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.orange,
                      )
                    ],
                  ),
                  SizedBox(
                    height: height * 0.01,
                  ),
                  Text(
                    'Write a review',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(13, 118, 0, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.015,
                        letterSpacing: 0,
                        fontWeight: FontWeight.normal,
                        height: 1.5 /*PERCENT not supported*/
                        ),
                  )
                ],
              ),
              Container(
                  height: height * 0.1,
                  child: Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ))
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryItem2(height, width, context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset("assets/images/iron_table.png",
                  height: height * 0.09),
              SizedBox(
                width: width * 0.02,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel Steamer Iron for Clothes, 1200W Port...',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(25, 25, 25, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.015,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Text(
                    'Delivered on Nov 20,  2024',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(13, 118, 0, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.013,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.grey,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.grey,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.grey,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.grey,
                      ),
                      Icon(
                        Icons.star,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: height * 0.01,
                  ),
                  Text(
                    'Rate this product now',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(76, 76, 76, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.015,
                        letterSpacing: 0,
                        fontWeight: FontWeight.normal,
                        height: 1.5 /*PERCENT not supported*/
                        ),
                  )
                ],
              ),
              Container(
                  height: height * 0.1,
                  child: Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ))
            ],
          ),
          Container(
              width: width * 0.9,
              child: Divider(
                thickness: 0.8,
              ))
        ],
      ),
    );
  }

  void _showPopupAboveButton(BuildContext context, GlobalKey key) {
    final RenderBox renderBox =
        key.currentContext!.findRenderObject() as RenderBox;
    final Size size = renderBox.size;
    final Offset offset = renderBox.localToGlobal(Offset.zero);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;
    final double popupWidth = screenWidth * 0.9;

    double popupLeft = offset.dx + size.width - popupWidth;

    if (popupLeft + popupWidth > screenWidth) {
      popupLeft = screenWidth - popupWidth - 10;
    }
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: offset.dy + size.height + 5,
        left: popupLeft,
        child: Material(
          color: Colors.transparent,
          child: Container(
            // height: 200,
            width: popupWidth,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Filter',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(45, 45, 45, 1),
                            fontFamily: 'Inter',
                            fontSize: height * 0.018,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.normal,
                            height: 1),
                      ),
                      Spacer(),
                      Text(
                        'Clear Filter',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            color: Color.fromRGBO(13, 118, 0, 1),
                            fontFamily: 'Inter',
                            fontSize: height * 0.02,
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
                  Text(
                    'Order status',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(0, 0, 0, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.016,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "On the way",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.02,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Delivered",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.02,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Cancelled",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: height * 0.01,
                  ),
                  Container(
                    width: screenWidth * 0.28,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2.5),
                        border: Border.all(color: Colors.grey)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Cancelled",
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                color: Color.fromRGBO(76, 76, 76, 1),
                                fontFamily: 'Inter',
                                fontSize: height * 0.014,
                                letterSpacing:
                                    0 /*percentages not used in flutter. defaulting to zero*/,
                                fontWeight: FontWeight.normal,
                                height: 1),
                          ),
                          SizedBox(
                            width: screenWidth * 0.02,
                          ),
                          Icon(
                            Icons.add,
                            size: height * 0.02,
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Text(
                    'Older time',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        color: Color.fromRGBO(0, 0, 0, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.016,
                        letterSpacing:
                            0 /*percentages not used in flutter. defaulting to zero*/,
                        fontWeight: FontWeight.normal,
                        height: 1),
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Last 30 days",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.02,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "2024",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.02,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "2023",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: height * 0.01,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "2022",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.02,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2.5),
                            border: Border.all(color: Colors.grey)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "2021",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'Inter',
                                    fontSize: height * 0.014,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              ),
                              SizedBox(
                                width: screenWidth * 0.02,
                              ),
                              Icon(
                                Icons.add,
                                size: height * 0.02,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: height * 0.02,
                  ),
                  Divider(
                    thickness: 0.8,
                  ),
                  Row(
                    // mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          overlayEntry?.remove();
                        },
                        child: Container(
                          width: (popupWidth / 2.4),
                          child: Center(
                            child: Text(
                              'Cancel',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Color.fromRGBO(69, 69, 69, 1),
                                  fontFamily: 'Inter',
                                  fontSize: height * 0.018,
                                  letterSpacing:
                                      0 /*percentages not used in flutter. defaulting to zero*/,
                                  fontWeight: FontWeight.normal,
                                  height: 1),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: height * 0.04,
                        color: Colors.grey.withOpacity(0.6),
                      ),
                      Container(
                        width: (popupWidth / 2.3),
                        child: Center(
                            child: Text(
                          'Apply',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color.fromRGBO(13, 118, 0, 1),
                              fontFamily: 'Inter',
                              fontSize: height * 0.018,
                              letterSpacing:
                                  0 /*percentages not used in flutter. defaulting to zero*/,
                              fontWeight: FontWeight.normal,
                              height: 1),
                        )),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);
  }
}
