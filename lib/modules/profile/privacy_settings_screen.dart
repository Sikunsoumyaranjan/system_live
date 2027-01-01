import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() =>
      _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState
    extends State<PrivacySettingsScreen> {
  static const Color background = Color(0xFFFFFBFF);
  static const Color purple = Color(0xFF8B45D9);
  static const Color lightPurple = Color(0xFFF2E9FF);
  static const Color textPrimary = Color(0xFF29213A);
  static const Color textSecondary = Color(0xFF81788F);
  static const Color border = Color(0xFFECE4F4);

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  bool isLoading = true;

  bool privateAccount = false;
  bool showOnlineStatus = true;
  bool showActivityStatus = true;
  bool allowMessages = true;
  bool showProfileToFollowers = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final values = await storage.readAll();

      bool readValue(String key, bool fallback) {
        final value = values['privacy_$key'];
        return value == null ? fallback : value == 'true';
      }

      if (!mounted) return;

      setState(() {
        privateAccount = readValue('private_account', false);
        showOnlineStatus = readValue('online_status', true);
        showActivityStatus = readValue('activity_status', true);
        allowMessages = readValue('allow_messages', true);
        showProfileToFollowers =
            readValue('show_profile_followers', true);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);

      Get.snackbar(
        'Privacy Settings',
        'Unable to load your preferences.',
      );
    }
  }

  Future<void> _updateSetting(
      String key,
      bool value,
      ) async {
    setState(() {
      switch (key) {
        case 'private_account':
          privateAccount = value;
          break;
        case 'online_status':
          showOnlineStatus = value;
          break;
        case 'activity_status':
          showActivityStatus = value;
          break;
        case 'allow_messages':
          allowMessages = value;
          break;
        case 'show_profile_followers':
          showProfileToFollowers = value;
          break;
      }
    });

    try {
      await storage.write(
        key: 'privacy_$key',
        value: value.toString(),
      );
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        'Could not save this privacy setting.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _comingSoon(String feature) {
    Get.snackbar(
      feature,
      '$feature functionality is coming soon.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back,
            color: textPrimary,
          ),
        ),
        title: const Text(
          'Privacy',
          style: TextStyle(
            color: textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: purple,
        ),
      )
          : ListView(
        padding: const EdgeInsets.fromLTRB(
          20, 12, 20, 30,
        ),
        children: [
          _sectionTitle('Account Privacy'),
          const SizedBox(height: 12),

          _privacyTile(
            icon: Icons.lock_outline,
            title: 'Private Account',
            subtitle:
            'Control who can access your profile',
            value: privateAccount,
            onChanged: (value) =>
                _updateSetting('private_account', value),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Activity & Visibility'),
          const SizedBox(height: 12),

          _privacyTile(
            icon: Icons.circle,
            title: 'Show Online Status',
            subtitle:
            'Let others know when you are online',
            value: showOnlineStatus,
            onChanged: (value) =>
                _updateSetting('online_status', value),
          ),

          _privacyTile(
            icon: Icons.visibility_outlined,
            title: 'Show Activity Status',
            subtitle:
            'Allow others to see your activity',
            value: showActivityStatus,
            onChanged: (value) =>
                _updateSetting('activity_status', value),
          ),

          _privacyTile(
            icon: Icons.person_outline,
            title: 'Profile Visibility',
            subtitle:
            'Allow followers to view your profile',
            value: showProfileToFollowers,
            onChanged: (value) =>
                _updateSetting(
                  'show_profile_followers',
                  value,
                ),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Messages'),
          const SizedBox(height: 12),

          _privacyTile(
            icon: Icons.chat_bubble_outline,
            title: 'Allow Messages',
            subtitle:
            'Allow other users to message you',
            value: allowMessages,
            onChanged: (value) =>
                _updateSetting('allow_messages', value),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Manage Privacy'),
          const SizedBox(height: 12),

          _actionTile(
            Icons.block_outlined,
            'Blocked Users',
            'Manage users you have blocked',
                () => _comingSoon('Blocked Users'),
          ),

          _actionTile(
            Icons.admin_panel_settings_outlined,
            'App Permissions',
            'Manage camera, microphone and storage',
                () => _comingSoon('App Permissions'),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: purple,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your privacy preferences are saved on '
                        'this device. Backend enforcement and '
                        'cross-device synchronization are not '
                        'connected yet.',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _privacyTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: purple, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: purple,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _actionTile(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          height: 42,
          width: 42,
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
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: textSecondary,
            fontSize: 10,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: textSecondary,
        ),
      ),
    );
  }
}