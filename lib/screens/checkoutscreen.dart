import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_store/controllers/cart_controller.dart';
import 'package:hello_store/controllers/payment_controller.dart';
import 'package:hello_store/screens/my_orders_screen.dart';
import 'package:hello_store/screens/payment_sucess_screen.dart';

import '../utils/app_colors.dart';
import 'cart_screen.dart';
import 'cart_screen.dart' as paymentController;

class CheckoutScreen extends StatefulWidget
{
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {

  final cartController=Get.find<CartController>();
  final paymentController=Get.put<PaymentController>(PaymentController());
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Check out', textAlign: TextAlign.left, style: GoogleFonts.inter(
            color: Color.fromRGBO(25, 25, 25, 1),
            fontSize: 19,
            letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
            fontWeight: FontWeight.w500,
            height: 1
        ),),
      ),
     body:  Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: height * 0.08), // Leave space for fixed bottom
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: Colors.black.withOpacity(0.2), thickness: 0.7),
                  _buildChooseAddress(context, height, width),
                  SizedBox(height: height * 0.01),
                  _buildplus20(height, width, context),
                  SizedBox(height: height * 0.02),
                  PriceSummary2(),
                 SizedBox(height: height * 0.08), // Optional extra space at end
                ],
              ),
            ),
          ),

          // Fixed at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child:ProceedToBuySection2()
            ),
          )
        ],
      ),


    );
  }






  Widget _buildplus20(height,width,context)
  {
    var size=height*0.07;
    return  Container(
      decoration:  BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        border: Border(
          top: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),
          bottom: BorderSide(color: Colors.grey.withOpacity(0.3), width: 2),

        ),

      ),

      child: Padding(
        padding: const EdgeInsets.fromLTRB(8,12,8,12),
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
                          backgroundImage: AssetImage('assets/images/iron_table.png'),
                        ),
                      ),
                      Positioned(
                        left: size * 0.3,
                        child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage: AssetImage('assets/images/iron_table.png'),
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
                            border: Border.all( color: Color.fromRGBO(11, 144, 97, 1), width: 2),
                          ),
                          child: Center(
                            child: Text(
                              '+20',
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
                  padding: const EdgeInsets.fromLTRB(8, 8,8,8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('24 items in list', textAlign: TextAlign.left, style: TextStyle(
                          color: Color.fromRGBO(102, 102, 102, 1),
                          fontFamily: 'Inter',
                          fontSize: height*0.016,
                          letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1
                      ),),
                      SizedBox(height: height*0.005,),
                      Text('Multiple Delivery Expected', textAlign: TextAlign.left, style: TextStyle(
                          color: Color.fromRGBO(13, 118, 0, 1),
                          fontFamily: 'Inter',
                          fontSize: height*0.015,
                          letterSpacing: 0 /*percentages not used in flutter. defaulting to zero*/,
                          fontWeight: FontWeight.normal,
                          height: 1
                      ),),
                      SizedBox(height: height*0.005,),
                      Text('₹ 3,389', textAlign: TextAlign.left, style: TextStyle(
                          color: Color.fromRGBO(25, 25, 25, 1),
                          fontFamily: 'Inter',
                          fontSize: height*0.018,
                          letterSpacing: 0,
                          fontWeight: FontWeight.normal,
                          height: 1 /*PERCENT not supported*/
                      ),)
                    ],
                  ),
                ),
                Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 15),
                  child: Icon(Icons.chevron_right,size: height*0.035,color: Colors.black38,),
                ),


              ],
            )
          ],
        ),
      ),
    );
  }
   Widget   _buildChooseAddress(context,height,width)
   {
     var isSelected=true;
     return Padding(
       padding: const EdgeInsets.fromLTRB(0,0,0,0),
       child: Column(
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
       ),
     );
   }

}
class ProceedToBuySection2 extends StatelessWidget {

  final paymentController=Get.find<PaymentController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
          ()=> Container(
        color: AppColors.white,
        child: Column(
          children: [

            Padding(
              padding: const EdgeInsets.fromLTRB(15,0,15,0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${controller.totalwithDiscount}',
                        style: TextStyle(
                          color: AppColors.mediumText,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 14,
                        ),
                      ),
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
                          const SizedBox(width: 8),
                          SvgPicture.asset("assets/images/instruct.svg"),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () async {
                     await paymentController.placeOrder(context);
                   //   controller.deleteAllCartItems();
                      Get.to(() => PaymentSuccessScreen());
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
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
            //SizedBox(height:80 ,)
          ],
        ),
      ),
    );
  }
}

class PriceSummary2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return
      Padding(
        padding: const EdgeInsets.fromLTRB(13,0,13,8),
        child: Container(
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: Colors.black.withOpacity(0.2), // Thin black border
                width: 1, // You can use 0.5 for even thinner
              ),
              borderRadius: BorderRadius.circular(10)
          ),
          padding: const EdgeInsets.fromLTRB(1,16,1,0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16,right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Details',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700
                      ),
                    ),
                    const SizedBox(height: 12),
                    DashedDivider(),
                    const SizedBox(height: 12),
                    _buildPriceRow('Price (${controller.cartItems.length} items)', '₹${controller.finaltotalPrice.value-2}', '${controller.finaltotalPrice.value+300-2}'),
                    const SizedBox(height: 8),
                    _buildPriceRow('Discount', '-₹${controller.discount}', null),
                    const SizedBox(height: 8),
                    _buildPriceRow('Platform fee', '₹0${controller.platformFee}', null, isUnderlined: true),
                    const SizedBox(height: 8),
                    _buildPriceRow('Shipping fee', 'Free', '-40₹', isUnderlined: true),
                    const SizedBox(height: 12),
                    DashedDivider(),
                    const SizedBox(height: 12),
                    _buildPriceRow('TOTAL AMOUNT', '₹${controller.finaltotalPrice}', null, isTotal: true),
                    const SizedBox(height: 12),
                  ],
                ),
              ),

              Container(
                width: 620,
                padding: const EdgeInsets.all(8),
                color: const Color(0xFFE4EDE2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset("assets/images/discount_star.svg"),
                    const SizedBox(width: 8),
                    Text(
                      'Saved ₹${controller.discount} on this order',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
            fontSize: isTotal ? 16 : 14,
          ),
        ),
        Row(
          children: [
            if (value1 != null)
              Text(
                value1,
                style: TextStyle(
                    decoration: isUnderlined ? TextDecoration.underline : null,
                    fontWeight: isTotal ? FontWeight.bold : null,
                    fontSize: isTotal ? 16 : 14,
                    color:   (label=="Discount" ||label=="TOTAL AMOUNT")?  Color.fromRGBO(11, 144, 97, 1):Colors.black

                ),
              ),
            if (value2 != null) ...[
              const SizedBox(width: 8),
              Text(
                value2,
                style: TextStyle(
                  color: AppColors.mediumText,
                  decoration: TextDecoration.lineThrough,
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
