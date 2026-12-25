import 'package:get/get.dart';
import 'package:system_live/app/navigation/main_navigation_screen.dart';
import 'package:system_live/modules/auth/controller/login_controller.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';
import 'package:system_live/modules/auth/views/login_screen.dart';
import 'package:system_live/modules/auth/views/otp_screen.dart';

import '../../modules/onboarding/onboarding_screen.dart';
import '../../modules/home/home_screen.dart';
import '../../modules/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';
  static const home = '/home';

  static final pages = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onboarding, page: () => const OnboardingScreen()),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(
              () => LoginController(),
        );
      }),
    ),
    GetPage(
      name: '/otp',
      page: () => const OtpScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OtpController>(
              () => OtpController(),
        );
      }),
    ),
    GetPage(
        name: home,
        page: () => const MainNavigationScreen()),
  ];
}
