import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:HSCustomerDemo/controllers/cart_controller.dart';

class ExpandableItemCard extends StatefulWidget {
  const ExpandableItemCard({super.key});

  @override
  State<ExpandableItemCard> createState() => _ExpandableItemCardState();
}

class _ExpandableItemCardState extends State<ExpandableItemCard> {
  bool isExpanded = false;
  final cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final size = 40.0; // example size
    final height = MediaQuery.of(context).size.height;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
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
                      child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage: NetworkImage(
                              cartController.cartItems[0]['image'])),
                    ),
                    Positioned(
                      left: size * 0.3,
                      child: CircleAvatar(
                          radius: size / 2,
                          backgroundImage: NetworkImage(
                              cartController.cartItems[0]['image'])),
                    ),
                    Positioned(
                      left: size * 0.6,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[200],
                          border: Border.all(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '+${cartController.cartItems.length}',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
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

              // Text content
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cartController.cartItems.length} ${cartController.cartItems.length == 1 ? "item" : "items"} in list',
                      style: TextStyle(
                        color: Color.fromRGBO(102, 102, 102, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.016,
                        fontWeight: FontWeight.normal,
                        height: 1,
                      ),
                    ),
                    SizedBox(height: height * 0.005),
                    (cartController.cartitemslength.value >= 2)
                        ? Text(
                            'Multiple Delivery Expected',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontFamily: 'Inter',
                              fontSize: height * 0.015,
                              fontWeight: FontWeight.normal,
                              height: 1,
                            ),
                          )
                        : SizedBox.shrink(),
                    SizedBox(height: height * 0.005),
                    Text(
                      'â‚¹ ${cartController.finaltotalPrice}',
                      style: TextStyle(
                        color: Color.fromRGBO(25, 25, 25, 1),
                        fontFamily: 'Inter',
                        fontSize: height * 0.018,
                        fontWeight: FontWeight.normal,
                        height: 1,
                      ),
                    ),
                  ],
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
                    isExpanded ? Icons.keyboard_arrow_up : Icons.chevron_right,
                    size: height * 0.035,
                    color: Colors.black38,
                  ),
                ),
              ),
            ],
          ),

          // The expandable list
          if (isExpanded)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
              child: SizedBox(
                //  height: height * 0.2, // or any height depending on how many items to show
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: ScrollPhysics(),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    var item = cartController.cartItems[index];
                    print(item);
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CircleAvatar(
                                radius: size / 2,
                                backgroundImage: NetworkImage(item['image'])),
                            SizedBox(
                              width: 12,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'] ?? " ",
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      color: Color.fromRGBO(25, 25, 25, 1),
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      letterSpacing:
                                          0 /*percentages not used in flutter. defaulting to zero*/,
                                      fontWeight: FontWeight.normal,
                                      height: 1),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(
                                  height: 6,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "â‚¹${item['price'] * item['count'] ?? '189'}",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    /*   SizedBox(width:  10),
                                  Text(
                                    "â‚¹${item['old_price'] ?? '199'}",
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
            )
        ],
      ),
    );
  }
}
