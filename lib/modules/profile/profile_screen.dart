import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/services/profile_api-service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color background = Color(0xFFFFFBFF);
  static const Color surface = Colors.white;
  static const Color purple = Color(0xFF8B45D9);
  static const Color pink = Color(0xFFEC70B5);
  static const Color lightPurple = Color(0xFFF2E9FF);
  static const Color textPrimary = Color(0xFF29213A);
  static const Color textSecondary = Color(0xFF81788F);
  static const Color border = Color(0xFFECE4F4);

  Map<String, dynamic> profile = {};
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result =
      await ProfileApiService.instance.getMyProfile();

      if (!mounted) return;

      setState(() {
        profile = Map<String, dynamic>.from(result);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> editProfile() async {
    final result = await Get.toNamed<bool>(
      AppRoutes.profileCreation,
    );

    if (result == true) {
      await loadProfile();
    }
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }

  String get fullName {
    final value = profile['full_name']?.toString().trim();

    return value == null || value.isEmpty
        ? 'SYSTEM LIVE User'
        : value;
  }

  String get username {
    final value = profile['username']?.toString().trim();

    return value == null || value.isEmpty
        ? '@username'
        : '@$value';
  }

  String get profileImage {
    return profile['profile_image']?.toString().trim() ?? '';
  }

  Widget _profilePhoto() {
    final imageUrl = profileImage;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [pink, purple, Color(0xFFB99AF5)],
        ),
      ),
      child: CircleAvatar(
        radius: 53,
        backgroundColor: lightPurple,
        child: ClipOval(
          child: imageUrl.isNotEmpty &&
              (imageUrl.startsWith('https://') ||
                  imageUrl.startsWith('http://'))
              ? Image.network(
            imageUrl,
            width: 106,
            height: 106,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;

              return const Center(
                child: SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: purple,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return _defaultProfileIcon();
            },
          )
              : _defaultProfileIcon(),
        ),
      ),
    );
  }

  Widget _defaultProfileIcon() {
    return Container(
      width: 106,
      height: 106,
      color: lightPurple,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        color: purple,
        size: 58,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: isLoading
            ? const Center(
          child: CircularProgressIndicator(color: purple),
        )
            : errorMessage != null
            ? _errorView()
            : RefreshIndicator(
          color: purple,
          onRefresh: loadProfile,
          child: SingleChildScrollView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              18,
              18,
              18,
              28,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 25),
                _profileHeader(),
                const SizedBox(height: 25),
                _statsCard(),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        'Edit Profile',
                        Icons.edit_outlined,
                        editProfile,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _actionButton(
                        'Share Profile',
                        Icons.share_outlined,
                            () => _showMessage(
                          'Share Profile',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _sectionTitle('Creator Studio'),
                const SizedBox(height: 12),
                _menuTile(
                  Icons.video_library_outlined,
                  'My Videos',
                  'Manage your uploaded videos',
                      () => _showMessage('My Videos'),
                ),
                _menuTile(
                  Icons.live_tv_outlined,
                  'My Live Streams',
                  'View your live streaming history',
                      () => _showMessage('My Live Streams'),
                ),
                _menuTile(
                  Icons.account_balance_wallet_outlined,
                  'Earnings',
                  'Check your creator earnings',
                      () => _showMessage('Earnings'),
                ),
                const SizedBox(height: 25),
                _sectionTitle('General'),
                const SizedBox(height: 12),
                _menuTile(
                  Icons.settings_outlined,
                  'Settings',
                  'Account and app preferences',
                  openSettings,
                ),
                _menuTile(
                  Icons.help_outline_rounded,
                  'Help & Support',
                  'Get assistance',
                      () => _showMessage('Help & Support'),
                ),
                _menuTile(
                  Icons.info_outline_rounded,
                  'About SYSTEM LIVE',
                  'App information',
                      () => _showMessage(
                    'About SYSTEM LIVE',
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'SYSTEM LIVE • Version 1.0.0',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'My Profile',
          style: TextStyle(
            color: textPrimary,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        IconButton(
          onPressed: openSettings,
          icon: const Icon(
            Icons.settings_outlined,
            color: purple,
          ),
        ),
      ],
    );
  }

  Widget _profileHeader() {
    return Center(
      child: Column(
        children: [
          _profilePhoto(),
          const SizedBox(height: 14),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            username,
            style: const TextStyle(
              color: textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'SYSTEM LIVE MEMBER',
              style: TextStyle(
                color: purple,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 19),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ProfileStat(value: '0', label: 'Followers'),
          _ProfileStat(value: '0', label: 'Following'),
          _ProfileStat(value: '0', label: 'Likes'),
        ],
      ),
    );
  }

  Widget _actionButton(
      String title,
      IconData icon,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: const LinearGradient(
            colors: [purple, pink],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 17),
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
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: textPrimary,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _menuTile(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: purple),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: textSecondary,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: textSecondary,
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: purple,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load your profile',
              style: TextStyle(
                color: textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadProfile,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message is coming soon.'),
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
            color: Color(0xFF29213A),
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF81788F),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}