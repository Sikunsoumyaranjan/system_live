import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() =>
      _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState
    extends State<LanguageSettingsScreen> {
  static const Color background = Color(0xFFFFFBFF);
  static const Color purple = Color(0xFF8B45D9);
  static const Color pink = Color(0xFFEC70B5);
  static const Color lightPurple = Color(0xFFF2E9FF);
  static const Color textPrimary = Color(0xFF29213A);
  static const Color textSecondary = Color(0xFF81788F);
  static const Color border = Color(0xFFECE4F4);

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  final List<Map<String, String>> languages = [
    {'name': 'English', 'native': 'English', 'code': 'en'},
    {'name': 'Hindi', 'native': 'हिन्दी', 'code': 'hi'},
    {'name': 'Odia', 'native': 'ଓଡ଼ିଆ', 'code': 'or'},
    {'name': 'Bengali', 'native': 'বাংলা', 'code': 'bn'},
    {'name': 'Tamil', 'native': 'தமிழ்', 'code': 'ta'},
    {'name': 'Telugu', 'native': 'తెలుగు', 'code': 'te'},
  ];

  String selectedLanguage = 'en';
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final saved =
      await storage.read(key: 'app_language');

      if (!mounted) return;

      setState(() {
        selectedLanguage = saved ?? 'en';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> _selectLanguage(String code) async {
    if (isSaving || selectedLanguage == code) return;

    setState(() {
      isSaving = true;
    });

    try {
      await storage.write(
        key: 'app_language',
        value: code,
      );

      if (!mounted) return;

      setState(() {
        selectedLanguage = code;
        isSaving = false;
      });

      Get.snackbar(
        'Language Saved',
        'Your language preference has been saved.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white,
        colorText: textPrimary,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      Get.snackbar(
        'Error',
        'Unable to save language preference.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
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
          'Language',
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
          20, 15, 20, 30,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [purple, pink],
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.language_rounded,
                  color: Colors.white,
                  size: 35,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose Your Language',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Select your preferred language',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Available Languages',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 13),

          ...languages.map((language) {
            final code = language['code']!;
            final isSelected =
                selectedLanguage == code;

            return _languageTile(
              name: language['name']!,
              nativeName: language['native']!,
              isSelected: isSelected,
              onTap: () => _selectLanguage(code),
            );
          }),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(14),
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
                    'Your language preference is saved. '
                        'Full app translation requires connecting '
                        'Flutter localization resources.',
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

  Widget _languageTile({
    required String name,
    required String nativeName,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isSelected ? purple : border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: isSaving ? null : onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 5,
        ),
        leading: Container(
          height: 42,
          width: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: lightPurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.translate,
            color: purple,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          nativeName,
          style: const TextStyle(
            color: textSecondary,
            fontSize: 12,
          ),
        ),
        trailing: isSelected
            ? const Icon(
          Icons.check_circle,
          color: purple,
        )
            : const Icon(
          Icons.radio_button_unchecked,
          color: textSecondary,
        ),
      ),
    );
  }
}