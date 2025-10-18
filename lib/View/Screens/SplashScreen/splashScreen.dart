import 'dart:async';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/HomeScreen/homeScreen.dart';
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
    // Start redirection after splash duration
    _redirectUser();
  }

  /// Handle user redirection based on authentication state
  Future<void> _redirectUser() async {
    // Wait for splash screen display (2 seconds)
    await Future.delayed(const Duration(seconds: 2));

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthController authController = Get.find<AuthController>();

      // Check if JWT token exists
      if (prefs.containsKey('jwtToken')) {
        final String? token = prefs.getString('jwtToken');

        // Validate token is not null or empty
        if (token != null && token.isNotEmpty && token != 'null') {
          // Check if user is fully logged in (has user data)
          final bool isLoggedIn = await authController.isLoggedIn();

          if (isLoggedIn) {
            // Reload user data to ensure it's in the controller
            await authController.reloadUserData();

            // Check if profile is complete
            if (authController.currentUser.value?.isProfileComplete ?? false) {
              print('User is logged in and profile complete, navigating to Home');
              // Profile complete, go to home
              Get.offAll(() => const BottomNavBar(), transition: Transition.fadeIn);
            } else {
              print('User is logged in but profile incomplete, navigating to Complete Profile');
              // Profile incomplete, go to complete profile
              Get.offAll(() => const CompleteProfile(), transition: Transition.fadeIn);
            }
            return;
          } else {
            // Token exists but no user data, clear and go to login
            print('Token exists but no user data, clearing and going to login');
            await authController.logout();
          }
        }
      }

      // User is not logged in, check if first launch
      final bool isFirstLaunch = prefs.getBool('firstLaunch') ?? true;

      if (isFirstLaunch) {
        print('First launch, navigating to Onboarding');
        // First time opening app, show onboarding
        Get.offAll(() => OnBoardingScreen(), transition: Transition.fadeIn);
      } else {
        print('Returning user, navigating to Login');
        // Returning user, show login
        Get.offAll(() => const LoginScreen(), transition: Transition.fadeIn);
      }
    } catch (e) {
      print('Error in splash redirection: $e');
      // On error, go to login as safe fallback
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
                // const SizedBox(height: 10),
                // const Text(
                //   "NextShop",
                //   style: TextStyle(color: Color(0xffFFFFFF), fontSize: 22, fontWeight: FontWeight.w800, fontFamily: "Nunito Sans"),
                // ),
                // const SizedBox(height: 20),
                // // Loading indicator
                // const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
