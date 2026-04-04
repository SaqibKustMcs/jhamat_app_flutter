import 'package:cloth_shop_flutter/Services/dataService.dart';

import '../../Models/Notification/app_notification_model.dart';

class NotificationApiService {
  Future<List<AppNotificationModel>> getNotifications({int limit = 50, int offset = 0}) async {
    final list = <AppNotificationModel>[];
    try {
      final res = await DataService().genericDioGetCall('/notifications?limit=$limit&offset=$offset');
      if (res != null && res.statusCode != null && res.statusCode! <= 201) {
        var data = res.data;
        if (data is Map && data['data'] != null) data = data['data'];
        if (data is Map && data['items'] is List) {
          for (final item in data['items'] as List) {
            if (item is Map<String, dynamic>) {
              try {
                list.add(AppNotificationModel.fromJson(item));
              } catch (_) {}
            }
          }
        }
      }
    } catch (_) {}
    return list;
  }

  Future<int> getUnreadCount() async {
    try {
      final res = await DataService().genericDioGetCall('/notifications/unread/count');
      if (res != null && res.statusCode != null && res.statusCode! <= 201) {
        var data = res.data;
        if (data is Map && data['data'] != null) data = data['data'];
        if (data is Map && data['count'] != null) {
          return (data['count'] as num).toInt();
        }
      }
    } catch (_) {}
    return 0;
  }

  Future<bool> markRead(String id) async {
    try {
      final res = await DataService().genericDioPatchCall('/notifications/$id/read');
      return res != null && res.statusCode != null && res.statusCode! <= 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markAllRead() async {
    try {
      final res = await DataService().genericDioPatchCall('/notifications/read-all');
      return res != null && res.statusCode != null && res.statusCode! <= 201;
    } catch (_) {
      return false;
    }
  }
}
