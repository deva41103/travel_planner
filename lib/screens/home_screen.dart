import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/login.dart';
import 'dashboard_screen.dart';
import 'destinations_screen.dart';
import 'mytrip_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),     // index 0 → Home
    DestinationsScreen(),  // index 1
    MyTripScreen(),        // index 2
  ];

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // 🔒 disable back button
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Smart Travel Planner"),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: logout,
            )
          ],
        ),

        body: _pages[_currentIndex],

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.place),
              label: "Destinations",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.card_travel),
              label: "My Trip",
            ),
          ],
        ),
      ),
    );
  }
}
