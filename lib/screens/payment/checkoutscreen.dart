import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/controllers/auth_controller.dart';
import 'package:cluckandegg/screens/addressing/add_new_address.dart';
import 'package:cluckandegg/screens/carts/cart_wallet.dart';
import 'package:cluckandegg/screens/carts/cart_screen.dart';
import 'package:cluckandegg/screens/orders/expandble_item_card.dart';
import 'package:cluckandegg/screens/payment/payment_sucess_screen.dart';
import 'package:cluckandegg/widgets/add_money_wallet.dart';
import 'package:cluckandegg/widgets/missing_details_entry_popup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cluckandegg/screens/login/signup_screen_email.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/payment_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/snackbar.dart';

import 'package:lottie/lottie.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../addressing/otp_screen.dart';

class CheckoutScreen extends StatefulWidget {
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String selectedOption = 'Store Wallet';

  final cartController = Get.find<CartController>();
  bool firsttime = true;
  final paymentController = Get.find<PaymentController>();

  @override
  initState() {
    super.initState();
    selectedOptions();
  }

  void selectedOptions() async {
    final wallet = await FirebaseFirestore.instance
        .collection('wallets')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .get();
    final balanceData = wallet.data();
    final balance = balanceData?['balance'] ?? 0.0;

    if (balance >= cartController.finaltotalPrice.value) {
      selectedOption = 'Store Wallet';
    } else {
      selectedOption = 'Pay Online';
    }
  }

