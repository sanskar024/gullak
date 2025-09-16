import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluckandegg/screens/product_details.dart';
import 'package:cluckandegg/screens/weekly_twice_subsrciption.dart';

import '../utils/app_colors.dart';

class DailySubscription extends StatefulWidget
{
  final Map<String, dynamic> product;

  DailySubscription({required this.product});
  @override
  State<DailySubscription> createState() => _DailySubscriptionState();
}

class _DailySubscriptionState extends State<DailySubscription> {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
        backgroundColor: Color(	0xFFF0F0F0),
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
              Text('Select Plan', textAlign: TextAlign.left, style: GoogleFonts.inter(
                  color: Color.fromRGBO(25, 25, 25, 1),
                  fontSize: height*0.022,
                  letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                  fontWeight: FontWeight.w500,
                  height: 1
              ),),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SvgPicture.asset("assets/images/home/search.svg",color: Colors.black,height: 23,),
              )
            ],
          ),


        ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           Divider(thickness: 0.3,height: 1,),
           SubscriptionProduct(product: widget.product,),
           SizedBox(height: height*0.01,),
           SubscriptionType(
             height: height,
             width: width, product: widget.product,
           ),
           SizedBox(height: height*0.01,),
           BuildDates(context,height,width),
           SizedBox(height: height*0.01,),
           BuildQuantity(context, height, width),

           SizedBox(height: height*0.02,),
           AddToCartButtonSection(
             height: MediaQuery.of(context).size.height,
             width: MediaQuery.of(context).size.width,
             price:  '₹${widget.product['price']}',
             mrp:  (widget.product['strike_price']!=null) ?
             '₹${widget.product['strike_price']}' : 'null',
             buttonText: 'Confirm Order',
             onTap: () {
               // Add to cart logic here
             },
           ),
        
         ],
        ),
      )
    );
  }
  Widget  BuildDates(context,height,width)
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
  }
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
