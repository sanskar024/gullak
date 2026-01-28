import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/screens/carts/cart_wallet.dart';
import 'package:HSCustomerDemo/screens/payment/checkoutscreen.dart';
import 'package:HSCustomerDemo/screens/subscription/weekly_twice_subsrciption.dart';
import 'package:HSCustomerDemo/utils/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Ensure this is imported

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_options_cart.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_details.dart';
import 'package:intl/intl.dart';

import '../../controllers/payment_controller.dart';
import '../../utils/app_colors.dart';

class DailySubscription extends StatefulWidget {
  final Map<String, dynamic> product;
  final RxString type;
  final RxString productvariant;
  final RxInt productprice;
  final RxInt productstrikedprice;

  DailySubscription(
      {required this.product,
      required this.type,
      required this.productvariant,
      required this.productprice,
      required this.productstrikedprice});
  @override
  State<DailySubscription> createState() => _DailySubscriptionState();
}

class _DailySubscriptionState extends State<DailySubscription> {
  var startDate = "".obs;
  var endDate = "".obs;
  var startTime = "".obs;
  var time = "".obs;
  var endTime = "".obs;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
          onPressed: () {
            Get.back();
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Plan',
              textAlign: TextAlign.left,
              style: GoogleFonts.inter(
                color: const Color.fromRGBO(25, 25, 25, 1),
                fontSize: height * 0.022,
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(thickness: 0.3, height: 1),

          // ðŸ”¹ Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SubscriptionProduct(
                    product: widget.product,
                    productvariant: widget.productvariant,
                    productprice: widget.productprice,
                    productstrikedprice: widget.productstrikedprice,
                  ),
                  SizedBox(height: height * 0.01),
                  SubscriptionType(
                    height: height,
                    width: width,
                    product: widget.product,
                    type: widget.type,
                    productvariant: widget.productvariant,
                    productprice: widget.productprice,
                    productstrikedprice: widget.productstrikedprice,
                  ),
                  SizedBox(height: height * 0.01),
                  BuildDates(
                    type: widget.type,
                    height: height,
                    width: width,
                    startDate: startDate,
                    endDate: endDate,
                    product: widget.product,
                    time: time,
                    // if you extended it: type: widget.type,
                  ),
                  DeliveryScheduleText(
                    productId: widget.product['uuid'],
                    startTime: startTime,
                    endTime: endTime,
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            ),
          ),

          // ðŸ”¹ Fixed bottom summary
          DeliverySummaryWidget(
            product: widget.product,
            productprice: widget.productprice,
            startdate: startDate,
            time: time,
            productvariant: widget.productvariant,
            type: widget.type,
            startTime: startTime,
            endTime: endTime,
          ),
          SizedBox(height: height * 0.05),
        ],
      ),
    );
  }

  // ðŸ”¹ Sticky bottom Delivery Summary
  /*   bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: DeliverySummaryWidget(product: widget.product, productprice: widget.productprice,
          startdate: startDate, time: time,productvariant: widget.productvariant,type: widget.type,),
      ),*/
}

/*Widget  BuildDates(context,height,width, {required double height})
  {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14,24,14,24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Select day"),
            SizedBox(height: height*0.02,),
            CustomCalendar(selectedDate: 14),

          ],
        ),
      ),
    );
  }*/
Widget BuildQuantity(context, height, width) {
  return Container(
    width: width,
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader2("Select Quantity for day"),
          SizedBox(
            height: height * 0.02,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Friday',
                textAlign: TextAlign.left,
                style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: 12,
                    letterSpacing:
                        0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1),
              ),
              Spacer(),
              QuantitySelector(
                initialQuantity: 1,
              )
            ],
          )
        ],
      ),
    ),
  );
}

class DeliveryScheduleText extends StatelessWidget {
  final String productId;
  final RxString startTime;
  final RxString endTime;

  final ValueSetter<String>? onStartTimeFetched;
  final ValueSetter<String>? onEndTimeFetched;

