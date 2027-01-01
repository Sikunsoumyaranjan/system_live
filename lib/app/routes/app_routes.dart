import 'package:get/get.dart';

import 'package:system_live/app/navigation/main_navigation_screen.dart';
import 'package:system_live/modules/auth/controller/login_controller.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';
import 'package:system_live/modules/auth/views/login_screen.dart';
import 'package:system_live/modules/auth/views/otp_screen.dart';
import 'package:system_live/modules/onboarding/onboarding_screen.dart';
import 'package:system_live/modules/profile/profile_creation_screen.dart';
import 'package:system_live/modules/profile/settings_screen.dart';
import 'package:system_live/modules/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String profileCreation = '/profile-creation';
  static const String home = '/home';
  static const String settings = '/settings';


  static final List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
    ),

    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
    ),

    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),

    GetPage(
      name: otp,
      page: () => const OtpScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OtpController>(() => OtpController());
      }),
    ),

    GetPage(
      name: profileCreation,
      page: () => const ProfileCreationScreen(),
    ),

    GetPage(
      name: home,
      page: () => const MainNavigationScreen(),
    ),

    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}