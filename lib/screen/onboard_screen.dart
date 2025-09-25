import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:my_app/screen/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final introKey = GlobalKey<IntroductionScreenState>();
  int currentPage = 0; // เก็บ index ของหน้า

  final List<PageViewModel> pages = [];

  @override
  void initState() {
    super.initState();

    pages.addAll([
      // ✅ หน้าแรก
      PageViewModel(
        titleWidget: const SizedBox.shrink(),
        bodyWidget: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("lib/images/LOGO.jpg", height: 150, width: 150),
            const SizedBox(height: 24),
            Image.asset("lib/images/first.jpg", height: 300, width: 300),
            const SizedBox(height: 32),
            const Text(
              "Track your work\nand get the result",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Remember to keep track of your professional accomplishments.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ],
        ),
        decoration: const PageDecoration(
          pageColor: Color.fromRGBO(255, 171, 64, 1),
        ),
      ),

      // ✅ หน้าสอง
      PageViewModel(
        titleWidget: const SizedBox.shrink(),
        bodyWidget: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("lib/images/LOGO.jpg", height: 150, width: 150),
            const SizedBox(height: 24),
            Image.asset("lib/images/second.jpg", height: 300, width: 300),
            const SizedBox(height: 32),
            const Text(
              "Stay organized\nwith team",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "But understanding the contributions our colleagues make to our teams and companies.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ],
        ),
        decoration: const PageDecoration(
          pageColor: Color.fromRGBO(255, 171, 64, 1),
        ),
      ),

      // ✅ หน้าที่สาม
      PageViewModel(
        titleWidget: const SizedBox.shrink(),
        bodyWidget: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("lib/images/LOGO.jpg", height: 150, width: 150),
            const SizedBox(height: 24),
            Image.asset("lib/images/Done.jpg", height: 350, width: 350),
            const SizedBox(height: 32),
            const Text(
              "Grow with Consistency.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Save your entries, track your emotions, and see how far you’ve come.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ],
        ),
        decoration: const PageDecoration(
          pageColor: Color.fromRGBO(255, 171, 64, 1),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IntroductionScreen(
        key: introKey,
        pages: pages,
        globalBackgroundColor: Colors.orangeAccent,
        dotsDecorator: const DotsDecorator(
          size: Size(10, 10),
          color: Colors.black26,
          activeSize: Size(24, 10),
          activeColor: Colors.black87,
          activeShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(25.0)),
          ),
        ),
        showSkipButton: false,
        showNextButton: false,
        showDoneButton: false,
        onChange: (index) {
          setState(() {
            currentPage = index;
          });
        },
        globalFooter: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (currentPage != pages.length - 1) ...[
                _buildGradientButton("SKIP", () {
                  introKey.currentState?.skipToEnd();
                }),
                _buildGradientButton("NEXT", () {
                  introKey.currentState?.next();
                }),
              ] else
                Expanded(
                  child: _buildGradientButton("START", () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ModernLoginPage(),
                      ),
                    );
                  }),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromARGB(255, 255, 252, 248),
              Color.fromARGB(255, 255, 249, 248),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.orangeAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
