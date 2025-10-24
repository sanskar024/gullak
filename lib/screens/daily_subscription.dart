import 'package:cluckandegg/screens/cart_wallet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/product_details.dart';
import 'package:cluckandegg/screens/weekly_twice_subsrciption.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';
import 'CheckOutScreen.dart';

class DailySubscription extends StatefulWidget
{
  final Map<String, dynamic> product;

  DailySubscription({required this.product});
  @override
  State<DailySubscription> createState() => _DailySubscriptionState();
}

class _DailySubscriptionState extends State<DailySubscription> {

  var startDate="".obs;
  var endDate="".obs;
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: height * 0.03),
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

      // 🔹 Keep scrollable content
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(thickness: 0.3, height: 1),
            SubscriptionProduct(product: widget.product),
            SizedBox(height: height * 0.01),
            SubscriptionType(height: height, width: width, product: widget.product),
            SizedBox(height: height * 0.01),
            BuildDates(height: height, width: width, startDate: startDate, endDate: endDate,
              product: widget.product,),
          //  SizedBox(height: height * 0.01),
          //  BuildQuantity(context, height, width),
            SizedBox(height: height * 0.1), // extra space so bottom widget not overlapped
          ],
        ),
      ),

      // 🔹 Sticky bottom Delivery Summary
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: DeliverySummaryWidget(product: widget.product,),
      ),
    );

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
  Widget BuildQuantity(context,height,width)
  {
    return Container(
      width: width,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14,24,14,24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader2("Select Quantity for day"),
            SizedBox(height: height*0.02,),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Friday', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(25, 25, 25, 1),
                    fontFamily: 'Inter',
                    fontSize: 12,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.normal,
                    height: 1
                ),),
                Spacer(),
                QuantitySelector(initialQuantity: 1,)
              ],
            )

          ],
        ),
      ),
    );
  }
}
class CustomCalendar extends StatelessWidget {
  final int selectedDate;
  final int totalDays;
  final String month;
  final String year;

  const CustomCalendar({
    Key? key,
    required this.selectedDate,
    this.totalDays = 31,
    this.month = "July",
    this.year = "2025",
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double cellWidth = (screenWidth - 48) / 7; // 7 days in a week, 24px padding on both sides

    return Container(
      decoration: BoxDecoration(
        border : Border.all(color:  Color.fromRGBO(232, 232, 232, 1)),
        borderRadius: BorderRadius.circular(10)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text('Start date', textAlign: TextAlign.left, style: TextStyle(
                    color: Color.fromRGBO(51, 51, 51, 1),
                    fontFamily: 'Inter',
                    fontSize: 15,
                    letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                    fontWeight: FontWeight.bold,
                    height: 1
                ),)
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  decoration: BoxDecoration(

                  ),
                  padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: <Widget>[
                      Text('July 2025', textAlign: TextAlign.left, style: TextStyle(
                          color: Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'DM Sans',
                          fontSize: 12,
                          letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1
                      ),), SizedBox(width : 12),
                      Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            borderRadius : BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(4),
                              bottomLeft: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                            color : Color.fromRGBO(239, 239, 239, 1),
                          ),
                          child: Stack(
                              children: <Widget>[
                                Positioned(
                                    top: 1,
                                    left: 2,
                                    child: Icon(Icons.chevron_right)
                                ),
                              ]
                          )
                      ),

                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Days of the week row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("S", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("M", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("T", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("W", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("T", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("F", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                Text("S", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Calendar Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Wrap(
              spacing: 1,
              runSpacing: 16,
              children: List.generate(totalDays, (index) {
                int date = index + 1;
                bool isSelected = date == selectedDate;
                bool isCompleted = date < selectedDate;

                return Container(
                  width: cellWidth,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    date.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: isSelected ? 'DM Sans' : 'Inter',
                      fontWeight: FontWeight.normal,
                      height: 1,
                      color: isSelected
                          ? const Color(0xFFF9F9F9)
                          : isCompleted
                          ?   Color.fromRGBO(178, 178, 178, 1)
                          : const Color(0xFF333333), // default
                    ),
                  ),
                );
              }),
            ),
          ),


          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class BuildDates extends StatefulWidget {
  final double height;
  final double width;
  final RxString startDate;
  final RxString endDate;
  final Map<String, dynamic> product;

  const BuildDates({super.key, required this.height, required this.width
    ,required this.startDate,required this.endDate,required this.product});

  @override
  State<BuildDates> createState() => _BuildDatesState();
}

class _BuildDatesState extends State<BuildDates> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _enddateController = TextEditingController();

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      if(controller==_dateController)
        widget.startDate.value= "${picked.day}/${picked.month}/${picked.year}";
      else
        widget.endDate.value= "${picked.day}/${picked.month}/${picked.year}";

      controller.text = DateFormat('EEE, MMM d').format(picked);
    }
  }
  Future<void> _pickTime() async {
    final TimeOfDay? picked =
    await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
        _timeController.text = DateFormat('hh:mm a').format(dt);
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
                      icon: const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      onPressed: () => _pickDate(_dateController),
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

                    // When focused (change color here 👇)
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:  BorderSide(color: AppColors.primaryGreen, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.02),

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

                    // When focused (change color here 👇)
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

              // Time text
              Text(
                'Time',
                style: TextStyle(
                  color: const Color(0xFF343434),
                  fontSize: height * 0.016,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: width * 0.11), // <-- make aligned with date field

              // Time field
              Expanded(
                child: TextField(
                  controller: _timeController,
                  readOnly: false, // allow manual entry
                  decoration: InputDecoration(
                    hintText: "00:00 AM",
                    hintStyle: TextStyle(
                      fontSize: height * 0.016,
                      color: Colors.grey,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: height * 0.012,
                      horizontal: width * 0.03,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.access_time_filled_rounded,
                          size: 18, color: Colors.grey),
                      onPressed: _pickTime,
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

                    // When focused (change color here 👇)
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:  BorderSide(color: AppColors.primaryGreen, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DeliverySummaryWidget extends StatelessWidget {
  final Map<String, dynamic> product;
  const DeliverySummaryWidget({super.key,required this.product});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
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
          // 🔹 Top Section: Delivery Info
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
                    border: Border.all(color: const Color(0xFF0B9061), width: 1),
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
                      'assets/icons/van.svg', // 🔸 dummy SVG path
                      width: width * 0.05,
                      height: width * 0.05,
                      color: const Color(0xFF0B9061),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.04),
                // Delivery Info Column
                Expanded(
                  child: Column(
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
                              'Home, GR homes, 23/12, Bengaluru, KARNATAKA 560068, India',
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
                            onTap: ()
                            {
                              showBottomPopup(context,height,width);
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
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Bottom Section: Price + Subscribe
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${product['price']}',
                    //  product['price'].toString(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: width * 0.045,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'MRP',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: width * 0.03,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(width: width * 0.02),
                        Text(
                          '₹15,099',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: width * 0.03,
                            fontWeight: FontWeight.w400,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Colors.white
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Subscribe Info
                InkWell(
                  onTap: ()
                  {
                    Get.to(()=>CartWallet());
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
                      Text(
                        'From Wed, Sep 03 2025',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: width * 0.03,
                          fontWeight: FontWeight.w400,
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
}