  const DeliveryScheduleText({
    super.key,
    required this.productId,
    this.onStartTimeFetched,
    this.onEndTimeFetched,
    required this.startTime,
    required this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('delivery_schedules')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            !snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final now = DateTime.now();
        final currentDay = now.weekday % 7;

        String formatTime(String time) {
          final parts = time.split(':');
          int hour = int.parse(parts[0]);
          int minute = int.parse(parts[1]);
          final isPM = hour >= 12;
          final displayHour = (hour % 12 == 0) ? 12 : hour % 12;
          final displayMinute = minute.toString().padLeft(2, '0');
          final suffix = isPM ? "PM" : "AM";
          return "$displayHour:$displayMinute $suffix";
        }

        bool isWithinTime(String start, String end) {
          final startParts = start.split(':');
          final endParts = end.split(':');
          final startTimeObj = DateTime(now.year, now.month, now.day,
              int.parse(startParts[0]), int.parse(startParts[1]));
          final endTimeObj = DateTime(now.year, now.month, now.day,
              int.parse(endParts[0]), int.parse(endParts[1]));
          return now.isAfter(startTimeObj) && now.isBefore(endTimeObj);
        }

        List<DocumentSnapshot> todayDocs = snapshot.data!.docs
            .where((doc) => (doc['order_day'] ?? -99) == currentDay)
            .where((doc) {
          final List productIds = doc['product_ids'] ?? [];
          return productIds.contains(productId);
        }).toList();

        if (todayDocs.isEmpty) {
          todayDocs = snapshot.data!.docs
              .where((doc) => (doc['order_day'] ?? -99) == -1)
              .where((doc) {
            final List productIds = doc['product_ids'] ?? [];
            return productIds.contains(productId);
          }).toList();
        }

        if (todayDocs.isEmpty) return const SizedBox.shrink();

        DocumentSnapshot? activeDoc;
        for (var doc in todayDocs) {
          final data = doc.data() as Map<String, dynamic>;
          if (isWithinTime(data['order_start'], data['order_end'])) {
            activeDoc = doc;
            break;
          }
        }

        if (activeDoc == null) return const SizedBox.shrink();

        final data = activeDoc.data() as Map<String, dynamic>;

        final hasStart = data['delivery_time_start'] != null &&
            (data['delivery_time_start'] as String).isNotEmpty;
        final hasEnd = data['delivery_time_end'] != null &&
            (data['delivery_time_end'] as String).isNotEmpty;

        if (!hasStart || !hasEnd) return const SizedBox.shrink();

        // ðŸŸ© Raw times (08:00, 13:00)
        final rawStart = data['delivery_time_start'];
        final rawEnd = data['delivery_time_end'];

        // ðŸŸ© Send raw times back to parent & RxStrings
        startTime.value = rawStart;
        endTime.value = rawEnd;

        print(startTime);
        print(endTime);

        if (onStartTimeFetched != null) onStartTimeFetched!(rawStart);
        if (onEndTimeFetched != null) onEndTimeFetched!(rawEnd);

        // ðŸ• Display formatted text
        final formattedStart = formatTime(rawStart);
        final formattedEnd = formatTime(rawEnd);
        final message =
            "Delivery available from $formattedStart to $formattedEnd";

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            message,
            style: TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}

// class CustomCalendar extends StatelessWidget {
//   final int selectedDate;
//   final int totalDays;
//   final String month;
//   final String year;

//   const CustomCalendar({
//     Key? key,
//     required this.selectedDate,
//     this.totalDays = 31,
//     this.month = "July",
//     this.year = "2025",
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     double screenWidth = MediaQuery.of(context).size.width;
//     double cellWidth =
//         (screenWidth - 48) / 7; // 7 days in a week, 24px padding on both sides

//     return Container(
//       decoration: BoxDecoration(
//           border: Border.all(color: Color.fromRGBO(232, 232, 232, 1)),
//           borderRadius: BorderRadius.circular(10)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                   child: Text(
//                     'Start date',
//                     textAlign: TextAlign.left,
//                     style: TextStyle(
//                         color: Color.fromRGBO(51, 51, 51, 1),
//                         fontFamily: 'Inter',
//                         fontSize: 15,
//                         letterSpacing:
//                             0 /*percentages not used in flutter. defaulting to zero*/,
//                         fontWeight: FontWeight.bold,
//                         height: 1),
//                   )),
//               Spacer(),
//               Padding(
//                 padding: const EdgeInsets.only(right: 8),
//                 child: Container(
//                   decoration: BoxDecoration(),
//                   padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: <Widget>[
//                       Text(
//                         'July 2025',
//                         textAlign: TextAlign.left,
//                         style: TextStyle(
//                             color: Color.fromRGBO(25, 25, 25, 1),
//                             fontFamily: 'DM Sans',
//                             fontSize: 12,
//                             letterSpacing:
//                                 0 /*percentages not used in flutter. defaulting to zero*/,
//                             fontWeight: FontWeight.normal,
//                             height: 1),
//                       ),
//                       SizedBox(width: 12),
//                       Container(
//                           width: 24,
//                           height: 24,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.only(
//                               topLeft: Radius.circular(4),
//                               topRight: Radius.circular(4),
//                               bottomLeft: Radius.circular(4),
//                               bottomRight: Radius.circular(4),
//                             ),
//                             color: Color.fromRGBO(239, 239, 239, 1),
//                           ),
//                           child: Stack(children: <Widget>[
//                             Positioned(
//                                 top: 1,
//                                 left: 2,
//                                 child: Icon(Icons.chevron_right)),
//                           ])),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),

//           // Days of the week row
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: const [
//                 Text("S",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("M",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("T",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("W",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("T",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("F",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//                 Text("S",
//                     style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold)),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),

//           // Calendar Grid
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 6.0),
//             child: Wrap(
//               spacing: 1,
//               runSpacing: 16,
//               children: List.generate(totalDays, (index) {
//                 int date = index + 1;
//                 bool isSelected = date == selectedDate;
//                 bool isCompleted = date < selectedDate;

//                 return Container(
//                   width: cellWidth,
//                   alignment: Alignment.center,
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? AppColors.primaryGreen
//                         : Colors.transparent,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   child: Text(
//                     date.toString(),
//                     style: TextStyle(
//                       fontSize: 12,
//                       fontFamily: isSelected ? 'DM Sans' : 'Inter',
//                       fontWeight: FontWeight.normal,
//                       height: 1,
//                       color: isSelected
//                           ? const Color(0xFFF9F9F9)
//                           : isCompleted
//                               ? Color.fromRGBO(178, 178, 178, 1)
//                               : const Color(0xFF333333), // default
//                     ),
//                   ),
//                 );
//               }),
//             ),
//           ),

//           const SizedBox(height: 24),
//         ],
//       ),
//     );
//   }
// }

class BuildDates extends StatefulWidget {
  final double height;
  final double width;
  final RxString startDate;
  final RxString time;
  final RxString endDate;
  final RxString type; // ðŸŸ¢ Add this
  final Map<String, dynamic> product;

  const BuildDates({
    super.key,
    required this.height,
    required this.width,
    required this.startDate,
    required this.time,
    required this.endDate,
    required this.type, // ðŸŸ¢ Add this
    required this.product,
  });

  @override
  State<BuildDates> createState() => _BuildDatesState();
}

class _BuildDatesState extends State<BuildDates> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  // final TextEditingController _enddateController = TextEditingController();

  Future<void> _pickDate(TextEditingController controller) async {
    // 1) Decide which initial date to use
    DateTime initialDate;

    if (widget.startDate.value.isNotEmpty) {
      // Use already selected start date as initial date
      try {
        initialDate = DateFormat('dd/MM/yyyy').parse(widget.startDate.value);
      } catch (_) {
        // If parsing fails, fall back to tomorrow
        initialDate = DateTime.now().add(Duration(days: 1));
      }
    } else {
      // No date chosen yet â†’ use tomorrow
      initialDate = DateTime.now().add(Duration(days: 1));
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      selectableDayPredicate: (DateTime date) {
        // Only allow future dates (tomorrow onwards)
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        final checkDate = DateTime(date.year, date.month, date.day);
        return checkDate.isAfter(todayDate);
      },
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryGreen,
              ),
            ),
            dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      if (controller == _dateController) {
        widget.startDate.value = "${picked.day}/${picked.month}/${picked.year}";
      } else {
        widget.endDate.value = "${picked.day}/${picked.month}/${picked.year}";
      }

      controller.text = DateFormat('EEE, MMM d').format(picked);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryGreen, // selected hour/minute color
              onPrimary: Colors.white, // text on selected segment
              onSurface: Colors.black87, // normal text color
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              hourMinuteTextStyle: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              helpTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
              dialBackgroundColor: Colors.white,
              dialHandColor: AppColors.primaryGreen,
              dialTextColor: Colors.black87,
              entryModeIconColor: AppColors.primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        final dt =
            DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
        _timeController.text = DateFormat('hh:mm a').format(dt);
        widget.time.value = DateFormat('hh:mm a').format(dt);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.height;
    final width = widget.width;

    return Container(
      width: width,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 24, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Subscription start date",
            style: TextStyle(
              fontSize: height * 0.018,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: height * 0.02),

          // Row with Date and Time aligned
          Row(
            children: [
              // Circle indicator
              Container(
                width: height * 0.015,
                height: height * 0.015,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AppColors.primaryGreen, width: 3),
                ),
              ),
              SizedBox(width: width * 0.04),

              // Start date text
              Text(
                'Start date',
                style: TextStyle(
                  color: const Color(0xFF343434),
                  fontSize: height * 0.016,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: width * 0.04),

              // Date field
              Expanded(
                child: TextField(
                  controller: _dateController,
                  readOnly: false, // allow manual entry
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "DD/MM/YYYY",
                    hintStyle: TextStyle(
                      fontSize: height * 0.015,
                      color: Colors.grey,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: height * 0.001,
                      horizontal: width * 0.03,
                    ),
                    suffixIcon: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.calendar_today,
                          size: 16, color: Colors.grey),
                      onPressed: () => _pickDate(_dateController),
                    ),
                    // Normal border
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFE8E8E8), width: 1),
                    ),
                    // Enabled but not focused
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFE8E8E8), width: 1),
                    ),

                    // When focused (change color here ðŸ‘‡)
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: AppColors.primaryGreen, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.02),

          Obx(() {
            // 1. Parse the start date string to DateTime
            DateTime? startDt;
            try {
              // Assuming format "dd/MM/yyyy" from your _pickDate logic
              if (widget.startDate.value.isNotEmpty) {
                startDt =
                    DateFormat('dd/MM/yyyy').parse(widget.startDate.value);
              }
            } catch (e) {
              print("Date parse error: $e");
            }

            // 2. Determine which month to show (Start date month OR Current month)
            DateTime displayMonth = startDt ?? DateTime.now();

            return CustomCalendar(
              focusedMonth: displayMonth,
              startDate: startDt,
              subscriptionType: widget.type.value,
            );
          }),

          /*  Row(
            children: [
              // Circle indicator
              Container(
                width: height * 0.015,
                height: height * 0.015,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AppColors.primaryGreen, width: 3),
                ),
              ),
              SizedBox(width: width * 0.04),

              // Time text
              Text(
                'End Date',
                style: TextStyle(
                  color: const Color(0xFF343434),
                  fontSize: height * 0.016,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: width * 0.04), // <-- make aligned with date field

              Expanded(
                child: TextField(
                  controller: _enddateController,
                  readOnly: false, // allow manual entry
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "DD/MM/YYYY",
                    hintStyle: TextStyle(
                      fontSize: height * 0.015,
                      color: Colors.grey,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: height * 0.001,
                      horizontal: width * 0.03,
                    ),
                    suffixIcon: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      onPressed: () => _pickDate(_enddateController),
                    ),
                    // Normal border
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
                    ),
                    // Enabled but not focused
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
                    ),

                    // When focused (change color here ðŸ‘‡)
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:  BorderSide(color: AppColors.primaryGreen, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: height * 0.02),*/

          // Row(
          //   children: [
          //     // Circle indicator
          //     Container(
          //       width: height * 0.015,
          //       height: height * 0.015,
          //       decoration: BoxDecoration(
          //         shape: BoxShape.circle,
          //         color: Colors.white,
          //         border: Border.all(color: AppColors.primaryGreen, width: 3),
          //       ),
          //     ),
          //     SizedBox(width: width * 0.04),

          //     // Time text
          //     Text(
          //       'End Date',
          //       style: TextStyle(
          //         color: const Color(0xFF343434),
          //         fontSize: height * 0.016,
          //         fontWeight: FontWeight.w600,
          //       ),
          //     ),
          //     SizedBox(width: width * 0.04), // <-- make aligned with date field

          //     Expanded(
          //       child: TextField(
          //         controller: _enddateController,
          //         readOnly: false, // allow manual entry
          //         decoration: InputDecoration(
          //           isDense: true,
          //           hintText: "DD/MM/YYYY",
          //           hintStyle: TextStyle(
          //             fontSize: height * 0.015,
          //             color: Colors.grey,
          //           ),
          //           contentPadding: EdgeInsets.symmetric(
          //             vertical: height * 0.001,
          //             horizontal: width * 0.03,
          //           ),
          //           suffixIcon: IconButton(
          //             padding: EdgeInsets.zero,
          //             icon: const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          //             onPressed: () => _pickDate(_enddateController),
          //           ),
          //           // Normal border
          //           border: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(12),
          //             borderSide: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
          //           ),
          //           // Enabled but not focused
          //           enabledBorder: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(12),
          //             borderSide: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
          //           ),

          //           // When focused (change color here ðŸ‘‡)
          //           focusedBorder: OutlineInputBorder(
          //             borderRadius: BorderRadius.circular(12),
          //             borderSide:  BorderSide(color: AppColors.primaryGreen, width: 2),
          //           ),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}

