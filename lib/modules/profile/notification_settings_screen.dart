import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  static const Color background = Color(0xFFFFFBFF);
  static const Color purple = Color(0xFF8B45D9);
  static const Color pink = Color(0xFFEC70B5);
  static const Color lightPurple = Color(0xFFF2E9FF);
  static const Color textPrimary = Color(0xFF29213A);
  static const Color textSecondary = Color(0xFF81788F);
  static const Color border = Color(0xFFECE4F4);

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  static const String _prefix = 'notification_';

  bool isLoading = true;
  bool isSaving = false;

  bool masterNotifications = true;
  bool liveNotifications = true;
  bool followerNotifications = true;
  bool chatNotifications = true;
  bool likeNotifications = true;
  bool creatorNotifications = true;
  bool promotionalNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final values = await storage.readAll();

      bool readValue(String key, bool fallback) {
        final value = values['$_prefix$key'];
        if (value == null) return fallback;
        return value == 'true';
      }

      if (!mounted) return;

      setState(() {
        masterNotifications =
            readValue('master', true);
        liveNotifications =
            readValue('live', true);
        followerNotifications =
            readValue('followers', true);
        chatNotifications =
            readValue('chat', true);
        likeNotifications =
            readValue('likes', true);
        creatorNotifications =
            readValue('creator', true);
        promotionalNotifications =
            readValue('promotions', false);

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      Get.snackbar(
        'Settings',
        'Unable to load notification preferences.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _savePreference(
      String key,
      bool value,
      ) async {
    try {
      await storage.write(
        key: '$_prefix$key',
        value: value.toString(),
      );
    } catch (e) {
      if (!mounted) return;

      Get.snackbar(
        'Save Failed',
        'Unable to save this preference.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _setMaster(bool value) async {
    setState(() {
      masterNotifications = value;
    });

    await _savePreference('master', value);
  }

  Future<void> _setPreference(
      String key,
      bool value,
      ) async {
    setState(() {
      switch (key) {
        case 'live':
          liveNotifications = value;
          break;
        case 'followers':
          followerNotifications = value;
          break;
        case 'chat':
          chatNotifications = value;
          break;
        case 'likes':
          likeNotifications = value;
          break;
        case 'creator':
          creatorNotifications = value;
          break;
        case 'promotions':
          promotionalNotifications = value;
          break;
      }
    });

    await _savePreference(key, value);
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
          'Notifications',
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
          _masterCard(),
          const SizedBox(height: 25),

          _sectionTitle('Activity Notifications'),
          const SizedBox(height: 12),

          _notificationTile(
            icon: Icons.live_tv_rounded,
            title: 'Live Streams',
            subtitle: 'When followed creators go live',
            value: liveNotifications,
            onChanged: (value) =>
                _setPreference('live', value),
          ),

          _notificationTile(
            icon: Icons.person_add_alt_1_rounded,
            title: 'New Followers',
            subtitle: 'When someone follows you',
            value: followerNotifications,
            onChanged: (value) =>
                _setPreference('followers', value),
          ),

          _notificationTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Chat Messages',
            subtitle: 'When you receive new messages',
            value: chatNotifications,
            onChanged: (value) =>
                _setPreference('chat', value),
          ),

          _notificationTile(
            icon: Icons.favorite_border_rounded,
            title: 'Likes & Comments',
            subtitle: 'When someone likes or comments',
            value: likeNotifications,
            onChanged: (value) =>
                _setPreference('likes', value),
          ),

          const SizedBox(height: 25),

          _sectionTitle('Other Notifications'),
          const SizedBox(height: 12),

          _notificationTile(
            icon: Icons.campaign_outlined,
            title: 'Creator Updates',
            subtitle: 'News and updates from creators',
            value: creatorNotifications,
            onChanged: (value) =>
                _setPreference('creator', value),
          ),

          _notificationTile(
            icon: Icons.local_offer_outlined,
            title: 'Promotions & Offers',
            subtitle: 'Special offers and announcements',
            value: promotionalNotifications,
            onChanged: (value) =>
                _setPreference('promotions', value),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: purple,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your preferences are saved on this device. '
                        'Actual push notifications also require '
                        'notification permissions and backend integration.',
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

  Widget _masterCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [purple, pink],
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active_outlined,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Enable or disable all notifications',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: masterNotifications,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF6D35AD),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white38,
            onChanged: _setMaster,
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

  Widget _notificationTile({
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
            child: Icon(
              icon,
              color: purple,
              size: 21,
            ),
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
            value: masterNotifications && value,
            activeThumbColor: Colors.white,
            activeTrackColor: purple,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD9D2E0),
            onChanged: masterNotifications
                ? onChanged
                : null,
          ),
        ],
      ),
    );
  }
}