  @override
  Widget build(BuildContext context) {
    paymentController.printDefaultStatusData();
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    print("adress ${paymentController.addressList}");
    print("${FirebaseAuth.instance.currentUser?.uid}");

    paymentController.getDefaultAddress();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'Check out',
          textAlign: TextAlign.left,
          style: GoogleFonts.playfairDisplay(
              color: Color.fromRGBO(25, 25, 25, 1),
              fontSize: 24,
              letterSpacing:
                  0 /*percentages not used in flutter. defaulting to zero*/,
              fontWeight: FontWeight.bold,
              height: 1),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: height * 0),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Divider(color: Colors.black.withOpacity(0.2), thickness: 0.7),
                _buildChooseAddress(context, height, width),
                SizedBox(height: height * 0.01),
                _buildplus20(height, width, context),
                SizedBox(height: height * 0.02),
                PriceSummary2(),
                SizedBox(height: height * 0.02),
                _buildPaymentOptions(height, width, context),
                SizedBox(height: height * 0.1),
              ],
            ),
          ),

          // Fixed at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white, // or match your background
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -4), // shadow upwards
                  ),
                ],
              ),
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ProceedToBuySection2(
                    paymentMethod: selectedOption,
                  )),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPaymentOptions(height, width, context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('p_cod_settings')
          .doc('cod')
          .snapshots(),
      builder: (context, snapshot) {
        bool showCOD = true;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null && data.containsKey('enabled')) {
            showCOD = data['enabled'] == true;
          } else {
            showCOD = true; // show COD if key missing
          }
        }

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),
              bottom: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 15, top: 8, bottom: 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Method',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RadioListTile<String>(
                      value: 'Store Wallet',
                      groupValue: selectedOption,
                      onChanged: (value) {
                        final double finalPrice =
                            cartController.finaltotalPrice.value.toDouble();
                        final double walletBalance =
                            paymentController.walletBalance.value;

                        if (walletBalance < finalPrice) {
                          final double addAmount =
                              (cartController.finaltotalPrice.value -
                                      paymentController.walletBalance.value)
                                  .abs();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => AddMoneyPopup2(
                              defaultAmount: addAmount,
                            ),
                          );
                        }

                        setState(() {
                          selectedOption = value!;
                          print('Selected Payment Option: $selectedOption');
                          paymentController.paymentType = selectedOption;
                        });
                      },
                      activeColor: Theme.of(context).primaryColor,
                      title: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Store Wallet',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 4),
                                StreamBuilder<DocumentSnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('wallets')
                                      .doc(FirebaseAuth
                                          .instance.currentUser!.uid)
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    // Loading state
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return Text(
                                        '₹0',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: const Color(0xFF111111),
                                          fontSize: width * 0.07,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      );
                                    }

                                    // Error state
                                    if (snapshot.hasError) {
                                      return Text(
                                        '₹0',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: const Color(0xFF111111),
                                          fontSize: width * 0.07,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      );
                                    }

                                    // Get balance
                                    double balance = 0.0;
                                    if (snapshot.hasData &&
                                        snapshot.data != null &&
                                        snapshot.data!.exists) {
                                      final data = snapshot.data!.data()
                                          as Map<String, dynamic>?;
                                      if (data != null &&
                                          data['balance'] != null) {
                                        balance = (data['balance'] is int)
                                            ? (data['balance'] as int)
                                                .toDouble()
                                            : (data['balance'] as double);
                                      }
                                    }

                                    return Text(
                                      '₹${balance.toStringAsFixed(0)}',
                                      style: GoogleFonts.nunitoSans(
                                        color: const Color(0xFF111111),
                                        fontSize: width * 0.03,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),

                          // 🟩 Right Text: Add Money
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                final double addAmount = (cartController
                                            .finaltotalPrice.value -
                                        paymentController.walletBalance.value)
                                    .abs();
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => AddMoneyPopup2(
                                    defaultAmount: addAmount,
                                  ),
                                );
                              },
                              child: Align(
                                alignment: Alignment.topRight,
                                child: Text(
                                  'Add Money',
                                  style: GoogleFonts.nunitoSans(
                                    color: Theme.of(context).primaryColor,
                                    fontSize: width * 0.032,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    RadioListTile<String>(
                      value: 'Pay Online',
                      groupValue: selectedOption,
                      onChanged: (value) {
                        setState(() {
                          selectedOption = value!;
                          print('Selected Payment Option: $selectedOption');
                          paymentController.paymentType = selectedOption;
                        });
                      },
                      activeColor: Theme.of(context).primaryColor,
                      title: Text(
                        'Pay Online',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),

                    // ✅ Show COD only if enabled or missing
                    if (showCOD)
                      RadioListTile<String>(
                        value: 'Cash On Delivery',
                        groupValue: selectedOption,
                        onChanged: (value) {
                          setState(() {
                            selectedOption = value!;
                            print('Selected Payment Option: $selectedOption');
                            paymentController.paymentType = selectedOption;
                          });
                        },
                        activeColor: Theme.of(context).primaryColor,
                        title: Text(
                          'Cash On Delivery',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildplus20(height, width, context) {
    var size = height * 0.07;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),
          bottom: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),
        ),
      ),
      child: ExpandableItemCard(),
    );
  }

  Widget _buildChooseAddress(context, height, width) {
    var isSelected = true;

    return Obx(
      () => Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
          child: (paymentController.addressList.isEmpty)
              ? Container(
                  width: width,
                  margin: EdgeInsets.all(11), // adjust as needed
                  padding: EdgeInsets.all(12), // optional inner padding
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Color.fromRGBO(231, 231, 231, 1),
                        width: 1), // border
                    borderRadius: BorderRadius.circular(12), // rounded corners
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shipping Address',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Color.fromRGBO(13, 13, 13, 1),
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      InkWell(
                        onTap: () {
                          Get.to(() => AddAdressScreen());
                        },
                        child: Container(
                          width: width * 0.8,
                          padding: EdgeInsets.symmetric(
                              vertical: 12, horizontal: 20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Add Address',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Container(
                  width: width,
                  margin: EdgeInsets.all(11), // adjust as needed
                  padding: EdgeInsets.all(12), // optional inner padding
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.grey.shade300, width: 1), // border
                    borderRadius: BorderRadius.circular(12), // rounded corners
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shipping Address',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Color.fromRGBO(13, 13, 13, 1),
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                        child: Column(children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    paymentController
                                            .defaultAddress.value?.name ??
                                        " ",
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    style: TextStyle(
                                        color: Color.fromRGBO(25, 25, 25, 1),
                                        fontFamily: 'regular',
                                        fontSize: height * 0.02,
                                        letterSpacing:
                                            0 /*percentages not used in flutter. defaulting to zero*/,
                                        fontWeight: FontWeight.w600,
                                        height: 1),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(7),
                                        color: Colors.black.withOpacity(0.06)),
                                    child: Obx(
                                      () => Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          paymentController.defaultAddress.value
                                                  ?.addresstype ??
                                              "Home",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color:
                                                  Color.fromRGBO(25, 25, 25, 1),
                                              fontFamily: 'regular',
                                              fontSize: height * 0.015,
                                              letterSpacing:
                                                  0 /*percentages not used in flutter. defaulting to zero*/,
                                              fontWeight: FontWeight.normal,
                                              height: 1),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Spacer(),
                              /*  InkWell(
                         onTap: ()
                         {
                         /*  Navigator.push(
                             context,
                             MaterialPageRoute(
                               builder: (context) => AddAdressScreen(
                                 addressModel: paymentController.defaultAddress.value,
                                 index: paymentController.defaultAddressIndex.value,
                               ),
                             ),
                           );*/
                         },
                         child: Row(
                           mainAxisAlignment: MainAxisAlignment.start,
                           children: [
                             SvgPicture.asset("assets/images/edit.svg",height: 15,),
                             SizedBox(width: 8,),
                             Text('Edit', textAlign: TextAlign.center, style: TextStyle(
                                 color: Color.fromRGBO(25, 25, 25, 1),
                                 fontFamily: 'regular',
                                 fontSize:12,
                                 letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                 fontWeight: FontWeight.normal,
                                 height: 1
                             ),),
                           ],
                         ),
                       )*/
                            ],
                          ),
                          SizedBox(
                            height: height * 0.014,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${paymentController.defaultAddress.value?.houseNo ?? " "} ,${paymentController.defaultAddress.value?.street ?? " "}, ${paymentController.defaultAddress.value?.landmark ?? ' '} ,${paymentController.defaultAddress.value?.city ?? " "},\n${paymentController.defaultAddress.value?.state ?? " "} ,${paymentController.defaultAddress.value?.pincode ?? " "} ,India, ',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      color: Color.fromRGBO(76, 76, 76, 1),
                                      fontFamily: 'regular',
                                      fontSize: height * 0.015,
                                      letterSpacing:
                                          0 /*percentages not used in flutter. defaulting to zero*/,
                                      fontWeight: FontWeight.normal,
                                      height: 1),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: height * 0.008,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Phone number  : ${paymentController.defaultAddress.value?.phone ?? " "} ',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    color: Color.fromRGBO(76, 76, 76, 1),
                                    fontFamily: 'regular',
                                    fontSize: height * 0.015,
                                    letterSpacing:
                                        0 /*percentages not used in flutter. defaulting to zero*/,
                                    fontWeight: FontWeight.normal,
                                    height: 1),
                              )
                            ],
                          ),
                          SizedBox(
                            height: height * 0.01,
                          ),
                          InkWell(
                            onTap: () {
                              showBottomPopup(context, height, width);
                            },
                            child: Container(
                              width: width * 0.85,
                              padding: EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: Color.fromRGBO(231, 231, 231, 1),
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'Change Shipping Address',
                                  style: TextStyle(
                                    color: Color.fromRGBO(109, 109, 109, 1),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          )
                        ]),
                      ),
                    ],
                  ),
                )
          /*Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Padding(
               padding: const EdgeInsets.all(10.0),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.start,
                 children: [
                   Text('Choose address', textAlign: TextAlign.center, style: GoogleFonts.inter(
                       color: Color.fromRGBO(25, 25, 25, 1),
                       fontSize: 16,
                       letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                       fontWeight: FontWeight.normal,
                       height: 1
                   ),),
                   Spacer(),
                   Text('Add address', textAlign: TextAlign.center, style: GoogleFonts.inter(
                       color: Color.fromRGBO(11, 144, 97, 1),
                       fontSize: 14,
                       letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                       fontWeight: FontWeight.normal,
                       height: 1
                   ),),

                 ],
               ),
             ),
             Padding(
               padding: const EdgeInsets.only(left:4,right: 10),
               child: Container(
                 //width: width*0.9,
                 // height: height*0.146,
                 decoration: BoxDecoration(
                    color:  Color.fromRGBO(241, 253, 249, 1),
                 ),
                 child: Padding(
                   padding: const EdgeInsets.fromLTRB(0,10,0,15),
                   child: Column(
                     children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           Container(
                             width: width*0.1,
                             height: height*0.027,
                             decoration: BoxDecoration(
                               shape: BoxShape.circle,
                               color: Colors.white,
                               border: Border.all(color: Colors.green, width: 2),
                             ),
                             child: isSelected
                                 ? Center(
                               child: Container(
                                 width: height*0.05,
                                 height: height*0.015,
                                 decoration: BoxDecoration(
                                    color : Color.fromRGBO(11, 144, 97, 1),
                                   shape: BoxShape.circle,
                                 ),
                               ),
                             )
                                 : null,
                           ),
                           SizedBox(width: width*0.02,),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.start,
                             children: [
                               Text('Home', textAlign: TextAlign.center, style: TextStyle(
                                   color: Color.fromRGBO(25, 25, 25, 1),
                                   fontFamily: 'regular',
                                   fontSize: height*0.02,
                                   letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                   fontWeight: FontWeight.w600,
                                   height: 1
                               ),),

                             ],
                           ),
                           Spacer(),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.start,
                             children: [
                               SvgPicture.asset("assets/images/edit.svg",height: 15,),
                               SizedBox(width: 8,),
                               Text('Edit', textAlign: TextAlign.center, style: TextStyle(
                                   color: Color.fromRGBO(25, 25, 25, 1),
                                   fontFamily: 'regular',
                                   fontSize:12,
                                   letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                   fontWeight: FontWeight.normal,
                                   height: 1
                               ),),
                             ],
                           )



                         ],
                       ),
                       SizedBox(height: height*0.014,),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           SizedBox(width: width*0.12,),
                           Text('GR homes, 23/12,  Bengaluru, BENGALURU,\nKARNATAKA 560068 India, ', textAlign: TextAlign.left, style: TextStyle(
                               color: Color.fromRGBO(76, 76, 76, 1),
                               fontFamily: 'regular',
                               fontSize: height*0.015,
                               letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                               fontWeight: FontWeight.normal,
                               height: 1
                           ),)
                         ],
                       ),
                       SizedBox(height: height*0.008,),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           SizedBox(width: width*0.12,),
                           Text('Phone number  : 9012890134 ', textAlign: TextAlign.left, style: TextStyle(
                               color: Color.fromRGBO(76, 76, 76, 1),
                               fontFamily: 'regular',
                               fontSize: height*0.015,
                               letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                               fontWeight: FontWeight.normal,
                               height: 1
                           ),)
                         ],
                       ),


                     ],
                   ),
                 ),

               ),
             ),
             SizedBox(height: 10,),
             Padding(
               padding: const EdgeInsets.only(right: 10,left: 4),
               child: Container(
                 //width: width*0.9,
                 // height: height*0.146,
                 decoration: BoxDecoration(
                  // color:  Color.fromRGBO(241, 253, 249, 1),
                 ),
                 child: Padding(
                   padding: const EdgeInsets.fromLTRB(0,10,0,15),
                   child: Column(
                     children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           Container(
                             width: width*0.1,
                             height: height*0.027,
                             decoration: BoxDecoration(
                               shape: BoxShape.circle,
                               color: Colors.white,
                               border: Border.all(color: Colors.green, width: 2),
                             ),
                             child: (isSelected==false)
                                 ? Center(
                               child: Container(
                                 width: height*0.05,
                                 height: height*0.015,
                                 decoration: BoxDecoration(
                                   color : Color.fromRGBO(11, 144, 97, 1),
                                   shape: BoxShape.circle,
                                 ),
                               ),
                             )
                                 : null,
                           ),
                           SizedBox(width: width*0.02,),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.start,
                             children: [
                               Text('Others', textAlign: TextAlign.center, style: TextStyle(
                                   color: Color.fromRGBO(25, 25, 25, 1),
                                   fontFamily: 'regular',
                                   fontSize: height*0.02,
                                   letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                   fontWeight: FontWeight.w600,
                                   height: 1
                               ),),
                               SizedBox(width: 7,),
                               Container(
                                 decoration: BoxDecoration(
                                     borderRadius: BorderRadius.circular(7),
                                     color: Colors.black.withOpacity(0.06)
                                 ),
                                 child:Padding(
                                   padding: const EdgeInsets.all(8.0),
                                   child: Text('Home', textAlign: TextAlign.center, style: TextStyle(
                                       color: Color.fromRGBO(25, 25, 25, 1),
                                       fontFamily: 'regular',
                                       fontSize: height*0.015,
                                       letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                       fontWeight: FontWeight.normal,
                                       height: 1
                                   ),),
                                 ),
                               ),


                             ],
                           ),
                           Spacer(),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.start,
                             children: [
                               SvgPicture.asset("assets/images/edit.svg",height: 15,),
                               SizedBox(width: 8,),
                               Text('Edit', textAlign: TextAlign.center, style: TextStyle(
                                   color: Color.fromRGBO(25, 25, 25, 1),
                                   fontFamily: 'regular',
                                   fontSize:12,
                                   letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                   fontWeight: FontWeight.normal,
                                   height: 1
                               ),),
                             ],
                           )



                         ],
                       ),
                       SizedBox(height: height*0.014,),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           SizedBox(width: width*0.12,),
                           Text('GR homes, 23/12,  Bengaluru, BENGALURU,\nKARNATAKA 560068 India, ', textAlign: TextAlign.left, style: TextStyle(
                               color: Color.fromRGBO(76, 76, 76, 1),
                               fontFamily: 'regular',
                               fontSize: height*0.015,
                               letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                               fontWeight: FontWeight.normal,
                               height: 1
                           ),)
                         ],
                       ),
                       SizedBox(height: height*0.008,),
                       Row(
                         mainAxisAlignment: MainAxisAlignment.start,
                         children: [
                           SizedBox(width: width*0.12,),
                           Text('Phone number  : 9012890134 ', textAlign: TextAlign.left, style: TextStyle(
                               color: Color.fromRGBO(76, 76, 76, 1),
                               fontFamily: 'regular',
                               fontSize: height*0.015,
                               letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                               fontWeight: FontWeight.normal,
                               height: 1
                           ),)
                         ],
                       ),


                     ],
                   ),
                 ),

               ),
             ),
           ],
         ),*/
          ),
    );
  }
}

