import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Notification/notification_controller.dart';
import 'package:cloth_shop_flutter/Models/Notification/app_notification_model.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final AppController appController = AppController();
  late final NotificationController _notifCtrl;

  @override
  void initState() {
    super.initState();
    _notifCtrl = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());
    WidgetsBinding.instance.addPostFrameCallback((_) => _notifCtrl.fetchNotifications());
  }

  String formatTimeAgo(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference < const Duration(minutes: 1)) return 'just now';
    if (difference < const Duration(hours: 1)) {
      final m = difference.inMinutes;
      return '$m minute${m == 1 ? '' : 's'} ago';
    }
    if (difference < const Duration(days: 1) &&
        time.day == now.day &&
        time.month == now.month &&
        time.year == now.year) {
      return DateFormat('h:mm a').format(time);
    }
    if (difference < const Duration(days: 2)) {
      return 'Yesterday ${DateFormat('h:mm a').format(time)}';
    }
    if (difference < const Duration(days: 30)) {
      final d = difference.inDays;
      return '$d day${d == 1 ? '' : 's'} ago';
    }
    return DateFormat('MMMM d, y').format(time);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'chat':
        return Icons.chat_bubble_outline_rounded;
      case 'promotion':
        return Icons.local_offer_outlined;
      case 'shop':
        return Icons.storefront_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: background.value,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: Get.back,
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                        child: Icon(Icons.arrow_back, color: grey3.value),
                      ),
                    ),
                    Text(
                      'Notifications',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                        color: darkGrey.value,
                      ),
                    ),
                    SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your updates',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w400,
                        color: grey3.value,
                      ),
                    ),
                    GestureDetector(
                      onTap: _notifCtrl.notifications.any((n) => !n.read)
                          ? () async {
                              await _notifCtrl.markAllAsRead();
                            }
                          : null,
                      child: Text(
                        'Mark all as read',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: _notifCtrl.notifications.any((n) => !n.read)
                              ? primaryColor.value
                              : grey2.value,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Obx(() {
                    if (_notifCtrl.isLoading.value && _notifCtrl.notifications.isEmpty) {
                      return Skeletonizer(
                        enabled: true,
                        child: ListView.builder(
                          itemCount: 5,
                          itemBuilder: (_, __) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              height: 88,
                              decoration: BoxDecoration(
                                color: lightGrey.value,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    if (_notifCtrl.notifications.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 72,
                              color: grey2.value.withOpacity(0.4),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No notifications yet',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                                color: darkGrey.value,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Orders, messages, and offers will show up here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: 'Nunito Sans',
                                color: grey2.value,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return RefreshIndicator(
                      color: primaryColor.value,
                      onRefresh: _notifCtrl.fetchNotifications,
                      child: ListView.builder(
                        itemCount: _notifCtrl.notifications.length,
                        itemBuilder: (context, index) {
                          final n = _notifCtrl.notifications[index];
                          return _buildTile(n);
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTile(AppNotificationModel n) {
    final time = n.createdAt ?? DateTime.now();
    final formattedTime = formatTimeAgo(time);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _notifCtrl.markAsRead(n),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: n.read ? lightGrey.value : background.value,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 1, color: lightGrey.value),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: n.imageUrl != null && n.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: n.imageUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 56,
                            height: 56,
                            color: lightGrey.value,
                            child: Icon(_iconForType(n.type), color: grey2.value),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            width: 56,
                            height: 56,
                            color: cardColor.value,
                            child: Icon(_iconForType(n.type), color: primaryColor.value),
                          ),
                        )
                      : Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: cardColor.value,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(_iconForType(n.type), color: primaryColor.value, size: 26),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (n.title.isNotEmpty)
                        Text(
                          n.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w700,
                            color: darkGrey.value,
                          ),
                        ),
                      if (n.title.isNotEmpty) const SizedBox(height: 4),
                      Text(
                        n.body,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: darkGrey.value,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formattedTime,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: grey3.value,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!n.read)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
