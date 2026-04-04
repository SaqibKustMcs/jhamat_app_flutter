import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Models/Notification/app_notification_model.dart';
import '../../Services/Api/notification_api_service.dart';

class NotificationController extends GetxController {
  final NotificationApiService _api = NotificationApiService();

  final RxList<AppNotificationModel> notifications = <AppNotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isLoading = false.obs;

  /// Avoid calling protected notification APIs before login (would 401 and spam logs).
  static Future<bool> _hasAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString('jwtToken');
    return t != null && t.isNotEmpty && t != 'null';
  }

  Future<void> refreshUnreadCount() async {
    if (!await _hasAuthToken()) {
      unreadCount.value = 0;
      return;
    }
    unreadCount.value = await _api.getUnreadCount();
  }

  Future<void> fetchNotifications() async {
    if (!await _hasAuthToken()) {
      notifications.clear();
      unreadCount.value = 0;
      return;
    }
    isLoading.value = true;
    try {
      notifications.value = await _api.getNotifications(limit: 50, offset: 0);
    } finally {
      isLoading.value = false;
    }
    await refreshUnreadCount();
  }

  Future<void> markAsRead(AppNotificationModel n) async {
    if (n.id == null || n.read) return;
    final ok = await _api.markRead(n.id!);
    if (ok) {
      final i = notifications.indexWhere((e) => e.id == n.id);
      if (i >= 0) {
        notifications[i] = AppNotificationModel(
          id: n.id,
          title: n.title,
          body: n.body,
          type: n.type,
          read: true,
          imageUrl: n.imageUrl,
          meta: n.meta,
          createdAt: n.createdAt,
        );
        notifications.refresh();
      }
      await refreshUnreadCount();
    }
  }

  Future<void> markAllAsRead() async {
    final ok = await _api.markAllRead();
    if (ok) {
      notifications.assignAll(
        notifications.map((e) => AppNotificationModel(
              id: e.id,
              title: e.title,
              body: e.body,
              type: e.type,
              read: true,
              imageUrl: e.imageUrl,
              meta: e.meta,
              createdAt: e.createdAt,
            )),
      );
      unreadCount.value = 0;
    }
  }
}
