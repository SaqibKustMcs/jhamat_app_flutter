import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import '../Controllers/Notification/notification_controller.dart';
import '../Services/Api/auth_api_service.dart';
import '../Services/device_info_service.dart';
import 'localNotificationServices.dart';

/// Background handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationService.initialize();
  // Data-only messages need a local notification; messages with a `notification` block are shown by the OS.
  if (message.notification == null &&
      message.data.isNotEmpty &&
      (message.data['title'] != null || message.data['body'] != null)) {
    await LocalNotificationService.displayFromRemoteMessage(message);
  }
}

class PushNotificationService {
  PushNotificationService();

  static PushNotificationService get instance => Get.find<PushNotificationService>();

  static const String prefMasterEnabled = 'pref_push_master_enabled';
  static const String prefOrdersEnabled = 'pref_push_orders_enabled';
  static const String prefPromotionsEnabled = 'pref_push_promotions_enabled';
  static const String prefPermissionPrompted = 'pref_push_permission_prompted_v1';

  final Rx<AuthorizationStatus?> iosAuthStatus = Rx<AuthorizationStatus?>(null);
  final RxBool androidNotificationsGranted = false.obs;

  Future<void> initAfterFirebase() async {
    await LocalNotificationService.initialize();

    if (Platform.isIOS) {
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    iosAuthStatus.value = settings.authorizationStatus;

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      try {
        final deviceId = await DeviceInfoService().getDeviceId();
        await AuthApiService().registerFcmToken(
          deviceId: deviceId,
          fcmToken: newToken,
        );
      } catch (e) {
        print('onTokenRefresh sync: $e');
      }
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().refreshUnreadCount();
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (!await _shouldShowForMessage(message)) return;
      await LocalNotificationService.displayFromRemoteMessage(message);
      if (Get.isRegistered<NotificationController>()) {
        await Get.find<NotificationController>().refreshUnreadCount();
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().refreshUnreadCount();
      }
    });

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null && Get.isRegistered<NotificationController>()) {
      await Get.find<NotificationController>().refreshUnreadCount();
    }
  }

  Future<bool> _shouldShowForMessage(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(prefMasterEnabled) ?? true)) return false;

    final category = (message.data['category'] ?? message.data['type'] ?? '').toString().toLowerCase();
    // Admin / account alerts: only respect master toggle
    if (category == 'system' ||
        category.isEmpty ||
        message.data['source'] == 'admin' ||
        message.data['notificationId'] != null) {
      return true;
    }
    if (category.contains('promo') || category.contains('promotion') || category == 'marketing') {
      return prefs.getBool(prefPromotionsEnabled) ?? true;
    }
    if (category.contains('order') || category == 'shop' || category == 'chat') {
      return prefs.getBool(prefOrdersEnabled) ?? true;
    }
    return true;
  }

  /// When the main shell (BottomNavBar) is shown — ensure notification permission (Android 13+ can be re-requested).
  Future<void> requestPermissionOnMainShell() async {
    final prefs = await SharedPreferences.getInstance();

    if (Platform.isAndroid) {
      var status = await Permission.notification.status;
      if (!status.isGranted) {
        status = await Permission.notification.request();
      }
      androidNotificationsGranted.value = status.isGranted;
    }

    if (Platform.isIOS) {
      final alreadyPrompted = prefs.getBool(prefPermissionPrompted) == true;
      if (!alreadyPrompted) {
        final s = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        iosAuthStatus.value = s.authorizationStatus;
        await prefs.setBool(prefPermissionPrompted, true);
      } else {
        final s = await FirebaseMessaging.instance.getNotificationSettings();
        iosAuthStatus.value = s.authorizationStatus;
      }
    }
  }

  Future<bool> isMasterEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefMasterEnabled) ?? true;
  }

  Future<void> setMasterEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefMasterEnabled, value);
    if (!value) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {}
    } else {
      try {
        await FirebaseMessaging.instance.getToken();
      } catch (_) {}
    }
  }

  Future<bool> getOrdersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefOrdersEnabled) ?? true;
  }

  Future<void> setOrdersEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefOrdersEnabled, value);
  }

  Future<bool> getPromotionsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(prefPromotionsEnabled) ?? true;
  }

  Future<void> setPromotionsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefPromotionsEnabled, value);
  }
}
