import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/services/api_services.dart';

Future<void> confirmProfileLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You can sign in again with your mobile number.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Logout'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await ApiService.clearToken();
    await ApiService.storage.delete(key: 'auth_mode');
    if (context.mounted) Get.offAllNamed(AppRoutes.splash);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not log out. Try again.')),
      );
    }
  }
}
