import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/controllers/payment_controller.dart';
import 'package:HSCustomerDemo/screens/home/home_menu.dart';
import 'package:HSCustomerDemo/screens/subscription/delete_subscription.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:HSCustomerDemo/utils/snackbar.dart';
import 'package:HSCustomerDemo/widgets/subscription_calender.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';

class MySubscriptions extends StatefulWidget {
  @override
  State<MySubscriptions> createState() => _MySubscriptionsState();
}

class _MySubscriptionsState extends State<MySubscriptions> {
  bool empty = false;

  final appController = Get.find<AppScreenController>();
  final paymentController = Get.find<PaymentController>();

  Stream<List<Map<String, dynamic>>> subscriptionStream() async* {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      yield [];
      return;
    }

    // Listen to real-time updates from p_subscriptions
    await for (final snapshot in FirebaseFirestore.instance
        .collection('p_subscriptions')
        .where('user_id', isEqualTo: currentUser.uid)
        .snapshots()) {
      if (snapshot.docs.isEmpty) {
        yield [];
        continue;
      }

      List<Map<String, dynamic>> subscriptions = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final productId = data['product_id'];

        // Fetch product details once (this part can't be streamed directly)
        final productSnap = await FirebaseFirestore.instance
            .collection('T_products')
            .doc(productId)
            .get();

        if (productSnap.exists) {
          final productData = productSnap.data()!;
          subscriptions.add({
            ...data,
            'product_title': productData['title']['en'] ?? '',
            'product_img': productData['img'] ?? '',
            'product_price': data['price'] ?? productData['price'],
          });
        }
      }

