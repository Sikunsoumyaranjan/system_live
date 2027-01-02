import 'package:flutter/material.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/chat/chat_screen.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';
import 'package:system_live/modules/profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int selectedIndex = 0;
  bool _goLiveOpen = false;

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    screens = [
      HomeScreen(onOpenProfile: () => changeTab(3)),
      ChatScreen(onOpenProfile: () => changeTab(3)),
      WalletScreen(onGoLive: _openGoLive),
      ProfileScreen(onOpenWallet: () => changeTab(2), onGoLive: _openGoLive),
    ];
  }

  void changeTab(int index) {
    if (index < 0 || index >= screens.length) return;

    setState(() {
      selectedIndex = index;
    });
  }

  Future<void> _openGoLive() async {
    if (_goLiveOpen) return;

    _goLiveOpen = true;
    try {
      await Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const GoLiveScreen()));
    } finally {
      _goLiveOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            border: const Border(
              top: BorderSide(color: AppColors.border, width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(child: _navItem(Icons.home_outlined, 'Home', 0)),
              Expanded(
                child: _navItem(Icons.chat_bubble_outline_rounded, 'Chat', 1),
              ),
              Expanded(child: _goLiveButton()),
              Expanded(
                child: _navItem(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  2,
                ),
              ),
              Expanded(
                child: _navItem(
                  Icons.person_outline_rounded,
                  'Profile',
                  3,
                  activeIcon: Icons.person_rounded,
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
    int index, {
    IconData? activeIcon,
  }) {
    final selected = selectedIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => changeTab(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? activeIcon ?? icon : icon,
            size: 23,
            color: selected ? entryAccent : entryInk,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: selected ? entryAccent : entryInk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _goLiveButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openGoLive,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: entryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.pink.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.videocam_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Go Live',
            style: TextStyle(
              color: entryInk,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
