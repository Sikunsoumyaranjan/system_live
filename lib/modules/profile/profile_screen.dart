import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color bg = Color(0xFF070619);
  static const Color surface = Color(0xFF17132F);
  static const Color pink = Color(0xFFFF27C8);
  static const Color purple = Color(0xFF9B25FF);
  static const Color blue = Color(0xFF00CFFF);
  static const Color muted = Color(0xFFAAA6C5);

  void _demoMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message - Demo only'),
        backgroundColor: purple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _demoMessage(context, 'Settings'),
                    icon: const Icon(Icons.settings_outlined,
                        color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [pink, purple, blue],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: purple.withOpacity(0.35),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        radius: 53,
                        backgroundColor: surface,
                        child: Icon(
                          Icons.person_rounded,
                          size: 58,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'SYSTEM LIVE User',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      '@systemlive_user',
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 6),
                      decoration: BoxDecoration(
                        color: purple.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'DEMO ACCOUNT',
                        style: TextStyle(
                          color: pink,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(value: '1.2K', label: 'Followers'),
                    _ProfileStat(value: '320', label: 'Following'),
                    _ProfileStat(value: '8.5K', label: 'Likes'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      title: 'Edit Profile',
                      icon: Icons.edit_outlined,
                      onTap: () => _demoMessage(context, 'Edit Profile'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      title: 'Share Profile',
                      icon: Icons.share_outlined,
                      onTap: () => _demoMessage(context, 'Share Profile'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              const Text(
                'Creator Studio',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              _MenuTile(
                icon: Icons.video_library_outlined,
                title: 'My Videos',
                subtitle: 'Manage your uploaded videos',
                onTap: () => _demoMessage(context, 'My Videos'),
              ),
              _MenuTile(
                icon: Icons.live_tv_rounded,
                title: 'My Live Streams',
                subtitle: 'View your live streaming history',
                onTap: () => _demoMessage(context, 'My Live Streams'),
              ),
              _MenuTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Earnings',
                subtitle: 'Check your creator earnings',
                onTap: () => Navigator.pushReplacementNamed(
                    context, '/wallet'),
              ),

              const SizedBox(height: 25),
              const Text(
                'General',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Account and app preferences',
                onTap: () => _demoMessage(context, 'Settings'),
              ),
              _MenuTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'Get assistance',
                onTap: () => _demoMessage(context, 'Help & Support'),
              ),
              _MenuTile(
                icon: Icons.info_outline_rounded,
                title: 'About SYSTEM LIVE',
                subtitle: 'App information',
                onTap: () => _demoMessage(context, 'About SYSTEM LIVE'),
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  'SYSTEM LIVE • Version 1.0.0 Demo',
                  style: TextStyle(color: muted.withOpacity(0.7), fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNavigation(context),
    );
  }

  Widget _bottomNavigation(BuildContext context) {
    return Container(
      height: 75,
      decoration: const BoxDecoration(
        color: Color(0xFF100B24),
        border: Border(top: BorderSide(color: Color(0xFF292044))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, Icons.home_rounded, 'Home', 0, '/home'),
          _navItem(context, Icons.explore_rounded, 'Explore', 1, '/explore'),
          GestureDetector(
            onTap: () => Navigator.pushReplacementNamed(context, '/go-live'),
            child: Container(
              height: 53,
              width: 53,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [pink, purple, blue]),
                boxShadow: [
                  BoxShadow(color: purple, blurRadius: 15),
                ],
              ),
              child: const Icon(Icons.videocam_rounded,
                  color: Colors.white, size: 28),
            ),
          ),
          _navItem(context, Icons.wallet_rounded, 'Wallet', 3, '/wallet'),
          _navItem(context, Icons.person_rounded, 'Profile', 4, '/profile'),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, String label,
      int index, String route) {
    final selected = index == 4;
    return GestureDetector(
      onTap: () => Navigator.pushReplacementNamed(context, route),
      child: SizedBox(
        width: 65,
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
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(label,
            style: const TextStyle(color: Color(0xFFAAA6C5), fontSize: 12)),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: const LinearGradient(
            colors: [Color(0xFF9B25FF), Color(0xFFFF27C8)],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 7),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 3),
      onTap: onTap,
      leading: Container(
        height: 43,
        width: 43,
        decoration: BoxDecoration(
          color: const Color(0xFF9B25FF).withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFFFF27C8)),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Color(0xFFAAA6C5), fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFFAAA6C5)),
    );
  }
}