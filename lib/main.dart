import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kitab_ambaar/splash_screen.dart';
import 'screens/contact_us_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/blog_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget for the app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kitab Ambaar',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF7F9F9),
      ),

      /// ✅ FIRST SCREEN
      initialRoute: "/splash",

      /// ✅ SAFE NAVIGATION MAP
      routes: {
        "/splash": (_) => const SplashScreen(),
        "/main": (_) => const MainScreen(),
      },

      /// ✅ Smart routing for all future screens
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case "/home":
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case "/search":
            return MaterialPageRoute(builder: (_) => const SearchScreen());
          case "/blog":
            return MaterialPageRoute(builder: (_) => const BlogScreen());
          case "/contact":
            return MaterialPageRoute(builder: (_) => const ContactScreen());
          case "/about":
            return MaterialPageRoute(builder: (_) => const AboutScreen());
        }
        return null;
      },
    );
  }
}

/// ✅ Main Screen Controller
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = const [
    HomeScreen(),
    SearchScreen(),
    BlogScreen(),
    ContactScreen(),
    AboutScreen(),
  ];

  /// ✅ Navigation state now controlled here
  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _tabs[_selectedIndex],

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.82),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),

              /// ✅ UI is unchanged here
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(Icons.home_rounded, "Home", 0),
                  _buildNavItem(Icons.search_rounded, "Search", 1),
                  _buildNavItem(Icons.article_rounded, "Blog", 2),
                  _buildNavItem(Icons.phone_rounded, "Contact", 3),
                  _buildNavItem(Icons.info_outline_rounded, "About", 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Small improvement inside existing function
  Widget _buildNavItem(IconData icon, String label, int index) {
    bool active = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onNavTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: active ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: active ? Colors.white.withOpacity(0.28) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 26,
              color: active ? Colors.white : Colors.white70,
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
