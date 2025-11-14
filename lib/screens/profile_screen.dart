import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cluckandegg/main.dart';
import 'package:cluckandegg/screens/login_screen3.dart';
import 'package:cluckandegg/screens/my_orders_screen.dart';
import 'package:cluckandegg/screens/signup_screen_email.dart';
import 'package:cluckandegg/screens/wallet_screen.dart';
import 'package:cluckandegg/utils/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'home_menu.dart';
import 'mysubscriptions.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final appController = Get.find<AppScreenController>();
  int _currentIndex = 3; // Assuming Profile is 4th item
  var user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 2,
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Profile',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: (user == null)
          ? _buildProfileLoginPrompt(context)
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DividerLine(),
                  _buildProfileHeader(),
                  const DividerLine(),
                  _buildOrdersSection(),
                  /*   const DividerLine(),
            _buildSectionTitle('Account Settings'),
            _buildAccountSettings(),
            const DividerLine(),
            _buildSectionTitle('Preference'),
            _buildPreferences(),
            const DividerLine(),
            _buildSectionTitle('My Activity'),
            _buildMyActivity(),
            const DividerLine(),
            _buildSectionTitle('Feedback and Information'),
            _buildFeedbackSection(),*/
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
                      // optional: show dialog or call/email directly
                    },
                  ),
                  const DividerLine(),
                  SizedBox(
                    height: 10,
                  ),
                  _buildLogoutButton(),
                  SizedBox(
                    height: 10,
                  ),
                  Center(child: AppVersionWidget()),
                  SizedBox(
                    height: 100,
                  )
                ],
              ),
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
                  backgroundColor: AppColors.primaryGreen,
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
                  side:
                      const BorderSide(color: AppColors.primaryGreen, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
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

    // If not logged in, show fallback UI
    if (user == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Row(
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
                Text('Guest',
                    style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Not signed in',
                    style: GoogleFonts.inter(color: Colors.grey)),
              ],
            ),
          ],
        ),
      );
    }

    // Real-time listener for the user's document
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        // while loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Row(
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
                    Text('Loading...',
                        style: GoogleFonts.inter(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('', style: GoogleFonts.inter(color: Colors.grey)),
                  ],
                ),
              ],
            ),
          );
        }

        // If doc doesn't exist or no data, show defaults
        final data = snapshot.data?.data() ?? <String, dynamic>{};

        final name = (data['name'] ?? data['fullName'] ?? '').toString().trim();
        final email = (data['email'] ?? user.email ?? '').toString().trim();
        final mobile =
            (data['mobile'] ?? data['phone'] ?? '').toString().trim();

        // friendly fallbacks when keys are missing or empty
        final displayName = name.isNotEmpty ? name : 'Your name';
        final displayEmail = email.isNotEmpty ? email : 'Email not added';
        final displayMobile = mobile.isNotEmpty ? mobile : 'Mobile not added';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey,
                // ignoring profile pic as requested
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: SizedBox(
        height: 120,
        child: GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 3,
          children: [
            _buildGridItem("orders", 'Orders'),
            _buildGridItem("subscription", 'Subscription'),
            _buildGridItem("wallet", 'Wallet'),
            // _buildGridItem("discount", 'Order Again'),
            // _buildGridItem("help", 'Help center'),
          ],
        ),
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

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        onPressed: () {
          // Logout action
          FirebaseAuth.instance.signOut();
          Get.offAll(() => LoginScreen3());
        },
        icon: Icon(
          Icons.logout,
          color: AppColors.primaryGreen,
          size: 25,
        ),
        label: Text(
          'Log out',
          style: GoogleFonts.inter(
            color: AppColors.primaryGreen /* Primary */,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: Size(double.infinity, 50),
          side: BorderSide(color: AppColors.primaryGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.transparent,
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
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        // borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: ListTile(
          leading: SvgPicture.asset("assets/icons/$path.svg"),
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
      selectedItemColor: Colors.green,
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
