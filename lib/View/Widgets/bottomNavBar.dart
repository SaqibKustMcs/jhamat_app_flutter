import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Services/push_notification_service.dart';
import 'package:cloth_shop_flutter/Controllers/Chat/chat_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/AllCategories/allCategories.dart';
import 'package:cloth_shop_flutter/View/Screens/MyOrders/myOrders.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../Screens/HomeScreen/homeScreen.dart';
import '../Screens/ChatList/chatList.dart';
import '../Screens/community/community_list_screen.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  DateTime? lastPressed;
  AppController appController = AppController();
  late AuthController authController;
  late ChatController chatController;

  @override
  void initState() {
    super.initState();

    // Get AuthController instance
    authController = Get.find<AuthController>();

    // Get ChatController instance
    chatController = Get.put(ChatController());

    // Fetch logged in users on init
    _initializeData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<PushNotificationService>()) {
        PushNotificationService.instance.requestPermissionOnMainShell();
      }
    });
  }

  /// Initialize data on screen load
  Future<void> _initializeData() async {
    try {
      await authController.fetchLoggedInUsers();
    } catch (e) {
      print('Error initializing BottomNavBar data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (lastPressed == null || now.difference(lastPressed!) > const Duration(seconds: 1)) {
          lastPressed = now;
          return;
        }
        SystemNavigator.pop();
      },
      child: Obx(
        () => Scaffold(
          backgroundColor: background.value,
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: EdgeInsets.zero,
            child: Container(
              height: 65,
              decoration: BoxDecoration(
                color: background.value,
                boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTabItem(index: 0, icon: Icons.home_outlined, label: "Home"),
                  _buildTabItem(index: 1, icon: Icons.category_outlined, label: "Categories"),
                  _buildTabItem(index: 2, icon: Icons.chat_bubble_outline, label: "Chat"),
                  _buildTabItem(index: 3, icon: Icons.shopping_bag_outlined, label: "Orders"),
                  _buildTabItem(index: 4, icon: Icons.people_outline, label: "Community"),
                ],
              ),
            ),
          ),
          body: buildPage(appController.selectedBOttomTabIndex.value),
        ),
      ),
    );
  }

  Widget buildPage(int index) {
    switch (index) {
      case 0:
        return KeyedSubtree(key: ValueKey('home_$index'), child: HomeScreen());
      case 1:
        return KeyedSubtree(key: ValueKey('categories_$index'), child: AllCategories());
      case 2:
        return KeyedSubtree(key: ValueKey('chat_$index'), child: ChatListScreen());
      case 3:
        return KeyedSubtree(key: ValueKey('orders_$index'), child: MyOrders());
      case 4:
        return KeyedSubtree(key: ValueKey('community_$index'), child: CommunityListScreen());
      default:
        return Container();
    }
  }

  Widget _buildTabItem({required int index, required IconData icon, required String label}) {
    return Obx(() {
      final isSelected = appController.selectedBOttomTabIndex.value == index;
      final isChatTab = index == 2;
      final unreadCount = isChatTab ? chatController.unreadCount.value : 0;

      return InkWell(
        onTap: () {
          appController.selectedBOttomTabIndex.value = index;
          HapticFeedback.lightImpact();
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Icon(icon, size: 24, color: isSelected ? primaryColor.value : grey2.value),
                  if (isChatTab && unreadCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: redCardColor.value,
                          shape: BoxShape.circle,
                          border: Border.all(color: background.value, width: 1),
                        ),
                        constraints: BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: TextStyle(color: btnTxtColor.value, fontSize: 10, fontWeight: FontWeight.w600, fontFamily: "Nunito Sans"),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? primaryColor.value : grey2.value,
                  fontFamily: "Nunito Sans",
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
