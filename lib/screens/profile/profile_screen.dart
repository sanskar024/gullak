import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:HSCustomerDemo/controllers/address_controller.dart';
import 'package:HSCustomerDemo/controllers/store_name_controller.dart';
import 'package:HSCustomerDemo/models/address_model.dart';
import 'package:HSCustomerDemo/screens/addressing/add_new_address.dart';
import 'package:HSCustomerDemo/screens/login/login_screen3.dart';
import 'package:HSCustomerDemo/screens/login/signup_screen_email.dart';
import 'package:HSCustomerDemo/screens/payment/wallet_screen.dart';
import 'package:HSCustomerDemo/utils/app_colors.dart';
import 'package:HSCustomerDemo/widgets/app_demo_dropdown.dart';
import 'package:HSCustomerDemo/widgets/profile_edit_popup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../home/home_menu.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final appController = Get.find<AppScreenController>();
  final addressController = Get.put<AddressController>(AddressController());
  final storeNameController = Get.put(StoreNameController());
  int _currentIndex = 3; // Assuming Profile is 4th item
  var user = FirebaseAuth.instance.currentUser;
  List<Map<String, dynamic>> addressList = [];

  void openWhatsApp(String phone, String message) async {
    final url = "https://wa.me/$phone?text=${Uri.encodeFull(message)}";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      print("Could not launch WhatsApp");
    }
  }

  void _showAllAddressesDialog(String uid) {
    showDialog(
      context: Get.context!,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              height: 500,
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "All Addresses",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                          onPressed: () {
                            Get.to(AddAdressScreen());
                          },
                          icon: Icon(Icons.add))
                    ],
                  ),
                  SizedBox(height: 10),
                  Expanded(
                    child:
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('address')
                          .doc(uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }

                        if (!snapshot.data!.exists) {
                          return Center(child: Text("No address found."));
                        }

                        final data = snapshot.data!.data();

                        if (data == null ||
                            !snapshot.data!.exists ||
                            data['addresses'] == null ||
                            (data['addresses'] as List).isEmpty) {
                          return Center(
                              child: Column(
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  Get.to(AddAdressScreen());
                                },
                                label: Text(
                                  'Add New Address',
                                  style: TextStyle(
                                      color: Colors.blue, fontSize: 15),
                                ),
                                icon: Icon(
                                  Icons.add,
                                  color: Colors.blue,
                                ),
                              ),
                              Text("No address found.")
                            ],
                          ));
                        }

                        final List rawList = data['addresses'];

                        List<Map<String, dynamic>> list = [];

                        for (int i = 0; i < rawList.length; i++) {
                          list.add({
                            'address': AddressModel.fromMap(rawList[i]),
                            'dbIndex': i
                          });
                        }

                        // Sort default first
                        list.sort((a, b) {
                          if (a['address'].defaultaddress &&
                              !b['address'].defaultaddress) return -1;
                          if (!a['address'].defaultaddress &&
                              b['address'].defaultaddress) return 1;
                          return 0;
                        });

                        return ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return _addressCard(
                              list[index]['address'],
                              list[index]['dbIndex'],
                            );
                          },
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isGullak = appController.selectedCategoryText.value == 'Gullak';
      final bgColor = isGullak ? const Color(0xFFF9F9F9) : Colors.white;
      final appBarColor = isGullak ? const Color(0xFFF9F9F9) : Colors.white;
      final titleColor = isGullak ? const Color(0xFF1B4D3E) : Colors.black;

      return Scaffold(
        appBar: isGullak
            ? null
            : AppBar(
                backgroundColor: appBarColor,
                elevation: 0,
                titleSpacing: 2,
                title: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Profile',
                    style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize:
                      const Size.fromHeight(1.0), // height of the divider
                  child: Divider(
                    color: Colors.black.withOpacity(0.2),
                    thickness: 0.7,
                  ),
                ),
              ),
        backgroundColor: bgColor,
        body: (user == null)
            ? _buildProfileLoginPrompt(context)
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DividerLine(),
                    _buildProfileHeader(),
                    const DividerLine(),
                    _buildAddressSection(),
                    const DividerLine(),
                    AppDemoDropdown(),
                    _buildStoreSettings(),
                    const DividerLine(),
                    _buildOrdersSection(),
                    const DividerLine(),
                    ListTile(
                      leading: Container(
                        height: 50,
                        width: 40,
                        child: Lottie.asset(
                          'assets/animations/whatsapp-icon.json',
                        ),
                      ),
                      title: Text("Customer Support",
                          style: GoogleFonts.inter(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Phone: +91 8431043893"),
                          Text("Email: cluckandegg@gmail.com"),
                        ],
                      ),
                      onTap: () async {
                        openWhatsApp(
                            "918431043893", // customer support number
                            "Hello, I need help regarding my order." // initial message
                            );
                      },
                    ),
                    const DividerLine(),
                    const SizedBox(height: 10),
                    _buildLogoutButton(),
                    const SizedBox(height: 10),
                    Center(child: AppVersionWidget()),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
      );
    });
  }

  Widget _buildPremiumSection({required bool isGullak, required Widget child}) {
    if (!isGullak) return child;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildAddressSection() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final isGullak = appController.selectedCategoryText.value == 'Gullak';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Your Address",
                style: isGullak
                    ? GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1B4D3E))
                    : const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
              ),

              // SHOW ALL ADDRESSES BUTTON
              TextButton(
                onPressed: () {
                  _showAllAddressesDialog(uid);
                },
                child: const Text("Show All"),
              ),
            ],
          ),

          SizedBox(height: 12),

          // ðŸ”¥ SHOW ONLY DEFAULT ADDRESS
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('address')
                .doc(uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              if (!snapshot.data!.exists) {
                return Center(child: Text("No address found."));
              }

              final data = snapshot.data!.data();

              if (data == null ||
                  !snapshot.data!.exists ||
                  data['addresses'] == null ||
                  (data['addresses'] as List).isEmpty) {
                return Center(
                    child: Column(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Get.to(AddAdressScreen());
                      },
                      label: Text(
                        'Add New Address',
                        style: TextStyle(color: Colors.blue, fontSize: 15),
                      ),
                      icon: Icon(
                        Icons.add,
                        color: Colors.blue,
                      ),
                    ),
                    Text("No address found.")
                  ],
                ));
              }

              final List rawList = data['addresses'];

              // Convert to models with dbIndex
              List<Map<String, dynamic>> list = [];
              for (int i = 0; i < rawList.length; i++) {
                list.add({
                  'address': AddressModel.fromMap(rawList[i]),
                  'dbIndex': i,
                });
              }

              // Find DEFAULT address
              final defaultItem = list.firstWhere(
                (e) => e['address'].defaultaddress == true,
                orElse: () => list[0],
              );

              final address = defaultItem['address'];
              final dbIndex = defaultItem['dbIndex'];

              return _addressCard(address, dbIndex);
            },
          ),
        ],
      ),
    );
  }

  Widget _addressCard(AddressModel address, int dbIndex) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  address.name,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon:
                        Icon(Icons.edit, color: Theme.of(context).primaryColor),
                    onPressed: () {
                      Get.to(() => AddAdressScreen(
                            addressModel: address,
                            index: dbIndex,
                          ));
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await addressController.deleteAddressByIndex(dbIndex);
                    },
                  ),
                ],
              )
            ],
          ),
          if (address.defaultaddress)
            Container(
              margin: EdgeInsets.only(top: 4),
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "Default Address",
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          SizedBox(height: 8),
          Text(address.phone),
          SizedBox(height: 4),
          Text("${address.houseNo}, ${address.street}, ${address.landmark}"),
          Text("${address.city}, ${address.state} - ${address.pincode}"),
          SizedBox(height: 6),
          if (address.addresstype.length > 2)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                address.addresstype,
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_outline,
              size: 100,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              "You are not logged in!",
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Please login or register to access your profile and settings.",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.to(() => SignUpScreen3Email(),
                      arguments: {"redirect": "profile"});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Register",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Get.to(() => LoginScreen3(),
                      arguments: {"redirect": "profile"});
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: Theme.of(context).primaryColor, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final user = FirebaseAuth.instance.currentUser;
    final isGullak = appController.selectedCategoryText.value == 'Gullak';

    // If not logged in, show fallback UI handled by build method logic,
    // but this method is only called when user != null
    if (user == null) return const SizedBox.shrink();

    // Real-time listener for the user's document
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        // while loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data?.data() ?? <String, dynamic>{};
        final name = (data['name'] ?? data['fullName'] ?? '').toString().trim();
        final email = (data['email'] ?? user.email ?? '').toString().trim();
        final mobile =
            (data['mobile'] ?? data['phone'] ?? '').toString().trim();

        final displayName = name.isNotEmpty ? name : 'Your name';
        final displayEmail = email.isNotEmpty ? email : 'Email not added';
        final displayMobile = mobile.isNotEmpty ? mobile : 'Mobile not added';

        if (isGullak) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1B4D3E),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: SvgPicture.asset("assets/icons/avator.svg",
                        height: 55, width: 55),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1B4D3E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayMobile,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: const Color(0xFF1B4D3E).withOpacity(0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => ProfileEditPopup(
                        profile: "assets/icons/avator.svg",
                        name: displayName,
                        email: displayEmail,
                        phone: displayMobile,
                      ),
                    );
                  },
                  icon:
                      const Icon(Icons.edit_outlined, color: Color(0xFF1B4D3E)),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(
                        color: const Color(0xFF1B4D3E).withOpacity(0.1)),
                  ),
                ),
              ],
            ),
          );
        }

        // Standard Theme Header
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey,
                child: SvgPicture.asset("assets/icons/avator.svg",
                    height: 45, width: 45),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(displayName,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 4),
                  Text(displayEmail,
                      style: GoogleFonts.inter(color: Colors.grey)),
                  Text(displayMobile,
                      style: GoogleFonts.inter(color: Colors.grey)),
                ],
              ),
              const Spacer(),
              InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return ProfileEditPopup(
                          profile: "assets/icons/avator.svg",
                          name: displayName,
                          email: displayEmail,
                          phone: displayMobile,
                        );
                      },
                    );
                  },
                  child: const Icon(Icons.edit, size: 20))
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio: 3,
        children: [
          _buildGridItem("orders", 'Orders'),
          _buildGridItem("subscription", 'Subscription'),
          _buildGridItem("wallet", 'Wallet'),
        ],
      ),
    );
  }

  Widget _buildRecentItem(String imagePath, String label) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Display image with rounded corners
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          // Label below the image
          Text(
            label,
            style: GoogleFonts.inter(
              color: const Color(0xFF333333) /* Black-80 */,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentlyViewed() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Recently viewed'),
          const SizedBox(height: 8),
          SizedBox(
            // Adjust the height to ensure the image and label fit comfortably
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildRecentItem(
                    'assets/icons/recently_viewed/refrigerator.png',
                    'Refrigerator'),
                _buildRecentItem('assets/icons/recently_viewed/electronics.png',
                    'Electronics'),
                _buildRecentItem(
                    'assets/icons/recently_viewed/utensils.png', 'Utensils'),
                _buildRecentItem(
                    'assets/icons/recently_viewed/refrigerator.png',
                    'Furniture'),
                _buildRecentItem(
                    'assets/icons/recently_viewed/electronics.png', 'Clothes'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
    return _buildSectionList([
      {'title': 'Edit profile', 'path': 'user_profile'},
      {'title': 'Saved address', 'path': 'location_profile'},
      {'title': 'Saved cards & Wallets', 'path': 'saved_cards'},
    ]);
  }

  Widget _buildPreferences() {
    return _buildSectionList([
      {'title': 'Theme', 'path': 'theme'},
      {'title': 'Language (english)', 'path': 'language'},
      {'title': 'Notification', 'path': 'notify'},
    ]);
  }

  Widget _buildMyActivity() {
    return _buildSectionList([
      {'title': 'Reviews', 'path': 'review'},
      {'title': 'Give us feedback', 'path': 'feedback'},
    ]);
  }

  Widget _buildFeedbackSection() {
    return _buildSectionList([
      {'title': 'Terms, Policies and Licenses', 'path': 'terms'},
      {'title': 'Browse FAQs', 'path': 'faq'},
    ]);
  }

  Widget _buildSectionList(List<Map<String, dynamic>> items) {
    return Column(
      children: items.map((item) {
        return SettingsItem(
          title: item['title'],
          path: item['path'],
          onTap: () {
            // Handle tap
          },
        );
      }).toList(),
    );
  }

  Widget _buildStoreSettings() {
    return Obx(() {
      // Get current category
      final currentCategory = appController.selectedCategoryText.value;
      final currentStoreName =
          storeNameController.getStoreName(currentCategory);
      final isGullak = currentCategory == 'Gullak';

      if (currentCategory == 'Jewellery and gold' ||
          currentCategory == 'Gold and Jewellery 2' ||
          currentCategory == 'Accessories store') {
        return Column(
          children: [
            if (!isGullak) const DividerLine(),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Store Settings",
                    style: isGullak
                        ? GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1B4D3E))
                        : const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.store,
                            color: Theme.of(context).primaryColor),
                      ),
                      title: Text(
                        "Store Name",
                        style: GoogleFonts.inter(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        currentStoreName,
                        style: GoogleFonts.inter(color: Colors.grey[600]),
                      ),
                      trailing: const Icon(Icons.edit, color: Colors.grey),
                      onTap: () {
                        _showEditStoreNameDialog();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }

  void _showEditStoreNameDialog() {
    final currentCategory = appController.selectedCategoryText.value;
    final TextEditingController _nameController = TextEditingController(
      text: storeNameController.getStoreName(currentCategory),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Change Store Name"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "For: $currentCategory",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Store Name",
                  border: OutlineInputBorder(),
                  hintText: "Enter new store name",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  storeNameController.updateStoreName(
                      currentCategory, _nameController.text);
                  Navigator.pop(dialogContext);
                  Get.snackbar(
                    "Success",
                    "Store name updated to ${_nameController.text}",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Theme.of(context).primaryColor,
                    colorText: Colors.white,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
              ),
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLogoutButton() {
    final isGullak = appController.selectedCategoryText.value == 'Gullak';
    final primaryColor =
        isGullak ? const Color(0xFF1B4D3E) : Theme.of(context).primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        onPressed: () {
          // Logout action
          FirebaseAuth.instance.signOut();
          Get.offAll(() => LoginScreen3());
        },
        icon: Icon(
          Icons.logout_rounded,
          color: primaryColor,
          size: 20,
        ),
        label: Text(
          'Log out',
          style: isGullak
              ? GoogleFonts.plusJakartaSans(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                )
              : GoogleFonts.inter(
                  color: primaryColor /* Primary */,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          side: BorderSide(
              color: isGullak ? primaryColor.withOpacity(0.2) : primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: isGullak ? Colors.white : Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          color: const Color(0xFF191919) /* Black-90 */,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildGridItem(String path, String text) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F6F6),
      ),
      child: Center(
        child: ListTile(
          dense: true,
          leading: SvgPicture.asset(
            "assets/icons/$path.svg",
            height: 20,
            width: 20,
            colorFilter: (path == "wallet")
                ? null
                : ColorFilter.mode(
                    Theme.of(context).primaryColor, BlendMode.srcIn),
          ),
          title: Text(
            text,
            style: GoogleFonts.inter(
              color: const Color(0xFF333333) /* Black-80 */,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          onTap: () {
            if (text == "Subscription") appController.selectedMenu.value = 2;
            if (text == "Orders") appController.selectedMenu.value = 1;
            if (text == "Wallet") Get.to(() => WalletScreen());
          },
        ),
      ),
    );
  }

  BottomNavigationBar _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.repeat),
          label: 'Order Again',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.category),
          label: 'Categories',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
      ],
      onTap: (index) => setState(() => _currentIndex = index),
    );
  }
}

class DividerLine extends StatelessWidget {
  const DividerLine();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Divider(
      color: Colors.grey,
      height: screenHeight * 0.005,
      thickness: screenHeight * 0.001,
    );
  }
}

class SettingsItem extends StatelessWidget {
  final String title;
  final String path;
  final VoidCallback onTap;

  const SettingsItem({
    Key? key,
    required this.title,
    required this.path,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: SvgPicture.asset("assets/icons/$path.svg"),
          title: Text(
            title,
            style: GoogleFonts.inter(
              color: const Color(0xFF4C4C4C) /* Black-70 */,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
        ),
      ],
    );
  }
}

class AppVersionWidget extends StatefulWidget {
  const AppVersionWidget({super.key});

  @override
  State<AppVersionWidget> createState() => _AppVersionWidgetState();
}

class _AppVersionWidgetState extends State<AppVersionWidget> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${info.version} (${info.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    _loadAppVersion();
    return Text(
      _version.isEmpty ? 'Loading version...' : 'v$_version',
      style: const TextStyle(fontSize: 14, color: Colors.grey),
    );
  }
}
