import 'package:cloth_shop_flutter/Models/Chat/chat_room_model.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../Constants/colors.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Models/Product/product_model.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Controllers/Cart/cart_controller.dart';
import '../../../Controllers/Favourite/favourite_controller.dart';
import '../../../View/Widgets/animated_add_to_cart.dart';
import '../../../View/Widgets/product_detail_bottom_sheet.dart';
import '../EditShop/editShop.dart';
import '../ShopHub/shopHub.dart';
import '../ChatDetail/chatDetail.dart';
import '../MyCart/myCart.dart';
import '../../../Controllers/Chat/chat_controller.dart';
import '../../../Controllers/Auth/auth_controller.dart';

class ShopDetail extends StatefulWidget {
  final ShopModel shop;
  final bool isOwner;

  const ShopDetail({super.key, required this.shop, this.isOwner = false});

  @override
  State<ShopDetail> createState() => _ShopDetailState();
}

class _ShopDetailState extends State<ShopDetail> {
  final shopController = Get.find<ShopController>();
  final chatController = Get.put(ChatController());
  final authController = Get.find<AuthController>();
  final cartController = Get.find<CartController>();
  final GlobalKey cartIconKey = GlobalKey(); // For animation target

  // Observable for current shop's follow status
  final RxBool _isFollowing = false.obs;

  // Custom tab index for owner
  final RxInt _selectedTabIndex = 0.obs;

  // Current shop data (can be updated)
  late ShopModel _currentShop;

  @override
  void initState() {
    super.initState();
    // Initialize with widget shop data
    _currentShop = widget.shop;

    // Initialize follow status — prefer followedShops list (always in sync)
    // over widget.shop.isFollowing which may come from a list that has no userId context.
    _isFollowing.value =
        shopController.isShopFollowed(widget.shop.id ?? '') || (widget.shop.isFollowing == true);

    // Initialize tab index
    _selectedTabIndex.value = 0;

    // Fetch fresh shop data to get updated follow status
    _refreshShopData();

    // Fetch shop products when screen loads
    if (widget.shop.id != null) {
      shopController.fetchShopProducts(widget.shop.id!);

      // Fetch followers if owner
      if (_isOwnerShop()) {
        shopController.fetchShopFollowers(widget.shop.id!);
      }
    }

    // Fetch shop categories to get category name
    if (shopController.shopCategories.isEmpty) {
      shopController.fetchShopCategories();
    }

    // Fetch villages to get village name
    if (shopController.villages.isEmpty) {
      shopController.fetchVillages();
    }
  }

