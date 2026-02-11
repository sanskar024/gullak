import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class AccessoriesDrawer extends StatelessWidget {
  const AccessoriesDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        children: [
          _buildDrawerHeader(context),
          Expanded(
            child: Obx(() {
              final storeName = Get.find<StoreNameController>().storeName.value;
              return ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                children: [
                  _buildMenuItem("Home", onTap: () => Get.back()),
                  _buildMenuItem("Best Seller"),
                  _buildMenuItem("Track Your Order"),
                  _buildMenuItem("Easy Return"),
                  _buildMenuItem("Bulk Order"),
                  _buildMenuItem("Contact - $storeName™"),
                ],
              );
            }),
          ),
          const Divider(color: Colors.black12, height: 1),
          _buildDrawerFooter(),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10,
          bottom: 10,
          left: 20,
          right: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Obx(() {
              final storeName = Get.find<StoreNameController>().storeName.value;
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  storeName,
                  style: GoogleFonts.bodoniModa(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                ),
              );
            }),
          ),
          Row(
            children: [
              const Icon(Icons.search, color: Colors.black),
              const SizedBox(width: 15),
              const Icon(Icons.shopping_bag_outlined, color: Colors.black),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: InkWell(
        onTap: onTap ?? () {},
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerFooter() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: Colors.black54, size: 20),
          const SizedBox(width: 10),
          Text(
            "Log in",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
