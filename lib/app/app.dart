import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

      // Existing application theme
      theme: AppTheme.darkTheme,

      // Localization support
      locale: const Locale('en', 'US'),

      supportedLocales: const [
        Locale('en', 'US'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Existing navigation
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.pages,
    );
  }
}