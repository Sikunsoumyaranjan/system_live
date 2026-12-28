import 'package:flutter/material.dart';

import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/explore/explore_screen.dart';

import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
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
      HomeScreen(onOpenProfile: () => changeTab(4)),
      const SizedBox.shrink(),
      const GoLiveScreen(),
      const PlaceholderScreen(title: 'Messages'),
      const ProfileScreen(),
    ];
  }

  void changeTab(int index) {
    setState(() {
      if (index == 1 && screens[index] is! ExploreScreen) {
        screens[index] = ExploreScreen(onOpenProfile: () => changeTab(4));
      }
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: IndexedStack(index: selectedIndex, children: screens),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: purple.withValues(alpha: .28)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(child: _navItem(Icons.home_rounded, 'Home', 0)),
              Expanded(child: _navItem(Icons.explore_outlined, 'Explore', 1)),
              Expanded(child: _goLiveButton()),
              Expanded(
                child: _navItem(
                  Icons.chat_bubble_outline_rounded,
                  'Messages',
                  3,
                ),
              ),
              Expanded(
                child: _navItem(Icons.person_outline_rounded, 'Profile', 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = selectedIndex == index;

    return GestureDetector(
      onTap: () => changeTab(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: selected ? pink : muted, size: 23),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: selected ? pink : muted,
              fontSize: 10,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _goLiveButton() {
    return Semantics(
      button: true,
      selected: selectedIndex == 2,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => changeTab(2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [pink, purple]),
                border: Border.all(color: const Color(0xFFD88AFF)),
                boxShadow: [
                  BoxShadow(color: pink.withValues(alpha: .40), blurRadius: 10),
                ],
              ),
              child: const Icon(
                Icons.videocam_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Go Live',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070619),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 22),
        ),
      ),
    );
  }
}
