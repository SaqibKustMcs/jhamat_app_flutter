import 'package:cloth_shop_flutter/View/Screens/SplashScreen/splashScreen.dart';
import 'package:cloth_shop_flutter/View/Screens/LockScreen/lockScreen.dart';
import 'package:cloth_shop_flutter/Routes/app_routes.dart';
import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Cart/cart_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Order/order_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Chat/chat_controller.dart';
import 'package:cloth_shop_flutter/Controllers/theme_controller.dart';
import 'package:cloth_shop_flutter/Services/auto_lock_service.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  // Initialize global controllers
  _initializeControllers();

  runApp(const MyApp());
}

/// Initialize global controllers
void _initializeControllers() {
  // Initialize AppController globally
  Get.put(AppController());

  // Initialize ThemeController globally for theme management
  Get.put(ThemeController());

  // Initialize AuthController globally for authentication state management
  Get.put(AuthController());

  // Initialize ChatController globally for chat functionality
  Get.put(ChatController());

  // Initialize CartController globally for cart management
  Get.put(CartController());

  // Initialize OrderController globally for order management
  Get.put(OrderController());

  // Initialize AutoLockService globally for app locking
  Get.put(AutoLockService());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    
    return Obx(() => GetMaterialApp(
      supportedLocales: const [
        Locale('en'),
        Locale('el'),
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'), // Generic Simplified Chinese 'zh_Hans'
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), // Generic traditional Chinese 'zh_Hant'
      ],
      localizationsDelegates: const [CountryLocalizations.delegate],
      title: 'JHAMAT',
      
      // Light Theme
      theme: ThemeData.from(
        colorScheme: const ColorScheme.light(
          primary: Color(0xffe82643),
          secondary: Color(0xFFEF643F),
        ),
      ).copyWith(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: ZoomPageTransitionsBuilder()
          }
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
      ),
      
      // Dark Theme
      darkTheme: ThemeData.from(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xffFF4D6D),
          secondary: Color(0xFFFF6B4A),
          background: Color(0xFF1A1A2E),
          surface: Color(0xFF252538),
        ),
      ).copyWith(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: ZoomPageTransitionsBuilder()
          }
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      ),
      
      // Theme Mode (light, dark, or system)
      themeMode: themeController.themeMode.value,
      
      debugShowCheckedModeBanner: false,

      // Wrap with LockScreenWrapper
      builder: (context, child) {
        return LockScreenWrapper(child: child!);
      },

      // Use routes instead of home
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,

      // Fallback to SplashScreen if route not found
      unknownRoute: GetPage(name: '/not-found', page: () => SplashScreen()),
    ));
  }
}

/// Wrapper widget that shows lock screen overlay when app is locked
class LockScreenWrapper extends StatelessWidget {
  final Widget child;

  const LockScreenWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final autoLockService = Get.find<AutoLockService>();

    return Obx(() {
      if (autoLockService.isLocked.value) {
        // Show lock screen overlay
        return Stack(
          children: [
            child,
            const Positioned.fill(
              child: LockScreen(),
            ),
          ],
        );
      }
      return child;
    });
  }
}