class DeliverySummaryWidget extends StatelessWidget {
  final RxString startdate;
  final RxString time;
  final Map<String, dynamic> product;
  final RxString type;
  final RxString productvariant;
  final RxInt productprice;
  final RxString startTime;
  final RxString endTime;

  const DeliverySummaryWidget(
      {super.key,
      required this.product,
      required this.productprice,
      required this.startdate,
      required this.time,
      required this.type,
      required this.productvariant,
      required this.startTime,
      required this.endTime});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 0),
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0x1E000000),
            blurRadius: 24,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ðŸ”¹ Top Section: Delivery Info
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.015,
            ),
            color: const Color(0xFFF8F8F8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SVG Icon
                Container(
                  width: width * 0.1,
                  height: width * 0.1,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: const Color(0xFF0B9061), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 1,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/van.svg', // ðŸ”¸ dummy SVG path
                      width: width * 0.05,
                      height: width * 0.05,
                      color: const Color(0xFF0B9061),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.04),
                // Delivery Info Column
                Expanded(
                  child: Obx(() {
                    final paymentController = Get.find<PaymentController>();
                    final address = paymentController.defaultAddress.value;

                    String addressText = "Select a delivery address";
                    if (address != null) {
                      addressText =
                          '${address.addresstype ?? "Home"}, ${address.houseNo ?? ""}, ${address.street ?? ""}, ${address.landmark ?? ""}, ${address.city ?? ""}, ${address.state ?? ""} ${address.pincode ?? ""}, India';
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery to',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF666666),
                            fontSize: width * 0.035,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: height * 0.003),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                addressText,
                                style: GoogleFonts.outfit(
                                  color: const Color(0xFF191919),
                                  fontSize: width * 0.035,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                showBottomPopup(context, height, width);
                              },
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: width * 0.05,
                                color: const Color(0xFF191919),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),

          // ðŸ”¹ Bottom Section: Price + Subscribe
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.015,
            ),
            color: const Color(0xFF0B9061),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Price Info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'â‚¹${productprice}',
                      //  product['price'].toString(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: width * 0.045,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                // Subscribe Info
                InkWell(
                  onTap: () {
                    if (FirebaseAuth.instance.currentUser == null) {
                      snackBarMsg("Please Signup or Login to Continue");
                    } else {
                      Get.to(() => CartWallet(
                            startdate: startdate,
                            time: time,
                            type: type,
                            productvariant: productvariant,
                            product: product,
                            productprice: productprice,
                            startTime: startTime,
                            endTime: endTime,
                          ));
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Subscribe Now',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Obx(
                        () => Text(
                          'From ${formatStartDate(startdate.value)}',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: width * 0.03,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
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

  String formatStartDate(String startDate) {
    DateTime date;

    if (startDate.isEmpty) {
      // Use current date
      date = DateTime.now();
    } else {
      // Parse from "dd/MM/yyyy" format
      date = DateFormat('dd/MM/yyyy').parse(startDate);
    }

    // Format to "EEE, MMM dd yyyy"
    String formatted = DateFormat('EEE, MMM dd yyyy').format(date);
    return formatted;
  }
}

class SubscriptionProduct extends StatefulWidget {
  final Map<String, dynamic> product;
  final RxString productvariant;
  final RxInt productprice;
  final RxInt productstrikedprice;

  SubscriptionProduct(
      {required this.product,
      required this.productvariant,
      required this.productprice,
      required this.productstrikedprice});

  @override
  State<SubscriptionProduct> createState() => _SubscriptionProductState();
}

class _SubscriptionProductState extends State<SubscriptionProduct> {
  //const SubscriptionProduct({super.key});
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with discount badge
            Stack(
              children: [
                // Background container
                Container(
                  width: width * 0.2,
                  height: height * 0.11,
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(233, 235, 238, 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                // Product image
                Positioned(
                  bottom: 0,
                  right: 0,
                  left: 0,
                  top: 0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      '${widget.product['img']}',
                      width: width * 0.18,
                      height: height * 0.09,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // Discount badge
                (widget.product['discount_percent'] != null &&
                        widget.product['discount_percent'] >= 1)
                    ? Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12),
                            ),
                          ),
                          child: Text(
                            '${widget.product['discount_percent']}%\nOFF',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: height * 0.01,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                      )
                    : SizedBox.shrink()
              ],
            ),

            SizedBox(width: width * 0.04),

            // Product details
            Container(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Qty
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.product['title']['en'] ?? ' '}',
                        style: TextStyle(
                          color: const Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'Inter',
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                      /*  const SizedBox(height: 6),
                      Text(
                        'Net  Qty: 230-250 g',
                        style: TextStyle(
                          color: const Color.fromRGBO(127, 127, 127, 1),
                          fontFamily: 'Inter',
                          fontSize: width * 0.03,
                          fontWeight: FontWeight.normal,
                          height: 1,
                        ),
                      ),*/
                      const SizedBox(
                        height: 5,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 0),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.38),
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '${widget.productvariant}',
                          style: GoogleFonts.outfit(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Price
                  Text(
                    'â‚¹${widget.productprice ?? ' '}/pack',
                    style: TextStyle(
                      color: const Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),

                  (widget.product['strike_price'] != null &&
                          widget.product['strike_price'] >= 1)
                      ? Row(
                          children: [
                            Text(
                              'Mrp',
                              style: TextStyle(
                                color: const Color.fromRGBO(102, 102, 102, 1),
                                fontFamily: 'Inter',
                                fontSize: width * 0.03,
                                fontWeight: FontWeight.normal,
                                height: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'â‚¹${widget.productstrikedprice}',
                              style: TextStyle(
                                color: const Color.fromRGBO(102, 102, 102, 1),
                                fontFamily: 'Inter',
                                fontSize: width * 0.03,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.normal,
                                height: 1.5,
                              ),
                            ),
                          ],
                        )
                      : SizedBox.shrink()
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class CustomCalendar extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime? startDate;
  final String subscriptionType;

  const CustomCalendar({
    Key? key,
    required this.focusedMonth,
    this.startDate,
    required this.subscriptionType,
  }) : super(key: key);

  // ðŸ”¹ Helper to determine if a specific day should be highlighted
  bool _shouldHighlight(DateTime date) {
    if (startDate == null) return false;

    final justDate = DateTime(date.year, date.month, date.day);
    final justStart =
        DateTime(startDate!.year, startDate!.month, startDate!.day);

    // Do not highlight dates before the start date
    if (justDate.isBefore(justStart)) return false;

    final type = subscriptionType.toLowerCase();

    // 1) Daily â€“ highlight every day from start date
    if (type.contains('daily')) {
      return true;
    }

    // 2) Every 2 days â€“ 0, 2, 4, 6...
    if (type.contains('every 2') ||
        type.contains('2 days') ||
        type.contains('alternate')) {
      final diff = justDate.difference(justStart).inDays;
      return diff % 2 == 0;
    }

    // 3) Every 3 days â€“ 0, 3, 6, 9...
    if (type.contains('every 3') || type.contains('3 days')) {
      final diff = justDate.difference(justStart).inDays;
      return diff % 3 == 0;
    }

    // No match: no highlight
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final int daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final int firstWeekdayOfMonth =
        DateTime(focusedMonth.year, focusedMonth.month, 1).weekday;

    // Adjust so Sunday is 0 or 7 based on your preference, standardizing on Mon=1
    final int leadingEmptySlots = (firstWeekdayOfMonth % 7);

    double screenWidth = MediaQuery.of(context).size.width;
    double cellWidth = (screenWidth - 48) / 7;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color.fromRGBO(232, 232, 232, 1)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Header: Month Year
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delivery Schedule',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(focusedMonth),
                  style: TextStyle(
                    color: const Color.fromRGBO(25, 25, 25, 1),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Days of week header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ["S", "M", "T", "W", "T", "F", "S"]
                .map((day) => SizedBox(
                      width: cellWidth,
                      child: Center(
                        child: Text(day,
                            style: const TextStyle(
                                color:
                                    Color(0xFF0B9061), // AppColors.primaryGreen
                                fontWeight: FontWeight.bold)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),

          // Calendar Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Wrap(
              children: [
                // Empty slots for previous month
                ...List.generate(leadingEmptySlots,
                    (index) => Container(width: cellWidth, height: 40)),

                // Days of the current month
                ...List.generate(daysInMonth, (index) {
                  DateTime date = DateTime(
                      focusedMonth.year, focusedMonth.month, index + 1);
                  bool isHighlighted = _shouldHighlight(date);

                  return Container(
                    width: cellWidth,
                    height: 40,
                    alignment: Alignment.center,
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? const Color(0xFF0B9061)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                        color: isHighlighted ? Colors.white : Colors.black87,
                        fontWeight:
                            isHighlighted ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
