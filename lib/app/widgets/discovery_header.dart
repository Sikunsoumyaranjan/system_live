import 'package:flutter/material.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';

class DiscoveryHeader extends StatelessWidget {
  const DiscoveryHeader({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  static const _background = Color(0xFF070617);
  static const _surface = Color(0xFF18152E);
  static const _purple = Color(0xFFAA3DFA);
  static const _muted = Color(0xFFBFB6D5);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                'assets/creators/system_live_logo.png',
                width: 36,
                height: 38,
              ),
              const SizedBox(width: 5),
              const Flexible(
                child: Text(
                  'SYSTEM\nLIVE',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        Tooltip(
          message: 'Open Wallet',
          child: Material(
            color: const Color(0xFF181029),
            shape: const StadiumBorder(
              side: BorderSide(color: Color(0xFF533574)),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => _openWallet(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(7, 4, 5, 4),
                child: Row(
                  children: const [
                    Icon(
                      Icons.monetization_on_rounded,
                      size: 20,
                      color: Color(0xFFFFC452),
                    ),
                    SizedBox(width: 4),
                    Text(
                      WalletScreen.previewBalance,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.add_circle_rounded, size: 19, color: _purple),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _openNotifications(context),
          icon: const Icon(Icons.notifications_none_rounded),
          color: Colors.white,
        ),
        IconButton(
          tooltip: 'Open Profile',
          onPressed: onOpenProfile,
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(36, 42),
          ),
          icon: CircleAvatar(
            radius: 14,
            backgroundColor: _surface,
            child: const Icon(Icons.person_rounded, color: _muted, size: 18),
          ),
        ),
      ],
    );
  }

  void _openWallet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _background,
      builder: (context) =>
          const FractionallySizedBox(heightFactor: .9, child: WalletScreen()),
    );
  }

  void _openNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: _surface,
      builder: (context) => const SafeArea(
        child: ListTile(
          title: Text('Notifications'),
          subtitle: Text('No notifications yet'),
        ),
      ),
    );
  }
}
