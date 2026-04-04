import 'dart:async';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Services/platform_maintenance_service.dart';
import 'package:cloth_shop_flutter/View/Screens/Maintenance/maintenance_screen.dart';
import 'package:cloth_shop_flutter/View/Screens/SplashScreen/biometric_gate_screen.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/LoginScreen/loginScreen.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/CompleteProfile/completeProfile.dart';
import 'package:cloth_shop_flutter/View/Screens/onBoardingScreen/onBoardingScreen.dart';
import 'package:cloth_shop_flutter/View/Widgets/bottomNavBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _redirectUser();
  }

  /// `onboardingCompleted == false` → onboarding.
  /// Legacy: `firstLaunch == true` meant onboarding not done (maps to completed `!firstLaunch`).
  bool _readOnboardingCompleted(SharedPreferences prefs) {
    if (prefs.containsKey('onboardingCompleted')) {
      return prefs.getBool('onboardingCompleted') ?? false;
    }
    final firstLaunch = prefs.getBool('firstLaunch') ?? true;
    return !firstLaunch;
  }

  bool _hasValidToken(String? token) {
    return token != null && token.isNotEmpty && token != 'null';
  }

  /// 1) Onboarding not completed → onboarding
  /// 2) Onboarding done & no token → login
  /// 3) Valid token & profile incomplete → complete profile
  /// 4) Valid token & biometric enabled on account + device → biometric gate → dashboard
  /// 5) Valid token → dashboard
  Future<void> _redirectUser() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    try {
      final maintenance = await PlatformMaintenanceService.fetch();
      if (!mounted) return;
      if (maintenance.enabled) {
        Get.offAll(
          () => MaintenanceScreen(message: maintenance.message),
          transition: Transition.fadeIn,
        );
        return;
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthController authController = Get.find<AuthController>();

      final bool onboardingCompleted = _readOnboardingCompleted(prefs);
      if (!onboardingCompleted) {
        Get.offAll(() => const OnBoardingScreen(), transition: Transition.fadeIn);
        return;
      }

      String? token;
      if (prefs.containsKey('jwtToken')) {
        token = prefs.getString('jwtToken');
      }
      if (!_hasValidToken(token)) {
        Get.offAll(() => const LoginScreen(), transition: Transition.fadeIn);
        return;
      }

      final bool isLoggedIn = await authController.isLoggedIn();
      if (!mounted) return;
      if (!isLoggedIn) {
        await authController.logout();
        return;
      }

      await authController.reloadUserData();
      if (!mounted) return;

      if (!(authController.currentUser.value?.isProfileComplete ?? false)) {
        Get.offAll(() => const CompleteProfile(), transition: Transition.fadeIn);
        return;
      }

      final bool wantBiometricGate = authController.isBiometricEnabled;
      final bool deviceReady = wantBiometricGate &&
          await authController.isBiometricAvailable() &&
          await authController.areBiometricsEnrolled();

      if (wantBiometricGate && deviceReady) {
        Get.offAll(() => const BiometricGateScreen(), transition: Transition.fadeIn);
      } else {
        Get.offAll(() => const BottomNavBar(), transition: Transition.fadeIn);
      }
    } catch (e) {
      if (!mounted) return;
      Get.offAll(() => const LoginScreen(), transition: Transition.fadeIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe82643),
      body: Stack(
        children: [
          // Background gradient
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xffe82643), Color(0xffe82643).withOpacity(0.01)]),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [Image.asset("assets/images/Frame 3.png", color: Color(0xffe82643))],
            ),
          ),

          // Logo and app name
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset("assets/images/white_logo_transparent.png", width: Get.width - 150),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
