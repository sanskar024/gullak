import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

import '../utils/app_colors.dart';
import 'expandable_item_card2.dart';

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

        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {

            },
          ),
        ],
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
           orderTrackingForSTream(height, width, widget.order['id'], currentstep),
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
                SizedBox(width: width*0.02,),
                Icon(Icons.copy,color:Color.fromRGBO(51, 51, 51, 1),size: height*0.018,)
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
              Text('Price (${(widget.order['products'] as Map).length} items )', textAlign: TextAlign.left, style: TextStyle(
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
                    Text('₹${widget.order['origin_price']-10}',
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
                'Platform fee',
                style: TextStyle(
                    decoration: TextDecoration.underline,
                    fontSize: height*0.016,
                    height: 1
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 13),
                child: Text('₹10', textAlign: TextAlign.left, style: TextStyle(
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
                Text('₹${widget.order['origin_price']}',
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
  Widget orderTrackingForSTream(height,width,orderId,currentStep)
  {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('p_orders')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return CircularProgressIndicator();

        final orders = snapshot.data!['orders'] as List<dynamic>;
        final matchedOrder = orders.firstWhere(
              (o) => o['id'] == orderId,
          orElse: () => null,
        );

       // if (matchedOrder == null) return Text("Order not found");

        final orderStatus = matchedOrder['order_status'];
        final subStatus = matchedOrder['subStatus'];

        var currentStep = getStepFromStatus(orderStatus, subStatus);
        currentStep+=1;


        return _buildOrderTracking(height, width, context, currentStep);
      },
    );
  }
}