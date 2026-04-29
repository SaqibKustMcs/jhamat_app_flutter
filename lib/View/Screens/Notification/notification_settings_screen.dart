import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Services/push_notification_service.dart';
import 'package:cloth_shop_flutter/View/Screens/Notification/notification.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

/// Push notification preferences + link to in-app notification inbox.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _push = Get.find<PushNotificationService>();
  bool _loading = true;
  bool _master = true;
  bool _orders = true;
  bool _promos = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final m = await _push.isMasterEnabled();
    final o = await _push.getOrdersEnabled();
    final p = await _push.getPromotionsEnabled();
    if (mounted) {
      setState(() {
        _master = m;
        _orders = o;
        _promos = p;
        _loading = false;
      });
    }
  }

  Future<void> _setMaster(bool v) async {
    setState(() => _master = v);
    await _push.setMasterEnabled(v);
  }

  Future<void> _setOrders(bool v) async {
    setState(() => _orders = v);
    await _push.setOrdersEnabled(v);
  }

  Future<void> _setPromos(bool v) async {
    setState(() => _promos = v);
    await _push.setPromotionsEnabled(v);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: background.value,
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    const SizedBox(height: 16),
                    Row(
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
                        Expanded(
                          child: Text(
                            'Notification settings',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                              color: darkGrey.value,
                            ),
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Push notifications',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                        color: grey3.value,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _tile(
                      title: 'Enable push notifications',
                      subtitle: 'Receive alerts on this device when the app is in the background',
                      value: _master,
                      onChanged: (v) => _setMaster(v),
                    ),
                    if (_master) ...[
                      const SizedBox(height: 8),
                      _tile(
                        title: 'Orders & messages',
                        subtitle: 'Order updates, shop activity, and chats',
                        value: _orders,
                        onChanged: (v) => _setOrders(v),
                      ),
                      const SizedBox(height: 8),
                      _tile(
                        title: 'Promotions & offers',
                        subtitle: 'Deals and marketing from shops you follow',
                        value: _promos,
                        onChanged: (v) => _setPromos(v),
                      ),
                    ],
                    const SizedBox(height: 28),
                    Text(
                      'In-app',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                        color: grey3.value,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => Get.to(() => const NotificationScreen()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                        decoration: BoxDecoration(
                          color: lightGrey.value,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.notifications_outlined, color: primaryColor.value),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Notification inbox',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontFamily: 'Nunito Sans',
                                      fontWeight: FontWeight.w600,
                                      color: darkGrey.value,
                                    ),
                                  ),
                                  Text(
                                    'View all notifications in your account',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Nunito Sans',
                                      color: grey2.value,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: grey2.value),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await openAppSettings();
                      },
                      icon: Icon(Icons.settings_outlined, color: primaryColor.value, size: 20),
                      label: Text(
                        'Open system notification settings',
                        style: TextStyle(
                          fontFamily: 'Nunito Sans',
                          color: primaryColor.value,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: BorderSide(color: primaryColor.value.withOpacity(0.4)),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _tile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w600,
                    color: darkGrey.value,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    color: grey2.value,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
