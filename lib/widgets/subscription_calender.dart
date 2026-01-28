import 'package:HSCustomerDemo/utils/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionCalender extends StatefulWidget {
  final String subscriptionId;
  final DateTime initialDate;
  // final String subscriptionId; // <-- pass subId here

  const SubscriptionCalender({
    super.key,
    required this.subscriptionId,
    required this.initialDate,
  });

  @override
  State<SubscriptionCalender> createState() => _SubscriptionCalenderState();
}

class _SubscriptionCalenderState extends State<SubscriptionCalender> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  late DateTime _today;

  List<DateTime> blueDates = [];
  List<DateTime> vacationDates = [];
  List<DateTime> deliveredDates = [];
  List<DateTime> onHoldDates = [];

  Map<String, dynamic>? subscriptionData;
  Map<String, dynamic>? productData;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    _selectedDate = _today;
    _currentMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);

    loadSubscriptionAndProduct();
  }

  Future<void> _updateVaction(
    BuildContext context,
    Map<String, dynamic>? data,
  ) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('p_subscriptions')
          .doc(widget.subscriptionId);

      await docRef.update({
        'vacation_start': data!['vacation_start'],
        'vacation_end': data['vacation_end']
      });
      await loadSubscriptionAndProduct();
      snackBarMsg("Vacation set successfully");
    } catch (e) {
      debugPrint('âŒ Error updating Vaction: $e');
    }
  }

  Future<void> _selectVacationDates() async {
    final DateTime now = DateTime.now();
    final DateTime nextYear = DateTime(now.year + 1);

    // ðŸŒ´ Show Date Range Picker (single month view only)
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: nextYear,
      saveText: 'Confirm',
      helpText: 'Select Vacation Period',
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0B9061),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: MediaQuery(
            // ðŸ‘‡ Forces single month display
            data: MediaQuery.of(context).copyWith(
              size: const Size(400, 600),
            ),
            child: child!,
          ),
        );
      },
    );

    // âœ… Directly update after selection (no confirmation popup)
    if (picked != null) {
      final startMs = DateTime(
        picked.start.year,
        picked.start.month,
        picked.start.day,
      ).millisecondsSinceEpoch.toString();

      final endMs = DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
      ).millisecondsSinceEpoch.toString();

      _updateVaction(
        context,
        {
          'vacation_start': startMs,
          'vacation_end': endMs,
        },
      );
    }
  }

  // ---------------- FIREBASE LOAD ----------------
  Future<void> loadSubscriptionAndProduct() async {
    try {
      // Load subscription
      final subSnap = await FirebaseFirestore.instance
          .collection("p_subscriptions")
          .doc(widget.subscriptionId)
          .get();

      print(subSnap);

      if (!subSnap.exists) return;

      subscriptionData = subSnap.data();
      final productId = subscriptionData?["product_id"] as String;

      print(subscriptionData);
      print(productId);

      // Load product details
      final productSnap = await FirebaseFirestore.instance
          .collection("T_products")
          .doc(productId)
          .get();

      print(productSnap);

      if (!productSnap.exists) return;
      productData = productSnap.data();

      print(productData);
      // Generate calendar blue dots
      generateFlagDates(
          startMillis:
              int.parse(subscriptionData!["start_timestamp"].toString()),
          type: subscriptionData!["type"],
          status: subscriptionData!['status']);

      setState(() {});
    } catch (e) {
      print("ðŸ”¥ Error loading subscription/product: $e");
    }
  }

  void generateFlagDates(
      {required int startMillis,
      required String type,
      required String status}) {
    blueDates.clear();
    vacationDates.clear();
    deliveredDates.clear(); // <-- GREEN DATES
    DateTime startDate = DateTime.fromMillisecondsSinceEpoch(startMillis);
    DateTime monthStart = DateTime(_currentMonth.year, _currentMonth.month, 1);
    DateTime monthEnd =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    // ------------------------------------------- // 1ï¸âƒ£ VACATION STATIC VALUES (AMBER) // -------------------------------------------
    int vacationStart = int.parse(subscriptionData!['vacation_start']);
    int vacationEnd = int.parse(subscriptionData!['vacation_end']);
    DateTime vacStart = DateTime.fromMillisecondsSinceEpoch(vacationStart);
    DateTime vacEnd = DateTime.fromMillisecondsSinceEpoch(vacationEnd);
    DateTime curr = vacStart;
    while (!curr.isAfter(vacEnd)) {
      vacationDates.add(curr);
      curr = curr.add(Duration(days: 1));
    }
    // ------------------------------------------- // 2ï¸âƒ£ NEXT DELIVERY DATE (GREEN LOGIC) // -------------------------------------------
    int nextDeliveryMillis =
        int.parse(subscriptionData!["next_delivery_date"].toString());
    DateTime nextDeliveryDate =
        DateTime.fromMillisecondsSinceEpoch(nextDeliveryMillis);
    // ------------------------------------------- // 3ï¸âƒ£ GENERATE DELIVERY PATTERN BASED ON TYPE // -------------------------------------------
    DateTime current = startDate;
    while (current.isBefore(monthEnd) || _isSameDate(current, monthEnd)) {
      if (current.isBefore(monthStart)) {
        current = current.add(Duration(days: 1));
        continue;
      }
      bool isDeliveryDay = false;
      if (type.toLowerCase() == "daily") {
        isDeliveryDay = true;
      } else if (type.toLowerCase() == "alternate") {
        isDeliveryDay = true;
      } else if (type.toLowerCase() == "every3days") {
        isDeliveryDay = true;
      } else if (type.toLowerCase() == "weekend") {
        if (current.weekday == 6 || current.weekday == 7) {
          isDeliveryDay = true;
        }
      }
      if (isDeliveryDay) {
        // -------------- GREEN (Delivered) --------------
        if (current.isBefore(nextDeliveryDate)) {
          deliveredDates.add(current);
        }
        // -------------- BLUE (Upcoming) --------------
        else {
          blueDates.add(current);
        }
      }
      // Increment based on type
      if (type.toLowerCase() == "daily") {
        current = current.add(Duration(days: 1));
      } else if (type.toLowerCase() == "alternate") {
        current = current.add(Duration(days: 2));
      } else if (type.toLowerCase() == "every3days") {
        current = current.add(Duration(days: 3));
      } else if (type.toLowerCase() == "weekend") {
        current = current.add(Duration(days: 1));
      }
    }
    print("AMBER (Vacation): $vacationDates");
    print("GREEN (Delivered): $deliveredDates");
    print("BLUE (Upcoming): $blueDates");
    setState(() {
      vacationDates = vacationDates;
      deliveredDates = deliveredDates;
      blueDates = blueDates;
    });
  }

  String formatDateFromMilliseconds(int milliseconds) {
    try {
      if (milliseconds < 0) {
        throw ArgumentError('Milliseconds cannot be negative');
      }

      DateTime date = DateTime.fromMillisecondsSinceEpoch(milliseconds);

      String month = date.month.toString().padLeft(2, '0');
      String day = date.day.toString().padLeft(2, '0');

      return '$month,$day,${date.year}';
    } catch (e) {
      print('Error formatting date: $e');
      return 'Invalid Date';
    }
  }

  // ---------------- CALENDAR HELPERS ----------------
  List<DateTime> _generateCalendarDays() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    final daysBefore = firstDay.weekday % 7;
    final daysAfter = 6 - (lastDay.weekday % 7);

    return [
      for (int i = 0; i < daysBefore; i++)
        firstDay.subtract(Duration(days: daysBefore - i)),
      for (int i = 0; i < lastDay.day; i++)
        DateTime(_currentMonth.year, _currentMonth.month, i + 1),
      for (int i = 0; i < daysAfter; i++) lastDay.add(Duration(days: i + 1)),
    ];
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final days = _generateCalendarDays();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 30,
            ),

            _buildAppBar(),
            const SizedBox(
              height: 12,
            ),
            _buildDetailsSection(
              vacationDates.length,
              blueDates.length,
              deliveredDates.length,
            ),
            const Divider(
              height: 2,
            ),
            // ---------------- CALENDAR BOX ----------------
            Container(
              width: double.infinity,
              height: 500,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // Month selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                          icon: Icon(Icons.arrow_back_ios, size: 16),
                          onPressed: () {
                            setState(() {
                              _currentMonth = DateTime(_currentMonth.year,
                                  _currentMonth.month - 1, 1);
                              regenerateForNewMonth();
                            });
                          }),
                      Text(
                        DateFormat("MMMM yyyy").format(_currentMonth),
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                          icon: Icon(Icons.arrow_forward_ios, size: 16),
                          onPressed: () {
                            setState(() {
                              _currentMonth = DateTime(_currentMonth.year,
                                  _currentMonth.month + 1, 1);
                              regenerateForNewMonth();
                            });
                          }),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Weekday row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ))
                        .toList(),
                  ),

                  // Calendar
                  Expanded(
                    child: GridView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: days.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7, childAspectRatio: 1),
                      itemBuilder: (context, index) {
                        final date = days[index];
                        final isCurrentMonth =
                            date.month == _currentMonth.month;
                        final isToday = _isSameDate(date, _today);
                        final isSelected = _isSameDate(date, _selectedDate);

                        bool isVacation =
                            vacationDates.any((d) => _isSameDate(d, date));

                        bool isDelivered =
                            deliveredDates.any((d) => _isSameDate(d, date));

                        bool isUpcoming =
                            blueDates.any((d) => _isSameDate(d, date));

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = date; // update selected
                            });
                          },
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            margin: EdgeInsets.all(3),
                            decoration: (isSelected && isCurrentMonth)
                                ? BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(8),
                                  )
                                : null,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${date.day}",
                                  style: TextStyle(
                                    color: isCurrentMonth
                                        ? Colors.black
                                        : Colors.grey,
                                    fontWeight: isToday
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    decoration: isToday
                                        ? TextDecoration.underline
                                        : null,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: isVacation
                                        ? Colors.amber
                                        : isDelivered
                                            ? Colors.green
                                            : isUpcoming
                                                ? Colors.blue
                                                : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ----------------- LEGEND -------------------
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: const [
                  //     Legend(color: Colors.amber, label: "Vacation"),
                  //     SizedBox(width: 15),
                  //     Legend(color: Colors.green, label: "Delivered"),
                  //     SizedBox(width: 15),
                  //     Legend(color: Colors.blue, label: "Upcoming"),
                  //     SizedBox(width: 15),
                  //     Legend(color: Colors.red, label: "On Hold"),
                  //   ],
                  // ),
                ],
              ),
            ),

            const Divider(
              height: 2,
            ),

            const SizedBox(
              height: 10,
            ),

            // ---------------- PRODUCT CARD ----------------
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          productData?["img"] ?? "https://picsum.photos/200",
                          height: 60,
                          width: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            productData?["title"]['en'] ?? "Product Name",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            productData?["description"] ??
                                "Product description",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      Spacer(),
                      Text(
                        "â‚¹${productData?["price"] ?? 120}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection(
      int vacationDatesCount, int upCommingdaysCount, int deliveredDatesCount) {
    if (subscriptionData == null) {
      return const SizedBox(
        height: 150,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'SUBID: ',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'SUB1000007',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  )
                ],
              ),
              Row(
                children: [
                  Text(
                    'Start Date: ',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  Text(
                    '${formatDateFromMilliseconds(int.parse(subscriptionData!['start_timestamp'] as String))}',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  )
                ],
              )
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CountLegend(
                  color: Colors.amber,
                  label: "Vacation",
                  count: vacationDatesCount),
              CountLegend(
                  color: Colors.green,
                  label: "Delivered",
                  count: deliveredDatesCount),
              CountLegend(
                  color: Colors.blue,
                  label: "Upcoming",
                  count: upCommingdaysCount),
              CountLegend(color: Colors.red, label: "On Hold", count: 0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 70,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: Offset(0, 3),
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
              onPressed: () {
                Get.back();
              },
              icon: Icon(
                Icons.chevron_left_outlined,
                size: 30,
              )),
          Text(
            'My Calender',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          GestureDetector(
            onTap: _selectVacationDates,
            child: Container(
              width: 110,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.brown, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.calendar_month_sharp,
                    color: Colors.white,
                  ),
                  Text(
                    'Set Vacation',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w400),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // regenerate dots when month changes
  void regenerateForNewMonth() {
    if (subscriptionData != null) {
      generateFlagDates(
          startMillis:
              int.parse(subscriptionData!["start_timestamp"].toString()),
          type: subscriptionData!["type"],
          status: subscriptionData!['status']);
    }
  }
}

class CountLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  const CountLegend(
      {required this.color, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 23,
          height: 23,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.9), // Darker bottom
                color.withValues(alpha: 0.6), // Lighter top
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                offset: Offset(0, 2),
                blurRadius: 3,
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.7),
                offset: Offset(-1, -1),
                blurRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Text('$count',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: Colors.black),
        ),
      ],
    );
  }
}

class Legend extends StatelessWidget {
  final Color color;
  final String label;
  const Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
