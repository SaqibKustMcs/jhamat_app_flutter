import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloth_shop_flutter/firebase_options.dart';
import 'package:cloth_shop_flutter/Services/push_notification_service.dart';
import 'package:cloth_shop_flutter/View/Screens/SplashScreen/splashScreen.dart';
import 'package:cloth_shop_flutter/View/Screens/LockScreen/lockScreen.dart';
import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Cart/cart_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Order/order_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Chat/chat_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Favourite/favourite_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Address/delivery_address_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Banner/banner_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Category/category_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Notification/notification_controller.dart';
import 'package:cloth_shop_flutter/Controllers/theme_controller.dart';
import 'package:cloth_shop_flutter/Services/auto_lock_service.dart';
import 'package:cloth_shop_flutter/Services/stripe_payment_service.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final push = PushNotificationService();
  await push.initAfterFirebase();
  Get.put(push, permanent: true);

  // Android 15+ edge-to-edge: transparent system bars + inset reporting for bottom nav / FAB.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  // Initialize global controllers
  _initializeControllers();

  runApp(const MyApp());

  // Stripe native SDK needs Activity attached — init after first frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    StripePaymentService().ensureInitialized();
  });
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

  // Initialize FavouriteController globally for wishlist management
  Get.put(FavouriteController());

  // Initialize DeliveryAddressController globally for address selection
  Get.put(DeliveryAddressController());

  // Initialize BannerController globally for carousel & modal banners
  Get.put(BannerController());

  // Initialize CategoryController globally for categories
  Get.put(CategoryController());

  // Notifications (API-backed list + unread badge)
  Get.put(NotificationController());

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

      builder: (context, child) {
        return DismissKeyboardWrapper(
          child: LockScreenWrapper(child: child!),
        );
      },

      home: const SplashScreen(),
    ));
  }
}

/// Wraps the app so taps outside focused fields dismiss the soft keyboard.
class DismissKeyboardWrapper extends StatelessWidget {
  final Widget child;

  const DismissKeyboardWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || !focus.hasFocus) return;
        // Do not unfocus Stripe CardFormField — it uses a native platform view.
        final label = focus.debugLabel ?? '';
        if (label.contains('CardField') || label.contains('CardFormField')) {
          return;
        }
        final focusContext = focus.context;
        if (focusContext != null && focusContext.widget is EditableText) {
          focus.unfocus();
        }
      },
      behavior: HitTestBehavior.deferToChild,
      child: child,
    );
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
