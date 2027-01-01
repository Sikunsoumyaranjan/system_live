import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/modules/profile/notification_settings_screen.dart';
import 'package:system_live/modules/profile/privacy_settings_screen.dart';
import 'package:system_live/modules/profile/language_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color primary = Color(0xFF9147D8);
  static const Color pink = Color(0xFFE45BAF);
  static const Color background = Color(0xFFFFFCFF);
  static const Color textColor = Color(0xFF292337);
  static const Color muted = Color(0xFF898493);
  static const Color border = Color(0xFFECE7F0);

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  bool isLoggingOut = false;

  Future<void> _logout() async {
    if (isLoggingOut) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await storage.delete(key: 'auth_token');
      await storage.delete(key: 'auth_mode');

      if (!mounted) return;

      Get.offAllNamed(AppRoutes.splash);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoggingOut = false;
      });

      Get.snackbar(
        'Logout Failed',
        'Unable to clear your login session. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white,
        colorText: textColor,
      );
    }
  }

  void _showLogoutConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Logout?',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to logout from SYSTEM LIVE?',
          style: TextStyle(
            color: muted,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: muted),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFFE05291),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  void _openNotifications() {
    Get.to(() => const NotificationSettingsScreen());
  }

  void _openPrivacy() {
    Get.to(() => const PrivacySettingsScreen());
  }

  void _openLanguage() {
    Get.to(() => const LanguageSettingsScreen());
  }

  void _openPersonalInformation() {
    Get.toNamed(AppRoutes.profileCreation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: textColor,
          ),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: textColor,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        children: [
          _sectionTitle('Account Settings'),

          _settingsTile(
            Icons.person_outline,
            'Personal Information',
            'Manage your profile details',
            _openPersonalInformation,
          ),

          _settingsTile(
            Icons.lock_outline,
            'Change Password',
            'Update your account password',
                () => _showMessage('Change Password'),
          ),

          _settingsTile(
            Icons.phone_android_outlined,
            'Phone Number',
            'Manage your registered number',
                () => _showMessage('Phone Number'),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Preferences'),

          _settingsTile(
            Icons.notifications_none,
            'Notifications',
            'Manage notification preferences',
            _openNotifications,
          ),

          _settingsTile(
            Icons.privacy_tip_outlined,
            'Privacy',
            'Control your privacy settings',
            _openPrivacy,
          ),

          _settingsTile(
            Icons.language,
            'Language',
            'Choose your preferred language',
            _openLanguage,
          ),

          const SizedBox(height: 24),

          _sectionTitle('Help & Support'),

          _settingsTile(
            Icons.help_outline,
            'Help Center',
            'Find answers to common questions',
                () => _showMessage('Help Center'),
          ),

          _settingsTile(
            Icons.support_agent,
            'Contact Support',
            'Get help from our support team',
                () => _showMessage('Contact Support'),
          ),

          _settingsTile(
            Icons.description_outlined,
            'Terms & Conditions',
            'Read our terms and policies',
                () => _showMessage('Terms & Conditions'),
          ),

          _settingsTile(
            Icons.info_outline,
            'About SYSTEM LIVE',
            'App version 1.0.0',
            _showAbout,
          ),

          const SizedBox(height: 28),

          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isLoggingOut
                ? null
                : _showLogoutConfirmation,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF2F7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFF5DCE9),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.logout,
                    color: Color(0xFFE05291),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        color: Color(0xFFE05291),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isLoggingOut)
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: pink,
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFFE05291),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Center(
            child: Text(
              'SYSTEM LIVE • Version 1.0.0',
              style: TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: textColor,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _settingsTile(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFF3EAFE),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: primary,
            size: 23,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: muted,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showAbout() {
    Get.dialog(
      AlertDialog(
        title: const Text('SYSTEM LIVE'),
        content: const Text(
          'Connect, stream and share your moments with SYSTEM LIVE.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    Get.snackbar(
      message,
      'This feature is coming soon.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      colorText: textColor,
    );
  }
}