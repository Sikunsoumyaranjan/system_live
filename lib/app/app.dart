import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class SystemLiveApp extends StatelessWidget {
  const SystemLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SYSTEM LIVE',
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.onboarding,
      getPages: AppRoutes.pages,
    );
  }
}