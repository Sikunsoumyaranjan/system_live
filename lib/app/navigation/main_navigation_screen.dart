import 'package:flutter/material.dart';

import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/explore/explore_screen.dart';

// We will connect these screens when their files are ready.
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  static const Color bg = Color(0xFF070619);
  static const Color card = Color(0xFF100B24);
  static const Color pink = Color(0xFFFF27C8);
  static const Color purple = Color(0xFF9B25FF);
  static const Color muted = Color(0xFFB9B4D0);

  int selectedIndex = 0;

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    screens = [
      const HomeScreen(),
      const ExploreScreen(),
      const GoLiveScreen(),
      const PlaceholderScreen(title: 'Messages'),
      const ProfileScreen(),
    ];
  }

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: card,
            border: Border(
              top: BorderSide(
                color: purple.withOpacity(0.35),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', 0),
              _navItem(Icons.explore_rounded, 'Explore', 1),
              _goLiveButton(),
              _navItem(Icons.message_rounded, 'Messages', 3),
              _navItem(Icons.person_rounded, 'Profile', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
      IconData icon,
      String label,
      int index,
      ) {
    final selected = selectedIndex == index;

    return GestureDetector(
      onTap: () => changeTab(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? pink : muted,
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? pink : muted,
                fontSize: 10,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goLiveButton() {
    return GestureDetector(
      onTap: () => changeTab(2),
      child: Container(
        width: 49,
        height: 49,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [pink, purple],
          ),
          boxShadow: [
            BoxShadow(
              color: pink.withOpacity(0.35),
              blurRadius: 14,
            ),
          ],
        ),
        child: const Icon(
          Icons.videocam_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070619),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
          ),
        ),
      ),
    );
  }
}