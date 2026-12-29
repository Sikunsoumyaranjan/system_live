import 'package:flutter/material.dart';
import 'package:system_live/app/theme/app_theme.dart';

import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/chat/chat_screen.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';
import 'package:system_live/modules/profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    screens = [
      HomeScreen(onOpenProfile: () => changeTab(4)),
      const ChatScreen(),
      const GoLiveScreen(),
      const WalletScreen(),
      const ProfileScreen(),
    ];
  }

  void changeTab(int index) {
    if (index < 0 || index >= screens.length) return;

    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(22),
            ),
            border: const Border(
              top: BorderSide(
                color: AppColors.border,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _navItem(
                  Icons.home_rounded,
                  'Home',
                  0,
                ),
              ),
              Expanded(
                child: _navItem(
                  Icons.chat_bubble_outline_rounded,
                  'Chat',
                  1,
                ),
              ),
              Expanded(
                child: _goLiveButton(),
              ),
              Expanded(
                child: _navItem(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  3,
                ),
              ),
              Expanded(
                child: _navItem(
                  Icons.person_outline_rounded,
                  'Profile',
                  4,
                ),
              ),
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
      behavior: HitTestBehavior.opaque,
      onTap: () => changeTab(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 23,
            color: selected
                ? AppColors.pink
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight:
              selected ? FontWeight.w800 : FontWeight.w500,
              color: selected
                  ? AppColors.purple
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _goLiveButton() {
    final selected = selectedIndex == 2;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => changeTab(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.pink.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.videocam_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Go Live',
            style: TextStyle(
              color: selected
                  ? AppColors.purple
                  : AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}