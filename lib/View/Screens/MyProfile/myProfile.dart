// import 'package:cloth_shop_flutter/View/Screens/AllChats/allChats.dart';
import 'package:cloth_shop_flutter/View/Screens/MyOrders/myOrders.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../Constants/colors.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../Notification/notification.dart';
import '../CreateShop/createShop.dart';
import '../ChatTest/chatTest.dart';
import '../community/community_list_screen.dart';
import '../community/community_controller.dart';
import '../SecuritySettings/securitySettings.dart';

class MyProfile extends StatefulWidget {
  MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController locationController = TextEditingController();

  late ShopController shopController;
  late AuthController authController;

  @override
  void initState() {
    super.initState();

    // Initialize auth controller
    if (Get.isRegistered<AuthController>()) {
      authController = Get.find<AuthController>();
    } else {
      authController = Get.put(AuthController());
    }

    // Initialize shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }

    // Initialize community controller
    if (!Get.isRegistered<CommunityController>()) {
      Get.put(CommunityController());
    }

    // Check and fetch user's shops when profile loads
    Future.delayed(Duration.zero, () {
      shopController.checkUserHasShop();
      print('🔍 Profile: Checking user shops...');
    });
  }

  List getProfileList() {
    return [
      {"image": "assets/images/s1.png", "title": "My Messages", "screenRoute": "My Messages", "icon": Icons.chat_bubble_outline},
      {"image": "assets/images/s1.png", "title": "Community", "screenRoute": "community", "icon": Icons.people_outline},
      {"image": "assets/images/s2.png", "title": "My Orders", "screenRoute": "My Orders", "icon": Icons.shopping_bag_outlined},
      {"image": "assets/images/s3.png", "title": "Payments Options", "screenRoute": "image", "icon": Icons.payment_outlined},
      {"image": "assets/images/s4.png", "title": "Notification Settings", "screenRoute": "notification", "icon": Icons.notifications_outlined},
      {"image": "assets/images/s4.png", "title": "Security Settings", "screenRoute": "security", "icon": Icons.shield_outlined},
      {"image": "assets/images/s5.png", "title": "Shipping Details", "screenRoute": "image", "icon": Icons.local_shipping_outlined},
      {"image": "assets/images/s2.png", "title": "Manage Categories", "screenRoute": "categories", "icon": Icons.category_outlined},
      {"image": "assets/images/s1.png", "title": "Chat Test", "screenRoute": "chat_test", "icon": Icons.bug_report_outlined},
      // Conditionally show shop option
      shopController.hasShop.value
          ? {"image": "assets/images/s2.png", "title": "My Shop", "screenRoute": "my-shop", "icon": Icons.storefront_outlined}
          : {"image": "assets/images/s2.png", "title": "Create Your Shop", "screenRoute": "create-shop", "icon": Icons.add_business_outlined},
      {"image": "assets/images/s6.png", "title": "Help Center", "screenRoute": "image", "icon": Icons.help_outline},
      {"image": "assets/images/s6.png", "title": "Logout", "screenRoute": "logout", "isLogout": true, "icon": Icons.logout_outlined},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: ListView(
        children: [
          // Modern Header Section
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primaryColor.value, primaryColor.value.withOpacity(0.8)]),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                            child: Icon(Icons.arrow_back_ios_new, color: background.value, size: 18),
                          ),
                        ),
                        Text(
                          "My Profile",
                          style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: background.value),
                        ),
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Icons.settings, color: background.value, size: 20),
                        ),
                      ],
                    ),
                  ),

                  // Profile Avatar
                  SizedBox(height: 4),
                  Obx(() {
                    final user = authController.currentUser.value;
                    final profilePic = user?.displayPicture;
                    final isLoading = shopController.isCheckingShop.value;

                    return Skeletonizer(
                      enabled: isLoading,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 100,
                            width: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: background.value, width: 4),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: Offset(0, 10))],
                            ),
                            child: ClipOval(
                              child: profilePic != null && profilePic.isNotEmpty
                                  ? Image.network(
                                      profilePic,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                    )
                                  : Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: InkWell(
                              onTap: () {
                                // Handle camera tap
                              },
                              child: Container(
                                height: 32,
                                width: 32,
                                decoration: BoxDecoration(
                                  color: background.value,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: primaryColor.value, width: 3),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
                                ),
                                child: Icon(Icons.camera_alt, color: primaryColor.value, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // User Info
                  SizedBox(height: 12),
                  Obx(() {
                    final user = authController.currentUser.value;
                    final isLoading = shopController.isCheckingShop.value;

                    return Skeletonizer(
                      enabled: isLoading,
                      child: Column(
                        children: [
                          Text(
                            user?.displayName ?? "Guest User",
                            style: TextStyle(fontSize: 22, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: background.value),
                          ),
                          SizedBox(height: 6),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.email_outlined, color: background.value, size: 14),
                                SizedBox(width: 6),
                                Text(
                                  user?.email ?? "user@email.com",
                                  style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: background.value),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 4),
                          if (user?.village != null || user?.homeAddress != null)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.location_on_outlined, color: background.value, size: 14),
                                  SizedBox(width: 6),
                                  Text(
                                    user?.homeAddress ?? user?.village ?? "No location",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: background.value),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  }),

                  // Action Buttons
                  SizedBox(height: 16),
                  Obx(() {
                    final hasShop = shopController.hasShop.value && shopController.myShops.isNotEmpty;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => editProfileBottomSheet(context),
                              child: Container(
                                height: 36,
                                decoration: BoxDecoration(
                                  color: background.value,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.edit_outlined, size: 15, color: primaryColor.value),
                                    SizedBox(width: 6),
                                    Text(
                                      "Edit Profile",
                                      style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (hasShop) ...[
                            SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: () => shopController.openMyShop(),
                                child: Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: background.value,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.store_outlined, size: 15, color: primaryColor.value),
                                      SizedBox(width: 6),
                                      Text(
                                        "My Shop",
                                        style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                  // Bottom Padding
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
          // Menu Section
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Account Settings",
                  style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                ),
                SizedBox(height: 16),
                Obx(
                  () => Column(
                    children: List.generate(getProfileList().length, (index) {
                      final profileList = getProfileList();
                      final isLogout = profileList[index]["isLogout"] == true;

                      return InkWell(
                        onTap: () {
                          if (profileList[index]["screenRoute"] == "logout") {
                            _showLogoutConfirmation(context);
                          } else if (profileList[index]["screenRoute"] == "notification") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationScreen()));
                          } else if (profileList[index]["screenRoute"] == "security") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => SecuritySettings()));
                          } else if (profileList[index]["screenRoute"] == "My Orders") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => MyOrders(backIcon: true)));
                          } else if (profileList[index]["screenRoute"] == "My Messages") {
                            // Navigator.push(context, MaterialPageRoute(builder: (context) => AllChats()));
                          } else if (profileList[index]["screenRoute"] == "community") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const CommunityListScreen()));
                          } else if (profileList[index]["screenRoute"] == "categories") {
                            Get.toNamed('/add-category');
                          } else if (profileList[index]["screenRoute"] == "chat_test") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatTestScreen()));
                          } else if (profileList[index]["screenRoute"] == "create-shop") {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => CreateShop()));
                          } else if (profileList[index]["screenRoute"] == "my-shop") {
                            shopController.openMyShop();
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isLogout ? Colors.red.withOpacity(0.05) : background.value,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isLogout ? Colors.red.withOpacity(0.2) : lightGrey.value.withOpacity(0.5)),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: Offset(0, 2))],
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  color: isLogout ? Colors.red.withOpacity(0.1) : primaryColor.value.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(child: Icon(profileList[index]["icon"] ?? Icons.help_outline, color: isLogout ? Colors.red : primaryColor.value, size: 24)),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  "${profileList[index]["title"]}",
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: isLogout ? Colors.red : grey3.value),
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: isLogout ? Colors.red : grey2.value),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  editProfileBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) {
          final user = authController.currentUser.value;
          nameController.text = user?.displayName ?? "";
          emailController.text = user?.email ?? "";
          locationController.text = user?.homeAddress ?? user?.village ?? "";

          return Container(
            decoration: BoxDecoration(
              color: background.value,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
                ),

                // Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Profile',
                        style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.close, color: darkGrey.value),
                      ),
                    ],
                  ),
                ),

                Divider(),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 16),

                        // Name Field
                        Text(
                          'Name',
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                        SizedBox(height: 8),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter your name',
                            filled: true,
                            fillColor: lightGrey.value,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Email Field
                        Text(
                          'Email',
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                        SizedBox(height: 8),
                        TextField(
                          controller: emailController,
                          decoration: InputDecoration(
                            hintText: 'Enter your email',
                            filled: true,
                            fillColor: lightGrey.value,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Location Field
                        Text(
                          'Location',
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                        SizedBox(height: 8),
                        TextField(
                          controller: locationController,
                          decoration: InputDecoration(
                            hintText: 'Enter your location',
                            filled: true,
                            fillColor: lightGrey.value,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: Icon(Icons.location_on, color: primaryColor.value, size: 20),
                            ),
                          ),
                        ),
                        SizedBox(height: 32),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Get.back();
                              // TODO: Implement save profile logic
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: primaryColor.value,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'Save Changes',
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                        SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Build stat card widget
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.value,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: primaryColor.value, size: 24),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w800, color: darkGrey.value),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
          ),
        ],
      ),
    );
  }

  /// Show logout confirmation dialog
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Logout',
            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
          ),
          actions: [
            // Cancel button
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey3.value),
              ),
            ),
            // Logout button
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog

                // Get AuthController and logout
                final AuthController authController = Get.find<AuthController>();
                await authController.logout();
              },
              child: Text(
                'Logout',
                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
