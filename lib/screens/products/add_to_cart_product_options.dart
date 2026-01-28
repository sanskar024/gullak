import 'package:HSCustomerDemo/constants.dart';
import 'package:HSCustomerDemo/screens/products/product_details_screen/product_options_cart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:shop/constants.dart';
// import 'package:shop/route/screen_export.dart';

class AddedToCartMessageScreen extends StatelessWidget {
  

  const AddedToCartMessageScreen({super.key, this.product, this.deliveryMessage});
  final  product;
  final String? deliveryMessage;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Column(
            children: [
              // Image.asset(
              //   Theme.of(context).brightness == Brightness.light
              //       ? "assets/Illustration/success.png"
              //       : "assets/Illustration/success_dark.png",
              //   height: MediaQuery.of(context).size.height * 0.3,
              // ),
              // const Spacer(flex: 2),
              // Text(
              //   "Added to cart",
              //   style: Theme.of(context)
              //       .textTheme
              //       .headlineSmall!
              //       .copyWith(fontWeight: FontWeight.w500),
              // ),

               Padding(
                 padding: const EdgeInsets.all(8.0),
                 child: Column(
                   children: [
                 
                       Text(
                                        // widget.product['title']?['en'] ?? 'No name',
                                        product!['title']?['en'] ?? 'No name',
                                        style: GoogleFonts.nunitoSans(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1A1A1A),
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),

                                        Text(
                                // widget.product['title']?['en'] ?? 'No name',
                                deliveryMessage ?? '',
                                style: GoogleFonts.nunitoSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A),
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),  
                     
                   ],
                 ),
               ),

             

            

                Expanded(
                  child:  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // _buildSmallProductCard(context,product, deliveryMessage, null),
                         ProductOptionsCart(product: product),    // optional for spacing
                      ],
                    ),
                  ),
                ),          
          
              // const Spacer(flex: 2),
              // OutlinedButton(
              //   onPressed: () {
              //     // Navigator.pushNamed(context, entryPointScreenRoute);
              //   },
              //   child: const Text("Continue shopping"),
              // ),
              // const SizedBox(height: defaultPadding),
              // ElevatedButton(
              //   onPressed: () {},
              //   child: const Text("Checkout"),
              // ),
              // const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

    Widget _buildSmallProductCard(BuildContext context, product, String? deliveryMessage, variantDetails) {
    return Container();
    }
}
