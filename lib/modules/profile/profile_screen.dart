import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/services/api_services.dart';

class ProfileColors {
  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color navy = Color(0xFF25213B);
  static const Color grey = Color(0xFF858096);
  static const Color border = Color(0xFFECE5F5);
  static const Color lightPurple = Color(0xFFF5F0FF);
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _signingOut = false;

  Future<void> _logout() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await ApiService.clearToken();
      if (mounted) Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
    }
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message • Demo only'),
        backgroundColor: ProfileColors.navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Profile',
                      style: TextStyle(
                        color: ProfileColors.navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.onboarding),
                    child: const Text('Sign in'),
                  ),
                  IconButton(
                    onPressed: () => _message(context, 'Settings'),
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: ProfileColors.navy,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            ProfileColors.pink,
                            ProfileColors.purple,
                          ],
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 51,
                        backgroundColor: ProfileColors.lightPurple,
                        child: Icon(
                          Icons.person_rounded,
                          size: 57,
                          color: ProfileColors.purple,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'SYSTEM LIVE User',
                      style: TextStyle(
                        color: ProfileColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      '@systemlive_user',
                      style: TextStyle(
                        color: ProfileColors.grey,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'DEMO ACCOUNT',
                        style: TextStyle(
                          color: ProfileColors.pink,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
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
                  color: const Color(0xFFFFFBFE),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: ProfileColors.border,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(
                      value: '1.2K',
                      label: 'Followers',
                    ),
                    _ProfileStat(
                      value: '320',
                      label: 'Following',
                    ),
                    _ProfileStat(
                      value: '8.5K',
                      label: 'Likes',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      title: 'Edit Profile',
                      icon: Icons.edit_outlined,
                      onTap: () => _message(
                        context,
                        'Edit Profile',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      title: 'Share Profile',
                      icon: Icons.share_outlined,
                      onTap: () => _message(
                        context,
                        'Share Profile',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const _SectionTitle(title: 'Creator Studio'),

              const SizedBox(height: 10),

              _MenuTile(
                icon: Icons.video_library_outlined,
                title: 'My Videos',
                subtitle: 'Manage your uploaded videos',
                onTap: () => _message(context, 'My Videos'),
              ),

              _MenuTile(
                icon: Icons.live_tv_rounded,
                title: 'My Live Streams',
                subtitle: 'View your live streaming history',
                onTap: () => _message(context, 'My Live Streams'),
              ),

              _MenuTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Earnings',
                subtitle: 'Check your creator earnings',
                onTap: () => _message(context, 'Creator Earnings'),
              ),

              const SizedBox(height: 25),

              const _SectionTitle(title: 'General'),

              const SizedBox(height: 10),

              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Account and app preferences',
                onTap: () => _message(context, 'Settings'),
              ),

              _MenuTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'Get assistance',
                onTap: () => _message(context, 'Help & Support'),
              ),

              _MenuTile(
                icon: Icons.info_outline_rounded,
                title: 'About SYSTEM LIVE',
                subtitle: 'App information',
                onTap: () => _message(context, 'About SYSTEM LIVE'),
              ),

              _MenuTile(
                icon: Icons.logout_rounded,
                title: _signingOut ? 'Signing out…' : 'Logout',
                subtitle: 'Sign out of your account',
                iconColor: ProfileColors.pink,
                onTap: _logout,
              ),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'SYSTEM LIVE • Version 1.0.0 Demo',
                  style: TextStyle(
                    color: ProfileColors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: ProfileColors.navy,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: ProfileColors.navy,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: ProfileColors.grey,
            fontSize: 11,
          ),
        ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                ProfileColors.pink,
                ProfileColors.purple,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 17,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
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
  final Color iconColor;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = ProfileColors.purple,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: 3,
      ),
      onTap: onTap,
      leading: Container(
        height: 43,
        width: 43,
        decoration: BoxDecoration(
          color: ProfileColors.lightPurple,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 21,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: ProfileColors.navy,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: ProfileColors.grey,
          fontSize: 11,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: ProfileColors.grey,
        size: 21,
      ),
    );
  }
}