  /// Refresh shop data to get updated follow status
  Future<void> _refreshShopData() async {
    if (widget.shop.id == null) return;

    try {
      final freshShop = await shopController.getShopById(widget.shop.id!);
      if (freshShop != null) {
        setState(() => _currentShop = freshShop);
        // Only update follow state from the server if we're not mid-toggle
        // (followedShops list is the primary truth; freshShop.isFollowing is computed with userId)
        _isFollowing.value =
            freshShop.isFollowing == true || shopController.isShopFollowed(widget.shop.id ?? '');
      }
    } catch (e) {
      print('❌ Error refreshing shop data: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _openChat() async {
    try {
      final currentUser = authController.currentUser.value;
      if (currentUser == null) {
        controllerToast(
          'Error',
          'Please login to start a chat',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        return;
      }

      // Show loading
      Get.dialog(
        Center(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: background.value,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primaryColor.value),
                SizedBox(height: 16),
                Text(
                  'Starting chat...',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w500,
                    color: darkGrey.value,
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Get or create chat room
      final chatRoomId = await chatController.getOrCreateChatRoom(
        buyerId: currentUser.id!,
        sellerId: widget.shop.ownerId!,
        shopId: widget.shop.id!,
      );

      // Close loading dialog
      Get.back();

      if (chatRoomId != null) {
        // Find the chat room in the list
        final chatRoom = chatController.chatRooms.firstWhereOrNull((room) => room.id == chatRoomId);

        if (chatRoom != null) {
          // Open chat detail screen
          Get.to(() => ChatDetailScreen(chatRoom: chatRoom));
        } else {
          // If chat room not found in list, create a temporary one
          final tempChatRoom = ChatRoomModel(
            id: chatRoomId,
            buyerId: currentUser.id!,
            sellerId: widget.shop.ownerId!,
            shopId: widget.shop.id!,
            unreadCount: UnreadCount(buyer: 0, seller: 0),
            isActive: true,
            participants: [currentUser.id!, widget.shop.ownerId!],
            shop: ShopInfo(
              id: widget.shop.id!,
              shopName: widget.shop.shopName ?? 'Shop',
              profileImage: widget.shop.profileImage ?? '',
            ),
          );
          Get.to(() => ChatDetailScreen(chatRoom: tempChatRoom));
        }
      } else {
        controllerToast(
          'Error',
          'Failed to start chat. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      print('❌ Error opening chat: $e');
      controllerToast(
        'Error',
        'Failed to start chat. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: Obx(() {
        return Skeletonizer(
          enabled: shopController.isLoading.value,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 170,
                      width: Get.width,
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: widget.shop.coverImage != null && widget.shop.coverImage!.isNotEmpty
                          ? Image.network(
                              widget.shop.coverImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        primaryColor.value.withOpacity(0.8),
                                        primaryColor.value,
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.store,
                                      size: 60,
                                      color: background.value.withOpacity(0.5),
                                    ),
                                  ),
                                );
                              },
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [primaryColor.value.withOpacity(0.8), primaryColor.value],
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.store,
                                  size: 60,
                                  color: background.value.withOpacity(0.5),
                                ),
                              ),
                            ),
                    ),
                    Container(
                      height: 170,
                      width: Get.width,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Column(
                        children: [
                          SizedBox(height: 70),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 18.0),
                                    child: InkWell(
                                      onTap: () {
                                        Get.back();
                                      },
                                      child: Container(
                                        height: 36,
                                        width: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: primaryColor.value,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.arrow_back_outlined,
                                            color: btnTxtColor.value,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Shop",
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: btnTxtColor.value,
                                      fontFamily: 'Spectral',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 18.0),
                                child: InkWell(
                                  onTap: () {
                                    Get.to(
                                      () => const MyCart(),
                                      transition: Transition.rightToLeftWithFade,
                                    );
                                  },
                                  child: Container(
                                    key: cartIconKey,
                                    height: 36,
                                    width: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: primaryColor.value,
                                    ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Center(
                                          child: Icon(
                                            Icons.shopping_cart_outlined,
                                            color: btnTxtColor.value,
                                            size: 20,
                                          ),
                                        ),
                                        // Cart badge
                                        Obx(() {
                                          if (cartController.cartItemCount.value > 0) {
                                            return Positioned(
                                              right: -4,
                                              top: -4,
                                              child: Container(
                                                padding: EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                                constraints: BoxConstraints(
                                                  minWidth: 16,
                                                  minHeight: 16,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    cartController.cartItemCount.value > 99
                                                        ? '99+'
                                                        : cartController.cartItemCount.value
                                                              .toString(),
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                          return SizedBox.shrink();
                                        }),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Only show Follow Shop button if user is not the owner
                    if (!_isOwnerShop())
                      Positioned(
                        right: 18,
                        bottom: 8,
                        child: Obx(
                          () => _AnimatedFollowButton(
                            isFollowing: _isFollowing.value,
                            onTap: () async {
                              if (widget.shop.id == null) return;
                              // Optimistic update
                              _isFollowing.value = !_isFollowing.value;
                              final success = await shopController.toggleFollowShop(
                                widget.shop.id!,
                              );
                              if (!success) {
                                // Revert on failure
                                _isFollowing.value = !_isFollowing.value;
                              }
                            },
                          ),
                        ),
                      ),
                    Positioned(
                      left: 18,
                      bottom: -40,
                      child: Stack(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: lightGrey.value,
                              shape: BoxShape.circle,
                              border: Border.all(width: 2, color: btnTxtColor.value),
                            ),
                            child:
                                widget.shop.profileImage != null &&
                                    widget.shop.profileImage!.isNotEmpty
                                ? ClipOval(
                                    child: Image.network(
                                      widget.shop.profileImage!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(
                                          Icons.store_outlined,
                                          size: 40,
                                          color: grey2.value,
                                        );
                                      },
                                    ),
                                  )
                                : Icon(Icons.store_outlined, size: 40, color: grey2.value),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 24,
                              width: 25,
                              decoration: BoxDecoration(
                                color: primaryColor.value,
                                shape: BoxShape.circle,
                                border: Border.all(width: 2, color: btnTxtColor.value),
                              ),
                              child: Icon(Icons.camera_alt, size: 12, color: btnTxtColor.value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.shop.shopName ?? "Shop",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: headingColor.value,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (_currentShop.isVerified == true) ...[
                              SizedBox(width: 6),
                              Icon(Icons.verified, size: 20, color: Colors.blue),
                            ],
                            if (_currentShop.badges != null && _currentShop.badges!.isNotEmpty) ...[
                              SizedBox(width: 8),
                              ..._currentShop.badges!
                                  .take(2)
                                  .map(
                                    (badge) => Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: Container(
                                        height: 18,
                                        padding: EdgeInsets.symmetric(horizontal: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(4),
                                          color: _getBadgeColor(badge),
                                        ),
                                        child: Center(
                                          child: Text(
                                            _getBadgeLabel(badge),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.white,
                                              fontFamily: 'Spectral',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                widget.shop.description ?? "No description available",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: grey2.value,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            if (widget.isOwner) ...[
                              SizedBox(width: 5),
                              GestureDetector(
                                onTap: () {
                                  Get.to(() => EditShop(shop: widget.shop));
                                },
                                child: Container(
                                  height: 36,
                                  width: 36,
                                  decoration: BoxDecoration(
                                    color: primaryColor.value,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(Icons.edit, color: btnTxtColor.value, size: 18),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // All badges row (shown when shop has 3+ badges or as a dedicated row)
                      SizedBox(height: 16),
                      // Shop Details Section
                      // _buildShopDetailsSection(),
                      // SizedBox(height: 16),
                      // Shop Sales/Reviews/Created By Section
                      _buildShopInfoSection(),
                      SizedBox(height: 16),
                      // if (widget.shop.description != null && widget.shop.description!.length > 100) ...[
                      //   SizedBox(height: 16),
                      //   ReadMoreText(
                      //     widget.shop.description!,
                      //     style: TextStyle(fontSize: 14.0, fontStyle: FontStyle.normal, fontWeight: FontWeight.w400, color: grey2.value),
                      //     trimLines: 2,
                      //     colorClickableText: primaryColor.value,
                      //     trimMode: TrimMode.Line,
                      //     trimCollapsedText: 'Read More',
                      //     trimExpandedText: ' Show less',
                      //     lessStyle: TextStyle(fontSize: 14.0, fontStyle: FontStyle.normal, fontWeight: FontWeight.w400, color: primaryColor.value),
                      //     moreStyle: TextStyle(fontSize: 14.0, fontStyle: FontStyle.normal, fontWeight: FontWeight.w400, color: primaryColor.value),
                      //   ),
                      //   SizedBox(height: 16),
                      // ],
                      // Shop Stats Section
                      _buildShopStatsSection(),
                      if (widget.isOwner) ...[
                        SizedBox(height: 24),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => ShopHub(shop: widget.shop));
                          },
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: primaryColor.value,
                            ),
                            child: Center(
                              child: Text(
                                "Shop Hub",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: btnTxtColor.value,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Chat button for non-owners
                        SizedBox(height: 24),
                        GestureDetector(
                          onTap: () => _openChat(),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: primaryColor.value,
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline,
                                    color: background.value,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Chat with Seller",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: btnTxtColor.value,
                                      fontFamily: 'Nunito Sans',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 24),
                      // If owner: Show custom tab bar with Products (count) and Followers
                      // If not owner: Show simple row with Products (count) and products grid
                      if (_isOwnerShop()) ...[
                        // Custom Tab Bar for owner
                        _buildCustomTabBar(),
                        SizedBox(height: 24),
                        // Custom Tab Content for owner
                        _buildCustomTabContent(),
                      ] else ...[
                        // Simple row with Products (count) for non-owner - no TabBar
                        _buildProductsSection(showHeader: true), // Show header text for non-owner
                      ],
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ── Badge helpers ──────────────────────────────────────────────────────────

  Color _getBadgeColor(String badge) {
    switch (badge) {
      case 'top_seller':
        return const Color(0xffB34E10);
      case 'new_arrival':
        return Colors.green.shade600;
      case 'premium':
        return Colors.purple.shade600;
      case 'hot_deal':
        return Colors.red.shade600;
      case 'flash_sale':
        return Colors.pink.shade600;
      case 'trusted':
        return Colors.blue.shade600;
      case 'best_value':
        return Colors.teal.shade600;
      case 'staff_pick':
        return Colors.indigo.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _getBadgeLabel(String badge) {
    switch (badge) {
      case 'top_seller':
        return 'Top Seller';
      case 'new_arrival':
        return 'New Arrival';
      case 'premium':
        return 'Premium';
      case 'hot_deal':
        return 'Hot Deal';
      case 'flash_sale':
        return 'Flash Sale';
      case 'trusted':
        return 'Trusted';
      case 'best_value':
        return 'Best Value';
      case 'staff_pick':
        return 'Staff Pick';
      default:
        return badge;
    }
  }

  /// Build products section
  Widget _buildProductsSection({bool showHeader = true}) {
    final isOwner = _isOwnerShop();
    return Obx(() {
      if (shopController.isLoadingProducts.value) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) ...[
              Text(
                'Products',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w700,
                  color: darkGrey.value,
                ),
              ),
              SizedBox(height: 16),
            ],
            GridView.builder(
              padding: EdgeInsets.symmetric(),
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: 4, // Show 4 skeleton items
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: lightGrey.value,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 112.5,
                        decoration: BoxDecoration(
                          color: grey2.value.withOpacity(0.3),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(13.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 12,
                              width: double.infinity,
                              color: grey2.value.withOpacity(0.3),
                            ),
                            SizedBox(height: 8),
                            Container(height: 14, width: 80, color: grey2.value.withOpacity(0.3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      }

      if (shopController.shopProducts.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) ...[
              Text(
                'Products',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w700,
                  color: darkGrey.value,
                ),
              ),
              SizedBox(height: 16),
            ],
            Container(
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: lightGrey.value.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 64, color: grey2.value),
                    SizedBox(height: 16),
                    Text(
                      'No Products Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: darkGrey.value,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.isOwner
                          ? 'Add products to your shop from Shop Hub'
                          : 'This shop has no products yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: grey2.value,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w700,
                    color: darkGrey.value,
                  ),
                ),
                Text(
                  '${shopController.shopProducts.length} items',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w500,
                    color: grey2.value,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
          ],
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: isOwner == false ? 225 : 180,
              crossAxisSpacing: 9,
              mainAxisSpacing: 9,
            ),
            itemCount: shopController.shopProducts.length,
            itemBuilder: (context, index) {
              final product = shopController.shopProducts[index];
              return _buildProductCard(product);
            },
          ),

          // ── Load-more footer ───────────────────────────────────────
          Obx(() {
            if (shopController.isLoadingMoreShopProducts.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(primaryColor.value),
                  ),
                ),
              );
            }
            if (!shopController.hasMoreShopProducts.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'All products loaded',
                    style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value),
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: TextButton.icon(
                  onPressed: shopController.loadMoreShopProducts,
                  style: TextButton.styleFrom(
                    backgroundColor: lightGrey.value,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: Icon(Icons.expand_more_rounded, size: 20, color: primaryColor.value),
                  label: Text(
                    'Load More',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                      color: primaryColor.value,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      );
    });
  }

  /// Check if current user is the shop owner
  bool _isOwnerShop() {
    // Check using isOwner parameter
    if (widget.isOwner) return true;

    // Also check by comparing user IDs
    final currentUser = authController.currentUser.value;
    if (currentUser?.id != null && widget.shop.ownerId != null) {
      return currentUser!.id == widget.shop.ownerId;
    }

    return false;
  }

  /// Build product card (same style as home page)
  Widget _buildProductCard(ProductModel product) {
    final imageUrl = product.primaryImage;
    final hasDiscount = product.hasDiscount;
    final effectivePrice = product.effectivePrice;
    final originalPrice = product.price;
    final isOwner = _isOwnerShop();

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          isDismissible: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ProductDetailBottomSheet(
            product: product,
            isOwner: isOwner,
            onProductUpdated: () {
              // Refresh products after update
              if (widget.shop.id != null) {
                shopController.fetchShopProducts(widget.shop.id!);
              }
            },
            onProductDeleted: () {
              // Refresh products after delete
              if (widget.shop.id != null) {
                shopController.fetchShopProducts(widget.shop.id!);
              }
            },
          ),
        );
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Product Image
                Container(
                  height: 112.5,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: primaryColor.value,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(6),
                      topLeft: Radius.circular(6),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(6),
                      topLeft: Radius.circular(6),
                    ),
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: lightGrey.value,
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: lightGrey.value,
                              child: Icon(Icons.image_not_supported, color: grey2.value, size: 40),
                            ),
                          )
                        : Container(
                            color: lightGrey.value,
                            child: Icon(Icons.image, color: grey2.value, size: 40),
                          ),
                  ),
                ),
                // Discount Badge
                if (hasDiscount)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: redCardColor.value,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '-${product.discountPercentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontFamily: "Nunito Sans",
                          fontWeight: FontWeight.w600,
                          color: btnTxtColor.value,
                        ),
                      ),
                    ),
                  ),
                // Favorite Button
                Positioned(
                  top: 10,
                  right: 10,
                  child: Obx(() {
                    final favController = Get.find<FavouriteController>();
                    final isFav = favController.isFavourite(product.id);
                    return InkWell(
                      onTap: () =>
                          favController.toggleFavourite(product.id ?? '', product: product),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: cardColor.value),
                        child: Center(
                          child: SvgPicture.asset(
                            isFav ? "assets/images/redheart.svg" : "assets/images/Heart.svg",
                            width: 16,
                            height: 16,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            // Product Details
            Padding(
              padding: const EdgeInsets.all(13.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name ?? 'Unnamed Product',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w400,
                      color: darkGrey.value,
                    ),
                  ),
                  SizedBox(height: 4),
                  // Price
                  Row(
                    children: [
                      Text(
                        '${product.currency ?? 'PKR'} ${effectivePrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: "Nunito Sans",
                          fontWeight: FontWeight.w600,
                          color: darkGrey.value,
                        ),
                      ),
                      if (hasDiscount) ...[
                        SizedBox(width: 6),
                        Text(
                          '${product.currency ?? 'PKR'} ${originalPrice?.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w400,
                            color: grey2.value,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  _isOwnerShop() ? SizedBox() : SizedBox(height: 11),
                  // Animated Add to Cart Button (only show if not owner's shop)
                  _isOwnerShop()
                      ? SizedBox()
                      : AnimatedAddToCartButton(product: product, cartIconKey: cartIconKey),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build shop details section
  Widget _buildShopDetailsSection() {
    return Obx(() {
      // Get category name
      String categoryName = 'N/A';
      if (widget.shop.categoryId != null) {
        final category = shopController.shopCategories.firstWhereOrNull(
          (cat) => cat.id == widget.shop.categoryId,
        );
        categoryName = category?.name ?? 'N/A';
      }

      // Get followers count
      final followersCount = widget.shop.followers?.length ?? 0;

      // Get shop creation date
      String createdDate = 'N/A';
      if (widget.shop.createdAt != null) {
        final date = widget.shop.createdAt!;
        createdDate = '${_getMonthName(date.month)} ${date.year}';
      }

      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: lightGrey.value.withOpacity(0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category
            if (categoryName != 'N/A') ...[
              Row(
                children: [
                  Icon(Icons.category_outlined, size: 18, color: grey2.value),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category',
                          style: TextStyle(
                            fontSize: 12,
                            color: grey2.value,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          categoryName,
                          style: TextStyle(
                            fontSize: 14,
                            color: headingColor.value,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
            ],
            // Followers and Following
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.people_outline, size: 18, color: grey2.value),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Followers',
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            followersCount.toString(),
                            style: TextStyle(
                              fontSize: 16,
                              color: headingColor.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (widget.shop.createdAt != null) ...[
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 18, color: grey2.value),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Created',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: grey2.value,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                createdDate,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: headingColor.value,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            // Description if available
            if (widget.shop.description != null && widget.shop.description!.isNotEmpty) ...[
              SizedBox(height: 16),
              Divider(height: 1, color: primaryColorOpacity.value),
              SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.description_outlined, size: 18, color: grey2.value),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 12,
                            color: grey2.value,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          widget.shop.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: headingColor.value,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

  /// Build shop info section (Total Sales, Reviews, Created By)
  Widget _buildShopInfoSection() {
    return Obx(() {
      // Get owner name - try to get from current shop or fetch from auth controller
      String ownerName = 'N/A';

      // Try to get owner info from shop's user object if populated
      // For now, we'll use a placeholder or fetch from API if needed
      // You may need to add user object to ShopModel if backend sends it

      // Aggregated from all product reviews (backend updates shop.rating / reviewCount).
      final rating = widget.shop.rating ?? 0.0;
      final reviewsCount = widget.shop.reviewCount ?? 0;
      final totalSales = '0'; // Placeholder - calculate from orders if available

      // Try to get owner name from current user if it's their shop
      if (_isOwnerShop()) {
        final currentUser = authController.currentUser.value;
        ownerName = currentUser?.fullName ?? 'N/A';
      } else {
        // For non-owner shops, we'd need to fetch owner info from API
        // For now, using placeholder
        ownerName = 'Shop Owner';
      }

      return Container(
        height: 70,
        width: Get.width,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 15),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: borderColor.value),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    "Total Sales",
                    style: TextStyle(
                      fontSize: 12,
                      color: grey2.value,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    totalSales,
                    style: TextStyle(
                      fontSize: 12,
                      color: headingColor.value,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: VerticalDivider(width: 2, color: grey1.value),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    "Reviews",
                    style: TextStyle(
                      fontSize: 12,
                      color: grey2.value,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: yellowColor.value, size: 14),
                      SizedBox(width: 5),
                      Text(
                        rating > 0
                            ? "${rating.toStringAsFixed(1)} · $reviewsCount reviews"
                            : "No reviews yet",
                        style: TextStyle(
                          fontSize: 12,
                          color: headingColor.value,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: VerticalDivider(width: 2, color: grey1.value),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    "Created By",
                    style: TextStyle(
                      fontSize: 12,
                      color: grey2.value,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    ownerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: headingColor.value,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Build custom tab bar
  Widget _buildCustomTabBar() {
    return Container(
      color: background.value,
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _selectedTabIndex.value = 0,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _selectedTabIndex.value == 0
                            ? primaryColor.value
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Products (${shopController.shopProducts.length} items)",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: _selectedTabIndex.value == 0
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _selectedTabIndex.value == 0 ? primaryColor.value : grey2.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => _selectedTabIndex.value = 1,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _selectedTabIndex.value == 1
                            ? primaryColor.value
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Followers",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: _selectedTabIndex.value == 1
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _selectedTabIndex.value == 1 ? primaryColor.value : grey2.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build custom tab content
  Widget _buildCustomTabContent() {
    return Obx(() {
      return SizedBox(
        // height: Get.height * 0.5,
        child: _selectedTabIndex.value == 0
            ? _buildProductsSection(showHeader: false) // Hide header text for owner
            : _buildFollowersSection(),
      );
    });
  }

  /// Build shop stats section
  Widget _buildShopStatsSection() {
    return Obx(() {
      // Get actual items count
      final itemsCount = shopController.shopProducts.length;

      // Get last update date
      String lastUpdate = 'N/A';
      if (widget.shop.updatedAt != null) {
        final date = widget.shop.updatedAt!;
        lastUpdate = '${_getMonthName(date.month)} ${date.year}';
      }

      // Get category name
      String categoryName = 'N/A';
      if (widget.shop.categoryId != null) {
        final category = shopController.shopCategories.firstWhereOrNull(
          (cat) => cat.id == widget.shop.categoryId,
        );
        categoryName = category?.name ?? 'N/A';
      }

      // Get village name
      String villageName = 'N/A';
      if (widget.shop.villageId != null) {
        final village = shopController.villages.firstWhereOrNull(
          (v) => v.id == widget.shop.villageId,
        );
        villageName = village?.name ?? 'N/A';
      }

      // Get followers count
      final followersCount = widget.shop.followers?.length ?? 0;

      return Container(
        height: 130,
        width: Get.width,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: borderColor.value),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Items",
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            itemsCount.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              color: headingColor.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: VerticalDivider(width: 1, color: primaryColorOpacity.value),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Followers",
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            followersCount.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              color: headingColor.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: VerticalDivider(width: 1, color: primaryColorOpacity.value),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Last Update",
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            lastUpdate,
                            style: TextStyle(
                              fontSize: 12,
                              color: headingColor.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: primaryColorOpacity.value),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Category",
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: headingColor.value,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: VerticalDivider(width: 1, color: primaryColorOpacity.value),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "Place",
                            style: TextStyle(
                              fontSize: 12,
                              color: grey2.value,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              villageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: headingColor.value,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Get month name from month number
  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  /// Build followers section (shop owner only)
  Widget _buildFollowersSection() {
    return Obx(() {
      if (shopController.isLoadingFollowers.value) {
        return Center(child: CircularProgressIndicator(color: primaryColor.value));
      }

      if (shopController.shopFollowers.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 64, color: grey2.value),
              SizedBox(height: 16),
              Text(
                'No Followers Yet',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: darkGrey.value,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Your shop doesn\'t have any followers yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w400,
                  color: grey2.value,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(horizontal: 0),
        itemCount: shopController.shopFollowers.length,
        itemBuilder: (context, index) {
          final follower = shopController.shopFollowers[index];
          final followerId = follower['_id'] ?? follower['id'] ?? '';
          final followerName = follower['fullName'] ?? 'Unknown User';
          final followerEmail = follower['email'] ?? '';
          final followerPic = follower['profilePic'] ?? '';

          return Container(
            margin: EdgeInsets.only(bottom: 12),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightGrey.value,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: followerPic.isNotEmpty ? NetworkImage(followerPic) : null,
                  child: followerPic.isEmpty ? Icon(Icons.person, color: grey2.value) : null,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        followerName,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: "Nunito Sans",
                          fontWeight: FontWeight.w600,
                          color: darkGrey.value,
                        ),
                      ),
                      if (followerEmail.isNotEmpty)
                        Text(
                          followerEmail,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w400,
                            color: grey2.value,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

/// Animated Follow Button Widget
class _AnimatedFollowButton extends StatefulWidget {
  final bool isFollowing;
  final VoidCallback onTap;

  const _AnimatedFollowButton({super.key, required this.isFollowing, required this.onTap});

  @override
  State<_AnimatedFollowButton> createState() => _AnimatedFollowButtonState();
}

class _AnimatedFollowButtonState extends State<_AnimatedFollowButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _wasFollowing = false;

  @override
  void initState() {
    super.initState();
    _wasFollowing = widget.isFollowing;
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(_AnimatedFollowButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFollowing != widget.isFollowing) {
      _wasFollowing = oldWidget.isFollowing;
      // Force rebuild when follow status changes
      setState(() {});
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use widget.isFollowing directly - it's the source of truth
    final isFollowing = widget.isFollowing;
    final showCheckIcon = isFollowing;
    final justChanged = _wasFollowing != isFollowing;

    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) {
        _scaleController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _scaleController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child:
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: 36,
              width: 101,
              decoration: BoxDecoration(
                color: isFollowing ? Colors.grey.shade600 : primaryColor.value,
                borderRadius: BorderRadius.circular(8),
                boxShadow: isFollowing
                    ? []
                    : [
                        BoxShadow(
                          color: primaryColor.value.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(opacity: animation, child: child),
                        );
                      },
                      child: showCheckIcon
                          ? Icon(
                              Icons.check,
                              key: const ValueKey('check'),
                              size: 16,
                              color: yellowColor.value,
                            )
                          : const SizedBox.shrink(key: ValueKey('empty')),
                    ),
                    if (showCheckIcon) const SizedBox(width: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: Text(
                        isFollowing ? "Following" : "Follow Shop",
                        key: ValueKey(isFollowing),
                        style: TextStyle(
                          fontSize: 14,
                          color: isFollowing ? yellowColor.value : btnTxtColor.value,
                          fontFamily: 'Spectral',
                          fontWeight: isFollowing ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().shimmer(
              duration: justChanged ? 500.ms : 0.ms,
              delay: 0.ms,
              color: Colors.white.withOpacity(0.3),
            ),
      ),
    );
  }
}
