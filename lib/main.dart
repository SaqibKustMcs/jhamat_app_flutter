import 'package:cloth_shop_flutter/View/Screens/SplashScreen/splashScreen.dart';
import 'package:cloth_shop_flutter/Routes/app_routes.dart';
import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Chat/chat_controller.dart';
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

  // Initialize AuthController globally for authentication state management
  Get.put(AuthController());

  // Initialize ChatController globally for chat functionality
  Get.put(ChatController());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      supportedLocales: const [
        Locale('en'),
        Locale('el'),
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'), // Generic Simplified Chinese 'zh_Hans'
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), // Generic traditional Chinese 'zh_Hant'
      ],
      localizationsDelegates: const [CountryLocalizations.delegate],
      title: 'JHAMAT',
      theme: ThemeData.from(
        colorScheme: const ColorScheme.light(),
      ).copyWith(pageTransitionsTheme: const PageTransitionsTheme(builders: <TargetPlatform, PageTransitionsBuilder>{TargetPlatform.android: ZoomPageTransitionsBuilder()})),
      debugShowCheckedModeBanner: false,

      // Use routes instead of home
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,

      // Fallback to SplashScreen if route not found
      unknownRoute: GetPage(name: '/not-found', page: () => SplashScreen()),
    );
  }
}
