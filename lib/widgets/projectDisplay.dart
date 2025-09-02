import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_store/screens/homepage.dart';
import 'package:hello_store/screens/product_details.dart';
import 'package:hello_store/screens/product_details_screen.dart';
import 'package:hello_store/utils/app_colors.dart';

class HorizontalProductList extends StatefulWidget {
  final List<dynamic> products;
  final double height;
  final double width;
  final void Function(dynamic product)? onProductTap;
  final dynamic homecontroller;
  final dynamic cartController;
    final dynamic controller;

  const HorizontalProductList({
    Key? key,
    required this.products,
    required this.height,
    required this.width,
    this.onProductTap,
    required this.homecontroller,
     this.cartController,
     this.controller,
  }) : super(key: key);

  @override
  State<HorizontalProductList> createState() => _HorizontalProductListState();
}

class _HorizontalProductListState extends State<HorizontalProductList> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height * 0.32,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.products.length,
        itemBuilder: (context, index) {
          final product = widget.products[index];

          return InkWell(
            onTap: () {
              //if (onProductTap != null) {
              //   onProductTap!(product);
              // }
            Get.to(()=>ProductDetails(product: product,));
            },
            child: Material(
               color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.only(top: 13, right: 14),
                child: Container(
                  width: widget.width * 0.4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: widget.height * 0.19,
                        width: widget.width * 0.4,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Image.network(product['img']),
                            ),
                            product['discount_percent']!=null && product['discount_percent']>=1?
                          Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen,
                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(8)),
                                ),
                                child: Text(
                                  "${(double.tryParse(product['discount_percent'].toString())?.floor() ?? 0)}%\nOFF",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: widget.height * 0.013,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ):SizedBox.shrink(),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Obx(
                                    () => Center(
                                  child: widget.homecontroller.isInCart(product['id'])
                                      ? QuantitySelector2(
                                    index,
                                    product,
                                    widget.homecontroller.getQuantity(product['id']),
                                  )
                                      : InkWell(
                                    onTap: () {
                                      widget.controller.addToCart(
                                            product, context);
                                        widget.homecontroller
                                            .getProductIdsFromCart();
                                    },
                                    child: Container(

                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(color: Colors.green),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "ADD",
                                        style: TextStyle(
                                          color: Color.fromRGBO(11, 144, 97, 1),
                                          fontWeight: FontWeight.w600,
                                          fontSize: widget.height * 0.016,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: widget.height * 0.01),
                      Text(
                        product['title']['en'] ?? 'NA',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.inter(
                          color: Color.fromRGBO(25, 25, 25, 1),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: widget.height * 0.006),
                      Row(
                        children: [
                          Text(
                            "₹${product['price'] ?? ''}",
                            style: TextStyle(
                              fontSize: widget.height * 0.017,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: widget.width * 0.02),
                          product['strike_price'] != null && product['strike_price']>product['price']
                              ? Text(
                                  "₹${product['strike_price']}",
                                  style: TextStyle(
                                    fontSize: widget.height * 0.017,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                )
                              : SizedBox.shrink(),
                        ],
                      ),


                      SizedBox(height: widget.height * 0.006),
                      (product['max_qty']>0)?
                      SizedBox.shrink():
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Stock Out of Quantity",
                            style: TextStyle(
                              fontSize: widget.height * 0.013,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: widget.height*0.001,),
                          InkWell(
                            onTap: ()
                            {
                              widget.homecontroller.notifyClick(product['id']);
                            },
                            child: Text(
                              "Notify me",
                              style: TextStyle(
                                fontSize: widget.height * 0.013,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: widget.height * 0.006),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
