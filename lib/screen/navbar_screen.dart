import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:my_app/screen/home_screen.dart';
import 'package:my_app/screen/meditation_screen.dart';
import 'package:my_app/screen/welcome_screen.dart';
import 'package:my_app/screen/chat_screen.dart';
import 'package:my_app/screen/news_screen.dart';



class NavbarScreen extends StatefulWidget {
  const NavbarScreen({super.key});

  @override
  State<NavbarScreen> createState() => _NavbarScreenState();
}

class   _NavbarScreenState extends State<NavbarScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    // เพิ่มหน้าจอที่ต้องการแสดงในแต่ละแท็บ
    Center(child: HomeScreen()),
    Center(child: ChatScreen()),
    Center(child: MeditationScreen()),
    Center(child: NewsScreen()),
    Center(child: WelcomeScreen()),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.white,
        color: Colors.orangeAccent,
        buttonBackgroundColor: Colors.orangeAccent,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 500),
        items: const <Widget>[
          Icon(Icons.home, size: 30),
          Icon(Icons.wechat, size: 30),
          Icon(Icons.settings, size: 30),
          Icon(Icons.newspaper, size: 30),
          Icon(Icons.person, size: 30),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        ),
      );
  }
}