class ProceedToBuySection2 extends StatefulWidget {
  final String paymentMethod;

  ProceedToBuySection2({required this.paymentMethod});

  @override
  State<ProceedToBuySection2> createState() => _ProceedToBuySection2State();
}

class _ProceedToBuySection2State extends State<ProceedToBuySection2> {
  Razorpay _razorpay = Razorpay();
  bool _isLoading = false;

//  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  final paymentController = Get.find<PaymentController>();
  final cartController = Get.find<CartController>();
  final authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          color: AppColors.white,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Amount to pay',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF4C4C4C) /* Black-70 */,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        /* Text(
                        '₹${controller.totalwithDiscount}',
                        style: TextStyle(
                          color: AppColors.mediumText,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 14,
                        ),
                      ),*/
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '₹${controller.finaltotalPrice}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () async {
                        bool haveDetails =
                            await authController.checkHaveUserDetails();
                        if (!haveDetails) {
                          Get.to(MissingDetailsEntryPopup());
                          return;
                        } else {
                          final double finalPrice =
                              cartController.finaltotalPrice.value.toDouble();

                          if (paymentController.addressList.isNotEmpty) {
                            try {
                              if (widget.paymentMethod == 'Pay Online') {
                                _openCheckout(
                                    cartController.finaltotalPrice.value);
                              } else if (widget.paymentMethod ==
                                  'Store Wallet') {
                                await makePaymentThroughWallet(finalPrice);
                              } else {
                                await _openCOD();
                              }
                            } catch (e) {
                              snackBarMsg("Payment failed: $e");
                            }
                          } else {
                            snackBarMsg("Please Add Your Address ");
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Proceed to Buy',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }

  Future<void> _openCOD() async {
    var user = await FirebaseAuth.instance.currentUser?.uid;
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(user).get();

    final emailFromDb = userDoc.data()?['email'] ?? '';
    String otp = await paymentController.generateOTP();
    DateTime expiryAsDateTime = paymentController.getExpiryTime();
    String expiry = paymentController.getExpiryTime().toIso8601String();
    paymentController.sendOtpToEmail(
      email: emailFromDb ?? '',
      passcode: otp,
      expiryTime: expiry,
    );

    Get.to(() => OtpScreen(uid: user!));

    paymentController.storeOtp(user!, otp, expiryAsDateTime);
  }

  Future<void> makePaymentThroughWallet(double finalPrice) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      Get.snackbar(
        'Payment Error',
        'User not logged in.',
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // 🔹 Show loading popup with Lottie animation
      Get.dialog(
        Dialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset('assets/animations/shopping_cart.json',
                    width: 120),
                const SizedBox(height: 16),
                const Text(
                  "Processing your order",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );

      final walletRef =
          FirebaseFirestore.instance.collection('wallets').doc(uid);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(walletRef);

        if (!snapshot.exists) {
          throw Exception("Wallet not found.");
        }

        final data = snapshot.data();
        final currentBalance = (data?['balance'] ?? 0).toDouble();

        if (currentBalance < finalPrice) {
          snackBarMsg(
            "Insufficient Wallet Balance. Please add funds or Try another payment option.",
          );
          throw Exception("Insufficient balance");
        }

        final newBalance = currentBalance - finalPrice;

        // Update wallet balance safely
        transaction.update(walletRef, {'balance': newBalance});
      });

      // ✅ Place order after wallet deduction
      final order = await paymentController.placeOrder(context);
      final realorder =
          await paymentController.getOrderWithProducts(order?['id']);

      // // 🔹 Stop loading popup
      Get.back();

      if (realorder != null) {
        Get.to(() => PaymentSuccessScreen(order: realorder));
      } else {
        snackBarMsg("Something went wrong, please try again.");
      }
    } catch (e) {
      // 🔹 Ensure popup is closed on error
      if (Get.isDialogOpen ?? false) Get.back();
      snackBarMsg("Wallet payment failed: ${e.toString()}");
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/animations/shopping_cart.json', width: 120),
              const SizedBox(height: 16),
              const Text(
                "Processing your payment...",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    var order = await paymentController.placeOrder(context);
    var realorder = await paymentController.getOrderWithProducts(order?['id']);

    Get.back();
    if (realorder != null) {
      setState(() {
        _isLoading = false;
      });
      Get.to(() => PaymentSuccessScreen(order: realorder));
    } else {
      setState(() {
        _isLoading = false;
      });
    }

    print('Payment Success: ${response.paymentId}');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Do something on error
    print('Payment Error: ${response.code} - ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when external wallet is selected
    print('External Wallet: ${response.walletName}');
  }
  //rzp_live_RQdbCRwwVpL1ZG	0x4KIDNXuzt6nNqKVIonlInJ

  void _openCheckout(int amount) {
    final razorpayKey = dotenv.env['ROZORPAY_KEY'];
    final razorpayName = dotenv.env['ROZORPAY_NAME'];
    final razorpayDescription = dotenv.env['ROZORPAY_DESCRIPTION'];
    print(razorpayKey);
    print(razorpayName);
    print(razorpayDescription);

    var options = {
      'key': razorpayKey,
      'amount': (amount * 100).toInt(), // amount in paise
      'name': razorpayName,
      'description': razorpayDescription,
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}

class PriceSummary2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("pricing_details")
          .doc("pricing")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("⚠️ No pricing details found"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;

        // Platform fee (commented intentionally — don’t remove)
        var platformFee = data["platform_fee"]["fee"] ?? 0;
        var platformStatus = data["platform_fee"]["status"] ?? false;
        platformFee = 0;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('shipping_rules')
              .where('is_active', isEqualTo: true)
              .snapshots(),
          builder: (context, shippingSnapshot) {
            if (shippingSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!shippingSnapshot.hasData ||
                shippingSnapshot.data!.docs.isEmpty) {
              return const Center(child: Text(""));
            }

            // Determine applicable rule
            final totalPrice = controller.totalPrice;
            num shippingFee = 0;
            num? strikedFee;

            for (var doc in shippingSnapshot.data!.docs) {
              final rule = doc.data() as Map<String, dynamic>;
              final min = rule['min_price'] ?? 0;
              final max = rule['max_price'] ?? 0;
              final charge = rule['shipping_charge'] ?? 0;

              if (totalPrice >= min && totalPrice <= max) {
                shippingFee = charge;
                break;
              }
            }

            // If no rule matched → Free
            final isFree = shippingFee == 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.black.withOpacity(0.2),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.fromLTRB(1, 16, 1, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Price Details',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),

                            _buildPriceRow(
                              'Price (${controller.cartItems.length} items)',
                              '₹${controller.totalPrice}',
                              null,
                            ),

                            // ✅ Promo Discount
                            (controller.isfirstCoupnApplied.value ||
                                    controller.issecondCouponApplied.value)
                                ? Column(
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Text(
                                            'Promo Discount',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 11,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            controller.totalcouponvalue.value
                                                .toString(),
                                            style: const TextStyle(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),

                            const SizedBox(height: 8),

                            // ✅ Dynamic Shipping Fee from shipping_rules
                            _buildPriceRow(
                              'Shipping fee',
                              isFree ? '' : '₹$shippingFee',
                              isFree ? 'Free' : null,
                              isUnderlined: false,
                            ),

                            const SizedBox(height: 12),
                            DashedDivider(),
                            const SizedBox(height: 12),
                            _buildPriceRow(
                              'TOTAL AMOUNT',
                              '₹${controller.finaltotalPrice}',
                              null,
                              isTotal: true,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPriceRow(
    String label,
    String value1,
    String? value2, {
    bool isUnderlined = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : null,
            fontSize: isTotal ? 14 : 12,
          ),
        ),
        Row(
          children: [
            if (value1.isNotEmpty)
              Text(
                value1,
                style: TextStyle(
                  decoration: (label == "Shipping fee") ? null : null,
                  fontWeight: isTotal ? FontWeight.bold : null,
                  fontSize: isTotal ? 16 : 14,
                  color: (label == "Discount" || label == "TOTAL AMOUNT")
                      ? const Color.fromRGBO(11, 144, 97, 1)
                      : Colors.black,
                ),
              ),
            if (value2 != null) ...[
              const SizedBox(width: 8),
              Text(
                value2,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

void showBottomPopup(BuildContext context, var height, var width) {
  final paymentController = Get.find<PaymentController>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.62, // 50% of screen height
        widthFactor: 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose a Delivery Address',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 14,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.w700,
                      height: 1),
                ),
                SizedBox(height: height * 0.02),
                InkWell(
                  onTap: () {
                    Get.to(() => AddAdressScreen());
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SvgPicture.asset("assets/images/addressplus.svg"),
                      SizedBox(
                        width: 15,
                      ),
                      Text(
                        'Add address',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontFamily: 'Inter',
                            fontSize: 14,
                            letterSpacing:
                                0 /*percentages not used in flutter. defaulting to zero*/,
                            fontWeight: FontWeight.w600,
                            height: 1),
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 25,
                ),
                Text(
                  'Select Delivery Address',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      color: Color.fromRGBO(25, 25, 25, 1),
                      fontFamily: 'Inter',
                      fontSize: 14,
                      letterSpacing:
                          0 /*percentages not used in flutter. defaulting to zero*/,
                      fontWeight: FontWeight.w700,
                      height: 1),
                ),
                Obx(
                  () => ListView.builder(
                    shrinkWrap: true,
                    itemCount: paymentController.addressList.length,
                    itemBuilder: (context, index) {
                      final address = paymentController.addressList[index];
                      return InkWell(
                        onTap: () async {
                          await paymentController.setDefaultAddress(index);
                          paymentController.getDefaultAddress();
                          Navigator.of(context).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                          child: Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      address.name ?? " ",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Color.fromRGBO(25, 25, 25, 1),
                                          fontFamily: 'regular',
                                          fontSize: height * 0.02,
                                          letterSpacing:
                                              0 /*percentages not used in flutter. defaulting to zero*/,
                                          fontWeight: FontWeight.w600,
                                          height: 1),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(7),
                                          color:
                                              Colors.black.withOpacity(0.06)),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          address.addresstype ?? "Home",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color:
                                                  Color.fromRGBO(25, 25, 25, 1),
                                              fontFamily: 'regular',
                                              fontSize: height * 0.015,
                                              letterSpacing:
                                                  0 /*percentages not used in flutter. defaulting to zero*/,
                                              fontWeight: FontWeight.normal,
                                              height: 1),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                /*  Spacer(),
                                    InkWell(
                                      onTap: ()
                                      {
                                        /*Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AddAdressScreen(
                                              addressModel: address,
                                              index: index,
                                            ),
                                          ),
                                        );*/
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset("assets/images/edit.svg",height: 15,),
                                          SizedBox(width: 8,),
                                          Text('Edit', textAlign: TextAlign.center, style: TextStyle(
                                              color: Color.fromRGBO(25, 25, 25, 1),
                                              fontFamily: 'regular',
                                              fontSize:12,
                                              letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                                              fontWeight: FontWeight.normal,
                                              height: 1
                                          ),),
                                        ],
                                      ),
                                    )*/
                              ],
                            ),
                            SizedBox(
                              height: height * 0.014,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    maxLines: 2,
                                    overflow: TextOverflow.clip,
                                    '${address.houseNo ?? " "} ,${address.street ?? " "}, ${address.landmark ?? ' '} ,${address.city ?? " "},\n${address.state ?? " "} ,${address.pincode ?? " "} ,India, ',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                        color: Color.fromRGBO(76, 76, 76, 1),
                                        fontFamily: 'regular',
                                        fontSize: height * 0.015,
                                        letterSpacing:
                                            0 /*percentages not used in flutter. defaulting to zero*/,
                                        fontWeight: FontWeight.normal,
                                        height: 1),
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: height * 0.008,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  'Phone number  : ${address.phone ?? " "} ',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      color: Color.fromRGBO(76, 76, 76, 1),
                                      fontFamily: 'regular',
                                      fontSize: height * 0.015,
                                      letterSpacing:
                                          0 /*percentages not used in flutter. defaulting to zero*/,
                                      fontWeight: FontWeight.normal,
                                      height: 1),
                                )
                              ],
                            ),
                          ]),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      );
    },
  );
}
