import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/screens/orders/track_order_screen.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpandableItemCard2 extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final Map<String, dynamic> order;

  const ExpandableItemCard2(
      {Key? key, required this.products, required this.order})
      : super(key: key);

  @override
  State<ExpandableItemCard2> createState() => _ExpandableItemCardState2();
}

class _ExpandableItemCardState2 extends State<ExpandableItemCard2> {
  String formatted = "";
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final size = 40.0; // example size
    final height = MediaQuery.of(context).size.height;

    String currentDateTimeString = widget.order['updated_at'];

    // Step 1: Parse the string to DateTime
    DateTime dateTime = DateTime.parse(currentDateTimeString);

    // Step 2: Format the DateTime
    formatted = DateFormat("dd MMM, hh:mm a").format(dateTime);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => TrackOrderScreen(
                    order: widget.order,
                  )),
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Overlapping avatars
                SizedBox(
                  width: size + 40,
                  height: size,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        child: ClipOval(
                          child: Container(
                            width: size,
                            height: size,
                            color: const Color(0xFFF5F5F5),
                            child: Image.network(
                              widget.products[0]['img'],
                              fit: BoxFit
                                  .contain, // âœ… Show full image inside the circle
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                      widget.products.length > 1
                          ? Positioned(
                              left: size * 0.3,
                              child: ClipOval(
                                child: Container(
                                  width: size,
                                  height: size,
                                  color: const Color(0xFFF5F5F5),
                                  child: Image.network(
                                    widget.products[1]['img'],
                                    fit: BoxFit
                                        .contain, // âœ… Show full image inside the circle
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                      Icons.broken_image,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : SizedBox.shrink(),
                      Positioned(
                        left: size * 0.6,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[200],
                            border: Border.all(
                              color: Color.fromRGBO(11, 144, 97, 1),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '+${widget.products.length}',
                              style: TextStyle(
                                color: Color.fromRGBO(11, 144, 97, 1),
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
                  padding: const EdgeInsets.all(8),
                  child: FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('p_orders')
                        .doc(widget.order['id'])
                        .get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final orderData =
                          snapshot.data!.data() as Map<String, dynamic>;
                      final deliveryDates = orderData['delivery_dates'] ?? [];

                      String deliveryText = 'No delivery info';

                      for (var d in deliveryDates) {
                        if (d['delivery_date'] != null &&
                            (d['delivery_time_start'] != null ||
                                d['delivery_time_end'] != null)) {
                          final deliveryDate =
                              DateTime.fromMillisecondsSinceEpoch(
                                  d['delivery_date']);

                          final dayWithSuffix =
                              getDayWithSuffix(deliveryDate.day);
                          final month = DateFormat('MMM').format(deliveryDate);

                          // âœ… Handle start and end time
                          String startTimeRaw = d['delivery_time_start'] ?? "";
                          String endTimeRaw = d['delivery_time_end'] ?? "";

                          String formatTime(String time) {
                            if (time.isEmpty) return "";
                            final parts = time.split(':');
                            final hour = int.parse(parts[0]);
                            final minute = int.parse(parts[1]);
                            return DateFormat('h:mm a')
                                .format(DateTime(0, 0, 0, hour, minute));
                          }

                          final startFormatted = formatTime(startTimeRaw);
                          final endFormatted = formatTime(endTimeRaw);

                          // âœ… Construct range properly
                          String timeRange = "";
                          if (startFormatted.isNotEmpty &&
                              endFormatted.isNotEmpty) {
                            timeRange = "$startFormatted - $endFormatted";
                          } else if (startFormatted.isNotEmpty) {
                            timeRange = startFormatted;
                          }

                          deliveryText = '$dayWithSuffix $month, $timeRange';
                          break; // only first valid one
                        }
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.products.length} items in list',
                            style: TextStyle(
                              color: const Color.fromRGBO(102, 102, 102, 1),
                              fontFamily: 'Inter',
                              fontSize: height * 0.016,
                              fontWeight: FontWeight.normal,
                              height: 1,
                            ),
                          ),
                          SizedBox(height: height * 0.005),
                          Row(
                            children: [
                              Text(
                                "Delivery on: ",
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: height * 0.014,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              Text(
                                deliveryText,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: height * 0.014,
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: height * 0.005),
                          Text(
                            '₹${widget.order['total_price']}',
                            style: TextStyle(
                              color: const Color.fromRGBO(25, 25, 25, 1),
                              fontFamily: 'Inter',
                              fontSize: height * 0.018,
                              fontWeight: FontWeight.normal,
                              height: 1,
                            ),
                          ),
                          SizedBox(height: height * 0.005),
                          Text(
                            'Ordered At : ${formatted}',
                            style: TextStyle(
                              color: const Color.fromRGBO(102, 102, 102, 1),
                              fontFamily: 'Inter',
                              fontSize: height * 0.016,
                              fontWeight: FontWeight.normal,
                              height: 1,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Right arrow
                Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 15),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpanded = !isExpanded;
                      });
                    },
                    child: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.chevron_right,
                      size: height * 0.035,
                      color: Colors.black38,
                    ),
                  ),
                ),
              ],
            ),

            /* Padding(
              padding: EdgeInsetsGeometry.only(left: 80),
              child: Row(
                children: [
                  Text(
                    ' Ordered ID : ${widget.}',
                    style: TextStyle(
                      color: Color.fromRGBO(102, 102, 102, 1),
                      fontFamily: 'Inter',
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.normal,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),*/

            // The expandable list
            if (isExpanded)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 0),
                  itemCount: widget.products.length,
                  itemBuilder: (context, index) {
                    var item = widget.products[index];
                    print(item);
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            ClipOval(
                              child: Container(
                                width: size,
                                height: size,
                                color: const Color(0xFFF5F5F5),
                                child: Image.network(
                                  item['img'],
                                  fit: BoxFit
                                      .contain, // âœ… Show full image inside the circle
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 12,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (item['name'] ?? "").toString().length > 50
                                      ? "${item['name'].toString().substring(0, 50)}..."
                                      : item['name'].toString(),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: Color.fromRGBO(25, 25, 25, 1),
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.normal,
                                    height: 1,
                                  ),
                                  overflow: TextOverflow.visible,
                                ),
                                SizedBox(
                                  height: 6,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "₹${item['price'] * item['quantity'] ?? '189'}",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    /*Text(
                                      "₹${item['price'] * item['quantity'] + 200?? '189'}",
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),*/
                                  ],
                                ),
                              ],
                            )
                          ],
                        ));
                  },
                ),
              ),

            Divider(
              thickness: 0.5,
            ),
          ],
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
}
