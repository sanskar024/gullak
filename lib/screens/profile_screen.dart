import 'package:cluckandegg/main.dart';
import 'package:cluckandegg/screens/my_orders_screen.dart';
import 'package:cluckandegg/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import 'mysubscriptions.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 3; // Assuming Profile is 4th item

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop(); // Or Get.back() if using GetX
          },
        ),
        titleSpacing: 2,
        title: Text(
          'Profile',
          style: GoogleFonts.inter(fontSize: 18,fontWeight: FontWeight.w500),
        ),

      ),
      backgroundColor: Colors.white,

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DividerLine(),
            _buildProfileHeader(),
            const DividerLine(),
            _buildOrdersSection(),
            const DividerLine(),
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
            _buildFeedbackSection(),
            const DividerLine(),
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }



  Widget _buildProfileHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            // backgroundImage: AssetImage('assets/profile_placeholder.png'),
            backgroundColor: Colors.grey,
            child: SvgPicture.asset("assets/icons/avator.svg",height: 45,width: 45,),

          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rubika v',
                  style:GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('rubika@gmail.com', style: GoogleFonts.inter(color: Colors.grey)),
              Text('2345168206', style: GoogleFonts.inter(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      child: SizedBox(
        height: 110,
        child: GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 3,
          children: [
            _buildGridItem("orders", 'Orders'),
            _buildGridItem("subscription", 'Subscription'),
            _buildGridItem("discount", 'Order Again'),
            _buildGridItem("help", 'Help center'),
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
                _buildRecentItem('assets/icons/recently_viewed/refrigerator.png', 'Refrigerator'),
                _buildRecentItem('assets/icons/recently_viewed/electronics.png', 'Electronics'),
                _buildRecentItem('assets/icons/recently_viewed/utensils.png', 'Utensils'),
                _buildRecentItem('assets/icons/recently_viewed/refrigerator.png', 'Furniture'),
                _buildRecentItem('assets/icons/recently_viewed/electronics.png', 'Clothes'),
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
      {'title': 'Theme',  'path': 'theme'},
      {'title': 'Language (english)',  'path': 'language'},
      {'title': 'Notification',  'path': 'notify'},
    ]);
  }

  Widget _buildMyActivity() {
    return _buildSectionList([
      {'title': 'Reviews',  'path': 'review'},
      {'title': 'Give us feedback',  'path': 'feedback'},
    ]);
  }

  Widget _buildFeedbackSection() {
    return _buildSectionList([
      {'title': 'Terms, Policies and Licenses',  'path': 'terms'},
      {'title': 'Browse FAQs',  'path': 'faq'},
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
        },
        icon: Icon(Icons.logout, color:AppColors.primaryGreen, size: 25,),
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
      child: Text(title,
        style: GoogleFonts.inter(
          color: const Color(0xFF191919) /* Black-90 */,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),),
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
          title: Text(text, style: GoogleFonts.inter(
            color: const Color(0xFF333333) /* Black-80 */,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),),
          onTap: () {
            if(text=="Subscription")
              Get.to(()=>MySubscriptions());
            if(text=="Orders")
              Get.to(()=>MyOrdersScreen());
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
          leading:SvgPicture.asset("assets/icons/$path.svg"),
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