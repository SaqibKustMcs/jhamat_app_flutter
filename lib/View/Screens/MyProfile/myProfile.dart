// import 'package:cloth_shop_flutter/View/Screens/AllChats/allChats.dart';
import 'package:cloth_shop_flutter/View/Screens/MyOrders/myOrders.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../Constants/colors.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Services/uploadMediaService.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../../Widgets/imagePickerActionSheet.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../Notification/notification_settings_screen.dart';
import '../CreateShop/createShop.dart';
import '../ChatTest/chatTest.dart';
import '../community/community_list_screen.dart';
import '../community/community_controller.dart';
import '../community/saved_posts_screen.dart';
import '../WishList/wishList.dart';
import '../FollowedShops/followed_shops_screen.dart';
import '../SecuritySettings/securitySettings.dart';
import '../AllCategories/allCategories.dart';
import '../ImageViewer/image_viewer.dart';
import '../../../utils/safe_navigation.dart';
import '../../../Controllers/Favourite/favourite_controller.dart';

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
  File? _selectedProfileImage; // Selected profile image file for upload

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
      {"image": "assets/images/s2.png", "title": "Saved Posts", "screenRoute": "saved-posts", "icon": Icons.bookmark_outlined},
      {"image": "assets/images/s2.png", "title": "My Orders", "screenRoute": "My Orders", "icon": Icons.shopping_bag_outlined},
      {"image": "assets/images/s2.png", "title": "My Wishlist", "screenRoute": "wishlist", "icon": Icons.favorite_outline},
      {"image": "assets/images/s2.png", "title": "Followed Shops", "screenRoute": "followed-shops", "icon": Icons.store_outlined},
      {"image": "assets/images/s3.png", "title": "Payments Options", "screenRoute": "image", "icon": Icons.payment_outlined},
      {"image": "assets/images/s4.png", "title": "Notification Settings", "screenRoute": "notification", "icon": Icons.notifications_outlined},
      {"image": "assets/images/s5.png", "title": "Shipping Details", "screenRoute": "image", "icon": Icons.local_shipping_outlined},
      {"image": "assets/images/s2.png", "title": "Manage Categories", "screenRoute": "categories", "icon": Icons.category_outlined},
      if (!shopController.hasShop.value)
        {"image": "assets/images/s2.png", "title": "Create Your Shop", "screenRoute": "create-shop", "icon": Icons.add_business_outlined},
      {"image": "assets/images/s6.png", "title": "Help Center", "screenRoute": "image", "icon": Icons.help_outline},
      {"image": "assets/images/s6.png", "title": "Logout", "screenRoute": "logout", "isLogout": true, "icon": Icons.logout_outlined},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: primaryColor.value,
        body: ListView(
          padding: EdgeInsets.zero,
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
                            onTap: () => maybePopRoute(context),
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.arrow_back_ios_new, color: btnTxtColor.value, size: 18),
                            ),
                          ),
                          Text(
                            "My Profile",
                            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: btnTxtColor.value),
                          ),
                          InkWell(
                            splashColor: Colors.transparent,
                            onTap: () {
                              Get.to(() => const SecuritySettings());
                            },
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.settings, color: btnTxtColor.value, size: 20),
                            ),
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
                            InkWell(
                              onTap: () {
                                // Open image viewer if profile picture exists
                                if (profilePic != null && profilePic.isNotEmpty) {
                                  Get.to(
                                    () => ImageViewer(
                                      images: [profilePic],
                                      initialIndex: 0,
                                    ),
                                    transition: Transition.fadeIn,
                                    duration: Duration(milliseconds: 300),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(50),
                              child: Container(
                                height: 100,
                                width: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: btnTxtColor.value, width: 2),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: Offset(0, 10))],
                                ),
                                child: ClipOval(
                                  child: _selectedProfileImage != null
                                      ? Image.file(
                                          _selectedProfileImage!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                        )
                                      : profilePic != null && profilePic.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: profilePic,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value))),
                                          errorWidget: (context, url, error) => Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                        )
                                      : Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () => _pickProfileImage(),
                                child: Container(
                                  height: 32,
                                  width: 32,
                                  decoration: BoxDecoration(
                                    color: background.value,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: btnTxtColor.value, width: 2),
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
                              style: TextStyle(fontSize: 22, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: btnTxtColor.value),
                            ),
                            SizedBox(height: 6),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.email_outlined, color: btnTxtColor.value, size: 14),
                                  SizedBox(width: 6),
                                  Text(
                                    user?.email ?? "user@email.com",
                                    style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: btnTxtColor.value),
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
                                    Icon(Icons.location_on_outlined, color: btnTxtColor.value, size: 14),
                                    SizedBox(width: 6),
                                    Text(
                                      user?.homeAddress ?? user?.village ?? "No location",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: btnTxtColor.value),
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
                                    color: background.value.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.edit_outlined, size: 15, color: btnTxtColor.value),
                                      SizedBox(width: 6),
                                      Text(
                                        "Edit Profile",
                                        style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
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
                                      color: background.value.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.store_outlined, size: 15, color: btnTxtColor.value),
                                        SizedBox(width: 6),
                                        Text(
                                          "My Shop",
                                          style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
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
              color: background.value,
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 6),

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
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          onTap: () {
                            if (profileList[index]["screenRoute"] == "logout") {
                              _showLogoutConfirmation(context);
                            } else if (profileList[index]["screenRoute"] == "notification") {
                              Get.to(() => const NotificationSettingsScreen());
                            }
                            // else if (profileList[index]["screenRoute"] == "security") {
                            //
                            // }
                            else if (profileList[index]["screenRoute"] == "My Orders") {
                              Get.to(() => MyOrders(backIcon: true));
                            } else if (profileList[index]["screenRoute"] == "My Messages") {
                              // Get.to(() => AllChats());
                            } else if (profileList[index]["screenRoute"] == "community") {
                              Get.to(() => const CommunityListScreen());
                            } else if (profileList[index]["screenRoute"] == "followed-shops") {
                              Get.to(() => const FollowedShopsScreen());
                            } else if (profileList[index]["screenRoute"] == "wishlist") {
                              Get.to(() => const WishList());
                            } else if (profileList[index]["screenRoute"] == "saved-posts") {
                              Get.to(() => const SavedPostsScreen());
                            } else if (profileList[index]["screenRoute"] == "categories") {
                              Get.to(() => AllCategories());
                            } else if (profileList[index]["screenRoute"] == "chat_test") {
                              Get.to(() => const ChatTestScreen());
                            } else if (profileList[index]["screenRoute"] == "create-shop") {
                              Get.to(() => const CreateShop());
                            } else if (profileList[index]["screenRoute"] == "my-shop") {
                              shopController.openMyShop();
                            }
                          },
                          child: Container(
                            // margin: EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            // decoration: BoxDecoration(
                            //   color: isLogout ? Colors.red.withOpacity(0.05) : background.value,
                            //   borderRadius: BorderRadius.circular(16),
                            //   border: Border.all(color: isLogout ? Colors.red.withOpacity(0.2) : lightGrey.value.withOpacity(0.5)),
                            //   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: Offset(0, 2))],
                            // ),
                            child: Row(
                              children: [
                                Container(
                                  height: 38,
                                  width: 38,
                                  decoration: BoxDecoration(
                                    color: isLogout ? Colors.red.withOpacity(0.1) : primaryColor.value.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(child: Icon(profileList[index]["icon"] ?? Icons.help_outline, color: isLogout ? Colors.red : primaryColor.value, size: 18)),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    "${profileList[index]["title"]}",
                                    style: TextStyle(fontSize: 15, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: isLogout ? Colors.red : headingColor.value),
                                  ),
                                ),
                                if (profileList[index]["screenRoute"] == "wishlist")
                                  Obx(() {
                                    final count = Get.find<FavouriteController>().wishlistIds.length;
                                    if (count == 0) return const SizedBox.shrink();
                                    return Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(color: Colors.red.shade500, borderRadius: BorderRadius.circular(12)),
                                      child: Text(count.toString(), style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                                    );
                                  }),
                                if (profileList[index]["screenRoute"] == "followed-shops")
                                  Obx(() {
                                    final count = Get.find<ShopController>().followedShops.length;
                                    if (count == 0) return const SizedBox.shrink();
                                    return Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(color: primaryColor.value, borderRadius: BorderRadius.circular(12)),
                                      child: Text(count.toString(), style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                                    );
                                  }),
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
          nameController.text = user?.fullName ?? user?.name ?? "";
          emailController.text = user?.email ?? "";
          locationController.text = user?.homeAddress ?? user?.village ?? "";

          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Obx(
                () => Container(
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
                              onPressed: () => popRoute(context),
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

                              // Profile Image Section
                              Center(
                                child: Column(
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          height: 100,
                                          width: 100,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(color: primaryColor.value, width: 3),
                                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: Offset(0, 4))],
                                          ),
                                          child: ClipOval(
                                            child: _selectedProfileImage != null
                                                ? Image.file(
                                                    _selectedProfileImage!,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) => Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                                  )
                                                : Obx(() {
                                                    final user = authController.currentUser.value;
                                                    final profilePic = user?.displayPicture;
                                                    return profilePic != null && profilePic.isNotEmpty
                                                        ? CachedNetworkImage(
                                                            imageUrl: profilePic,
                                                            fit: BoxFit.cover,
                                                            placeholder: (context, url) => Center(
                                                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value)),
                                                            ),
                                                            errorWidget: (context, url, error) => Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover),
                                                          )
                                                        : Image.asset("assets/images/Ellipse 255.png", fit: BoxFit.cover);
                                                  }),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: InkWell(
                                            onTap: () => _pickProfileImage(setModalState),
                                            child: Container(
                                              height: 32,
                                              width: 32,
                                              decoration: BoxDecoration(
                                                color: primaryColor.value,
                                                shape: BoxShape.circle,
                                                border: Border.all(color: background.value, width: 3),
                                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: Offset(0, 4))],
                                              ),
                                              child: Icon(Icons.camera_alt, color: btnTxtColor.value, size: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'Tap to change profile picture',
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: grey2.value),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24),

                              // Name Field (Editable)
                              Text(
                                'Full Name',
                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              SizedBox(height: 8),
                              TextField(
                                controller: nameController,
                                style: TextStyle(color: darkGrey.value),
                                decoration: InputDecoration(
                                  hintText: 'Enter your full name',
                                  hintStyle: TextStyle(color: grey2.value),
                                  filled: true,
                                  fillColor: lightGrey.value.withOpacity(0.5),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  prefixIcon: Icon(Icons.person_outline, color: primaryColor.value, size: 20),
                                ),
                              ),
                              SizedBox(height: 20),

                              // Email Field (Disabled)
                              Text(
                                'Email',
                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              SizedBox(height: 8),
                              TextField(
                                controller: emailController,
                                enabled: false,
                                style: TextStyle(color: grey2.value),
                                decoration: InputDecoration(
                                  hintText: 'Email cannot be changed',
                                  hintStyle: TextStyle(color: grey2.value),
                                  filled: true,
                                  fillColor: grey2.value.withOpacity(0.1),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  prefixIcon: Icon(Icons.email_outlined, color: grey2.value, size: 20),
                                  suffixIcon: Icon(Icons.lock_outline, color: grey2.value, size: 18),
                                ),
                              ),
                              SizedBox(height: 20),

                              // Location Field (Editable)
                              Text(
                                'Location',
                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              SizedBox(height: 8),
                              TextField(
                                controller: locationController,
                                style: TextStyle(color: darkGrey.value),
                                decoration: InputDecoration(
                                  hintText: 'Enter your location/address',
                                  hintStyle: TextStyle(color: grey2.value),
                                  filled: true,
                                  fillColor: lightGrey.value.withOpacity(0.5),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.only(left: 12.0, right: 8.0),
                                    child: Icon(Icons.location_on, color: primaryColor.value, size: 20),
                                  ),
                                ),
                              ),
                              SizedBox(height: 32),

                              // Save Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: authController.isLoading.value ? null : () => _saveProfile(context),
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    backgroundColor: primaryColor.value,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: authController.isLoading.value
                                      ? Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                            ),
                                            SizedBox(width: 12),
                                            Text(
                                              'Saving...',
                                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                                            ),
                                          ],
                                        )
                                      : Text(
                                          'Save Changes',
                                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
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
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Pick profile image
  Future<void> _pickProfileImage([StateSetter? setModalState]) async {
    final imagePicker = ImagePickerActionSheet(
      onCompletion: (file) async {
        File? selectedFile;

        // Handle different return types from ImagePickerActionSheet
        if (file != null) {
          if (file is File) {
            selectedFile = file;
          } else if (file is XFile) {
            selectedFile = File(file.path);
          } else if (file is String && file == 'No file selected.') {
            print('ℹ️ No image selected');
            return;
          } else {
            print('❌ Invalid file type: ${file.runtimeType}');
            _showToast('Invalid file type selected', isError: true);
            return;
          }

          if (selectedFile != null) {
            print('✅ Profile image selected: ${selectedFile.path}');
            setState(() {
              _selectedProfileImage = selectedFile;
            });
            // Update bottom sheet if it's open
            if (setModalState != null) {
              setModalState(() {});
            }
          }
        } else {
          print('ℹ️ No file selected');
        }
      },
    );

    imagePicker.showImagePickerActionSheet(context);
  }

  /// Save profile changes
  Future<void> _saveProfile(BuildContext sheetContext) async {
    final user = authController.currentUser.value;
    if (user == null) return;

    // Validation
    if (nameController.text.trim().isEmpty) {
      _showToast('Name cannot be empty', isError: true);
      return;
    }

    if (locationController.text.trim().isEmpty) {
      _showToast('Location cannot be empty', isError: true);
      return;
    }

    // Show loading
    authController.isLoading.value = true;

    // Upload profile image if selected
    String? profileImageUrl;
    if (_selectedProfileImage != null) {
      try {
        profileImageUrl = await UploadMediaService().callUploadMedia(context, 'profile', _selectedProfileImage!);
        print('✅ Profile image uploaded: $profileImageUrl');
      } catch (e) {
        print('❌ Error uploading profile image: $e');
        authController.isLoading.value = false;
        _showToast('Failed to upload profile picture. Please try again.', isError: true);
        return;
      }
    }

    // Call update profile API
    final success = await authController.updateExistingProfile(fullName: nameController.text.trim(), homeAddress: locationController.text.trim(), profilePic: profileImageUrl);

    // Hide loading
    authController.isLoading.value = false;

    if (success) {
      if (!mounted) return;
      if (!sheetContext.mounted) return;
      // Close modal bottom sheet with Navigator — not Get.back (GetX snackbar teardown can crash).
      popRoute(sheetContext);

      // Show success after the route pop so GetX overlay stack is consistent.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showToast('Profile updated successfully!');
      });

      // Clear selected image
      _selectedProfileImage = null;

      // Refresh the UI
      setState(() {});

      // Refresh community posts to show updated profile picture
      try {
        if (Get.isRegistered<CommunityController>()) {
          final communityController = Get.find<CommunityController>();
          // Refresh posts in background to update user profile pictures
          Future.delayed(Duration(milliseconds: 500), () {
            communityController.refreshPosts();
          });
        }
      } catch (e) {
        print('⚠️ Could not refresh community posts: $e');
      }
    } else {
      // Show error message
      _showToast('Failed to update profile. Please try again.', isError: true);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: isError ? errorTxtColor.value : greenCardColor.value,
      textColor: btnTxtColor.value,
      fontSize: 14,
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
        return Obx(
          () => AlertDialog(
            backgroundColor: background.value,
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
                  popRoute(context);
                },
                child: Text(
                  'Cancel',
                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey3.value),
                ),
              ),
              // Logout button
              TextButton(
                onPressed: () async {
                  popRoute(context);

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
          ),
        );
      },
    );
  }
}
