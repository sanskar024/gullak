import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GullakOnboardingScreen extends StatefulWidget {
  const GullakOnboardingScreen({super.key});

  @override
  State<GullakOnboardingScreen> createState() => _GullakOnboardingScreenState();
}

class _GullakOnboardingScreenState extends State<GullakOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Widget> _pages = [
    const GullakOnboardingPage(
      title: "India’s No.1\nDigital Gold App",
      imageAsset: "assets/images/gullak_intro_1.png", // Placeholder
      color: Color(0xFFFFF8E1),
      isLogin: false,
    ),
    const GullakOnboardingPage(
      title: "100% guaranteed\nsecurity for gold",
      imageAsset: "assets/images/gullak_intro_2.png", // Placeholder
      color: Color(0xFFFFF8E1),
      isLogin: false,
    ),
    const GullakOnboardingPage(
      title: "Withdraw anytime in\nCash, Coin or Jewellery",
      imageAsset: "assets/images/gullak_intro_3.png", // Placeholder
      color: Color(0xFFFFF8E1),
      isLogin: false,
    ),
    const GullakLoginPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: _pages,
          ),

          // Indicators (Do not show on Login page)
          if (_currentPage < 3)
            Positioned(
              bottom: 120,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? const Color(0xFF1B4D3E)
                          : Colors.grey.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

          // "Get Started" Button (Only for first 3 pages)
          if (_currentPage < 3)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    _pageController.animateToPage(
                      _currentPage + 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D3E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Get Started",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GullakOnboardingPage extends StatelessWidget {
  final String title;
  final String imageAsset;
  final Color color;
  final bool isLogin;

  const GullakOnboardingPage({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.color,
    required this.isLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Gullak Logo Placeholder
              const Icon(Icons.savings_outlined,
                  color: Color(0xFFD4AF37), size: 24),
              const SizedBox(width: 8),
              Text(
                "Gullak",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF333333),
              height: 1.2,
            ),
          ),
          const Spacer(),
          // Illustration Placeholder
          Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.image,
                size: 100, color: Colors.grey.withOpacity(0.5)),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class GullakLoginPage extends StatefulWidget {
  const GullakLoginPage({super.key});

  @override
  State<GullakLoginPage> createState() => _GullakLoginPageState();
}

class _GullakLoginPageState extends State<GullakLoginPage> {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPhoneLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo
              Container(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 60,
                  width: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFCC00), // Yellow circle
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      "g",
                      style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'serif'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                "Welcome to\nGullak",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF4A4A4A),
                  height: 1.1,
                ),
              ),
              Text(
                "Let's start saving together",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  color: const Color(0xFF6D6D6D),
                ),
              ),
              const SizedBox(height: 48),

              if (_isPhoneLogin) ...[
                Text(
                  "What's your\nphone number?",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Text("+91",
                            style:
                                TextStyle(fontSize: 18, color: Colors.black)),
                      ),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      hintText: "Enter your phone number",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  "Enter your\ncredentials",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: "Email",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: "Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (_isPhoneLogin) {
                      authController
                          .loginWithPhone(_phoneController.text.trim());
                    } else {
                      authController.login(_emailController.text.trim(),
                          _passwordController.text.trim(), context, '');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D3E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Obx(() => authController.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isPhoneLogin ? "Get OTP" : "Login",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        )),
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: const [
                  Expanded(child: Divider(color: Colors.grey)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text("OR", style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 24),

              // Google Sign In
              SizedBox(
                height: 55,
                child: OutlinedButton(
                  onPressed: () {
                    // Implement Google Sign In logic or call controller
                    Get.snackbar(
                        "Coming Soon", "Google Sign in is under development");
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/google-icon.png',
                          height: 24,
                          errorBuilder: (c, e, s) =>
                              const Icon(Icons.g_mobiledata)),
                      const SizedBox(width: 12),
                      Text(
                        "Continue with Google",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Toggle Email/Phone
              TextButton(
                onPressed: () {
                  setState(() {
                    _isPhoneLogin = !_isPhoneLogin;
                  });
                },
                child: Text(
                  _isPhoneLogin
                      ? "Login with Email & Password"
                      : "Login with Phone Number",
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF1B4D3E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Center(
                child: Text(
                  "By proceeding, you accept the Terms and Conditions.\nRead the Privacy Policy here.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