      yield subscriptions;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        /*leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),*/
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            ' My Subscriptions',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        titleSpacing: 3,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0), // height of the divider
          child: Divider(
            color: Colors.black.withOpacity(0.2),
            thickness: 0.7,
          ),
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 234, 238, 242),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: subscriptionStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return emptystate(height, width);
          }

          final subs = snapshot.data!;

          return ListView.builder(
            itemCount: subs.length,
            itemBuilder: (context, index) {
              final sub = subs[index];
              print(sub['start_timestamp']);
              // if(paymentController.walletBalance<sub['product_price']&&sub['status']=='active'){
              //   FirebaseFirestore.instance.collection('p_subscriptions').doc(sub['subscription_id']).update({'status':'inactive'});
              // }
              // return SubscriptionCard2();
              return SubscriptionCard2(
                type: sub['type'] ?? '',
                productTitle: sub['product_title'] ?? '',
                productVariant: sub['product_variant'] ?? '',
                productImage: sub['product_img'] ?? '',
                status: sub['status'] ?? '',
                price: sub['product_price'].toString(),
                subscriptionId: sub['subscription_id'] ?? '',
                startDate: sub['start_timestamp'],
                vacationStart: sub["vacation_start"],
                vacationEnd: sub["vacation_end"],
              );
            },
          );
        },
      ),
    );
  }

  Widget emptystate(var height, var width) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: height * 0.2),
          SvgPicture.asset("assets/icons/empty.svg"),
          const SizedBox(height: 10),
          Text(
            'You donâ€™t have any active subscription',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: const Color(0xFF090A0A),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add items to get started',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: const Color(0xFF090A0A),
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.43,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () {
              appController.selectedMenu.value = 0;
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                decoration: ShapeDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Discover Products',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class PauseSubscriptionPopup extends StatelessWidget {
  final String subscriptionId;

  const PauseSubscriptionPopup({super.key, required this.subscriptionId});

  Future<void> _updateStatus(
      BuildContext context, String status, Map<String, dynamic>? data) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('p_subscriptions')
          .doc(subscriptionId);

      print("Doc Info ${docRef}");

      await docRef.update({
        'status': status,
        'vacation_end': DateTime.now().millisecondsSinceEpoch.toString(),
        "vacation_start": DateTime.now().millisecondsSinceEpoch.toString(),
        if (data != null) ...data,
      });

      Navigator.pop(context);
      snackBarMsg(status == 'paused Today'
          ? "Subscription Paused"
          : "Vacation set successfully");
    } catch (e) {
      Navigator.pop(context);
      debugPrint('âŒ Error updating subscription: $e');
    }
  }

  Future<void> _selectVacationDates(BuildContext context) async {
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

      _updateStatus(context, 'vacation', {
        'vacation_start': startMs,
        'vacation_end': endMs,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: width,
      padding: EdgeInsets.only(
        top: height * 0.01,
        left: width * 0.04,
        right: width * 0.04,
        bottom: height * 0.02,
      ),
      decoration: const ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width * 0.12,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E2E2),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          SizedBox(height: height * 0.02),
          Text(
            'Are you sure to pause subscription?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF111111),
              fontSize: width * 0.05,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          SizedBox(height: height * 0.01),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.06),
            child: Text(
              'You will not be charged further and all upcoming deliveries will be cancelled.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF626262),
                fontSize: width * 0.035,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w400,
                height: 1.3,
              ),
            ),
          ),
          SizedBox(height: height * 0.03),
          Column(
            children: [
              // ðŸŒ´ Vacation Mode
              SizedBox(
                width: double.infinity,
                height: height * 0.065,
                child: ElevatedButton(
                  onPressed: () => _selectVacationDates(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B9061),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Vacation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width * 0.045,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.015),

              // Pause Today Only
              SizedBox(
                width: double.infinity,
                height: height * 0.065,
                child: OutlinedButton(
                  onPressed: () => _updateStatus(context, 'Paused Today', null),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFB3B3B3), width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Pause today only',
                    style: TextStyle(
                      color: const Color(0xFF343434),
                      fontSize: width * 0.045,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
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

class SubscriptionCard2 extends StatelessWidget {
  final String type;
  final String productTitle;
  final String productImage;
  final String productVariant;
  final String price;
  final String status;
  final String subscriptionId;
  final String startDate;
  final String? vacationStart;
  final String? vacationEnd;
  const SubscriptionCard2({
    super.key,
    required this.type,
    required this.productTitle,
    required this.productImage,
    required this.productVariant,
    required this.price,
    required this.status,
    required this.subscriptionId,
    required this.startDate,
    this.vacationStart,
    this.vacationEnd,
  });

  final vacMonths = const [
    "Jan",
    "Feb",
    "March",
    "April",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ];

  @override
  Widget build(BuildContext context) {
    DateTime? vacStart;
    DateTime? vacEnd;

    if (vacationStart != null && vacationEnd != null) {
      vacStart = DateTime.fromMillisecondsSinceEpoch(int.parse(vacationStart!));
      vacEnd = DateTime.fromMillisecondsSinceEpoch(int.parse(vacationEnd!));
    }
    return Card(
      margin: EdgeInsets.only(top: 10, right: 10, left: 10),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.black12, width: 1)),
      shadowColor: Colors.black12,
      child: Column(
        children: [
          Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [
                  const Color.fromARGB(255, 234, 238, 242),
                  Colors.green.shade100
                ]),
              ),
              width: double.infinity,
              child: Column(
                children: [
                  // order["order_status"] == "cancelled"
                  //     ? Padding(
                  //         padding: const EdgeInsets.all(10.0),
                  //         child: Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             Row(
                  //               children: [
                  //                 Padding(
                  //                   padding: const EdgeInsets.only(right: 8.0),
                  //                   child: Icon(
                  //                     Ionicons.checkmark_circle_outline,
                  //                     color: Colors.green.shade700,
                  //                   ),
                  //                 ),
                  //                 Text(
                  //                   "Refund Pending",
                  //                   style: GoogleFonts.ibmPlexSans(
                  //                       color: Colors.green.shade700),
                  //                 ),
                  //               ],
                  //             ),
                  //             Row(
                  //               children: [
                  //                 Text("View Details"),
                  //                 Icon(
                  //                   Ionicons.chevron_forward,
                  //                   size: 16,
                  //                 )
                  //               ],
                  //             ),
                  //           ],
                  //         ),
                  //       )
                  //     : SizedBox.shrink(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadiusGeometry.circular(20)),
                    child: InkWell(
                      onTap: () {
                        Get.to(SubscriptionCalender(
                          subscriptionId: subscriptionId,
                          initialDate: DateTime.now(),
                        ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Subscription : $type",
                                          style: GoogleFonts.ibmPlexSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 5.0),
                                          child: Icon(
                                              size: 19,
                                              Ionicons.calendar_outline),
                                        ),
                                      ],
                                    ),
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "${status.capitalize}",
                                            style: GoogleFonts.ibmPlexSans(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                                color: status == "deleted"
                                                    ? Colors.red
                                                    : status == "vacation" ||
                                                            status ==
                                                                "Paused Today"
                                                        ? Colors.amber.shade800
                                                        : AppColors
                                                            .primaryGreen),
                                          )
                                        ],
                                        text: "Status : ",
                                        style: GoogleFonts.ibmPlexSans(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                            color: Colors.grey.shade800),
                                      ),
                                    ),
                                    status == "vacation"
                                        ? Text(
                                            "${vacStart?.day.toString().padLeft(2, "0")}-${vacMonths[vacStart!.month - 1]} to ${vacEnd?.day.toString().padLeft(2, "0")}-${vacMonths[vacEnd!.month - 1]}",
                                            style: GoogleFonts.ibmPlexSans(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.5,
                                                color: const Color.fromARGB(
                                                    255, 133, 133, 133)),
                                          )
                                        : SizedBox.shrink(),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      textAlign: TextAlign.center,
                                      "â‚¹$price",
                                      style: GoogleFonts.ibmPlexSans(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 17),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Container(
                                        decoration: ShapeDecoration(
                                            shape: CircleBorder(
                                                side: BorderSide(
                                                    color: Colors.black26))),
                                        child: Padding(
                                          padding: const EdgeInsets.all(2.0),
                                          child: Icon(
                                            Ionicons.chevron_forward,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 12.0, bottom: 12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12.0),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        fit: BoxFit.cover,
                                        width: 70,
                                        height: 70,
                                        productImage,
                                        scale: 4,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 250,
                                          child: Text(
                                            "$productTitle",
                                            style: GoogleFonts.ibmPlexSans(
                                                letterSpacing: 0,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        Text(
                                          // "Pack of no.1",
                                          "$productVariant",
                                          style: GoogleFonts.ibmPlexSans(
                                              fontSize: 13,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                status != "deleted"
                                    ? TextButton(
                                        style: TextButton.styleFrom(
                                            minimumSize: Size(50, 20),
                                            side: BorderSide(
                                                color: const Color.fromARGB(
                                                    255, 195, 219, 205)),
                                            foregroundColor:
                                                AppColors.primaryGreen,
                                            backgroundColor:
                                                const Color.fromARGB(
                                                    255, 242, 255, 243)),
                                        onPressed: () async {
                                          print("hello");
                                          try {
                                            final snapshot =
                                                await FirebaseFirestore
                                                    .instance
                                                    .collection('wallets')
                                                    .doc(FirebaseAuth.instance
                                                        .currentUser!.uid)
                                                    .get();
                                            final balance =
                                                snapshot.data()!['balance'];
                                            if (balance < int.parse(price)) {
                                              snackBarMsg(
                                                  'Wallet balance is not enough please recharge');
                                              return;
                                            } else {
                                              snackBarMsg(
                                                  "Current Balance : $balance");
                                            }
                                          } catch (e) {
                                            // handle error if needed
                                          }
                                        },
                                        child: Icon(
                                          Ionicons.wallet_outline,
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                Row(
                                  children: [
                                    status != "deleted"
                                        ? TextButton(
                                            style: TextButton.styleFrom(
                                                minimumSize: Size(50, 20),
                                                side: BorderSide(
                                                    color: status == "vacation" || status == "Paused Today"
                                                        ? AppColors.primaryGreen
                                                        : const Color.fromARGB(
                                                            255, 233, 169, 73)),
                                                foregroundColor: status == "vacation" || status == "Paused Today"
                                                    ? AppColors.primaryGreen
                                                    : const Color.fromARGB(
                                                        255, 233, 169, 73),
                                                backgroundColor: status == "vacation" ||
                                                        status == "Paused Today"
                                                    ? const Color.fromARGB(
                                                        255, 200, 238, 202)
                                                    : const Color.fromARGB(
                                                        255, 255, 235, 205)),
                                            onPressed: () async {
                                              if (status != "vacation" &&
                                                  status != "Paused Today") {
                                                showModalBottomSheet(
                                                  context: context,
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  builder: (context) =>
                                                      PauseSubscriptionPopup(
                                                          subscriptionId:
                                                              subscriptionId),
                                                );
                                              } else {
                                                try {
                                                  final snapshot =
                                                      await FirebaseFirestore
                                                          .instance
                                                          .collection('wallets')
                                                          .doc(FirebaseAuth
                                                              .instance
                                                              .currentUser!
                                                              .uid)
                                                          .get();

                                                  final balance = snapshot
                                                      .data()!['balance'];

                                                  if (balance <
                                                      int.parse(price)) {
                                                    snackBarMsg(
                                                        'Wallet balance is not enough please recharge');
                                                    return;
                                                  }

                                                  await FirebaseFirestore
                                                      .instance
                                                      .collection(
                                                          'p_subscriptions')
                                                      .doc(subscriptionId)
                                                      .update({
                                                    'status': 'active',
                                                    'vacation_start': '0',
                                                    'vacation_end': '0',
                                                  });

                                                  snackBarMsg(
                                                      "Subscription Resumed");
                                                } catch (e) {
                                                  print(e);
                                                  // optional: handle error
                                                }
                                              }
                                              ;
                                            },
                                            child: status != "vacation" && status != "Paused Today"
                                                ? Icon(Icons.pause_circle_outlined)
                                                : Icon(Icons.play_circle_outline))
                                        : SizedBox.shrink(),
                                    SizedBox(
                                      width: 12,
                                    ),
                                    status != "deleted"
                                        ? TextButton(
                                            style: TextButton.styleFrom(
                                                minimumSize: Size(50, 20),
                                                side: BorderSide(
                                                    color: const Color.fromARGB(
                                                        255, 221, 189, 186)),
                                                foregroundColor:
                                                    const Color.fromARGB(
                                                        255, 255, 116, 106),
                                                backgroundColor:
                                                    const Color.fromARGB(
                                                        255, 255, 233, 235)),
                                            onPressed: () {
                                              Get.to(() => DeleteSubscription(
                                                    productImage: productImage,
                                                    productTitle: productTitle,
                                                    productVariant:
                                                        productVariant,
                                                    productPrice: price,
                                                    subscriptionid:
                                                        subscriptionId,
                                                    type: type,
                                                  ));
                                            },
                                            child: Icon(Icons.delete),
                                          )
                                        : SizedBox.shrink(),
                                  ],
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }
}

class SubscriptionCard extends StatelessWidget {
  final String type;
  final String productTitle;
  final String productImage;
  final String productVariant;
  final String price;
  final String status;
  final String subscriptionId;
  final String startDate;
  final String? vacationStart;
  final String? vacationEnd;
  const SubscriptionCard({
    super.key,
    required this.type,
    required this.productTitle,
    required this.productImage,
    required this.productVariant,
    required this.price,
    required this.status,
    required this.subscriptionId,
    required this.startDate,
    this.vacationStart,
    this.vacationEnd,
  });

  final vacMonths = const [
    "Jan",
    "Feb",
    "March",
    "April",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ];

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    DateTime? vacStart;
    DateTime? vacEnd;

    if (vacationStart != null && vacationEnd != null) {
      vacStart = DateTime.fromMillisecondsSinceEpoch(int.parse(vacationStart!));
      vacEnd = DateTime.fromMillisecondsSinceEpoch(int.parse(vacationEnd!));
    }

    return GestureDetector(
      onTap: () {
        Get.to(SubscriptionCalender(
          subscriptionId: subscriptionId,
          initialDate: DateTime.now(),
        ));
      },
      child: Container(
        width: width,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.015,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Subscription ',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF666666),
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        type.isNotEmpty ? type.capitalizeFirst! : 'â€”',
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Wallet',
                    style: GoogleFonts.nunitoSans(
                      color: const Color(0xFF0B9061),
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            // Product Row
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.015,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Product Image
                  Container(
                    width: width * 0.25,
                    height: width * 0.25,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFFE9EBEE),
                      image: DecorationImage(
                        image: productImage.isNotEmpty
                            ? NetworkImage(productImage)
                            : const NetworkImage(
                                "https://via.placeholder.com/150"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.04),

                  // Product Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          productTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: const Color(0xFF191919),
                            fontSize: width * 0.035,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: height * 0.004),
                        Text(
                          productVariant,
                          style: GoogleFonts.inter(
                            color: const Color(0xFF7F7F7F),
                            fontSize: width * 0.030,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: height * 0.008),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'â‚¹${price}',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF191919),
                                fontSize: width * 0.040,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            /* Row(
                              children: [
                                Text(
                                  'MRP',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF666666),
                                    fontSize: width * 0.030,
                                  ),
                                ),
                                SizedBox(width: width * 0.02),
                                Text(
                                  'â‚¹${int.tryParse(price) != null ? int.parse(price) + 10 : price}',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF666666),
                                    fontSize: width * 0.030,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),*/
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: Icon(
                                color: status == "vacation"
                                    ? const Color.fromARGB(255, 197, 148, 32)
                                    : Colors.green,
                                status == "vacation"
                                    ? Icons.pause_circle_outline
                                    : Icons.check_circle_outline,
                                size: 18,
                              ),
                            ),
                          ),
                          Text(
                            status.replaceFirst(
                                status[0], status[0].toUpperCase()),
                            style: TextStyle(
                                color: status == "vacation"
                                    ? const Color.fromARGB(255, 197, 148, 32)
                                    : Colors.green),
                          ),
                        ],
                      ),
                      status == "vacation"
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "${vacStart?.day.toString().padLeft(2, "0")}-${vacMonths[vacStart!.month - 1]} to ${vacEnd?.day.toString().padLeft(2, "0")}-${vacMonths[vacEnd!.month - 1]} ",
                                style: TextStyle(
                                    color: const Color.fromARGB(
                                        255, 197, 148, 32)),
                              ),
                            )
                          : SizedBox.shrink()
                    ],
                  )
                ],
              ),
            ),

            // Actions
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.015,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  //  _actionItem("modify", "Modify", context),
                  //_divider(),
                  _actionItem("delete", "Delete", context),
                  _divider(),

                  _actionItem("pause",
                      (status == "active") ? "Pause" : "Resume", context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionItem(String path, String label, var context) {
    return InkWell(
      onTap: () async {
        if (label == "Pause") {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) =>
                PauseSubscriptionPopup(subscriptionId: subscriptionId),
          );
        }
        if (label == "Resume") {
          try {
            final snapshot = await FirebaseFirestore.instance
                .collection('wallets')
                .doc(FirebaseAuth.instance.currentUser!.uid)
                .get();
            final balance = snapshot.data()!['balance'];
            if (balance < int.parse(price)) {
              snackBarMsg('Wallet balance is not enough please recharge');
              return;
            }
            FirebaseFirestore.instance
                .collection('p_subscriptions')
                .doc(subscriptionId)
                .update({'status': 'active'});
            //  Navigator.pop(context);
            snackBarMsg("Subscription Resumed");
          } catch (e) {
            //  Navigator.pop(context);
            // snackBarMsg("Subscription Paused");
          }
        }

        if (label == "Delete") {
          Get.to(() => DeleteSubscription(
                productImage: productImage,
                productTitle: productTitle,
                productVariant: productVariant,
                productPrice: price,
                subscriptionid: subscriptionId,
                type: type,
              ));
        }
      },
      child: Row(
        children: [
          SvgPicture.asset("assets/icons/${path}.svg"),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.primaryGreen,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 16,
      color: const Color(0xFFE8E8E8),
    );
  }
}
