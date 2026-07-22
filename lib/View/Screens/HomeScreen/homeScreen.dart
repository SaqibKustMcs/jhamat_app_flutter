import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/View/Screens/AllCategories/allCategories.dart';
import 'package:cloth_shop_flutter/View/Screens/MyCart/myCart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../Controller/appControllers.dart';
import '../../../Controllers/Favourite/favourite_controller.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Controllers/Cart/cart_controller.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Models/Product/product_model.dart';
import '../../Widgets/commonWidgets.dart';
import '../../Widgets/searchBar.dart';
import '../../Widgets/promotional_carousel.dart';
import '../../Widgets/shop_card.dart';
import '../../Widgets/animated_add_to_cart.dart';
import '../../Widgets/product_detail_bottom_sheet.dart';
import '../../Widgets/product_grid_card.dart';
import '../../Widgets/modal_banner.dart';
import '../Search/search_screen.dart';
import '../AllShops/all_shops_screen.dart';
import '../AllProducts/all_products_screen.dart';
import '../../../Controllers/Auth/auth_controller.dart';
import '../../../Controllers/Address/delivery_address_controller.dart';
import '../../../Controllers/Banner/banner_controller.dart';
import '../MapPicker/map_picker_screen.dart';
import '../MyProfile/myProfile.dart';
import '../Notification/notification.dart';
import 'package:cloth_shop_flutter/Controllers/Notification/notification_controller.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isFavourite = false;
  // GlobalKey for cart icon to use as animation target
  final GlobalKey cartIconKey = GlobalKey();

  List products = [
    {"pImage": "assets/images/mobile.svg", "name": "Mobiles"},
    {"pImage": "assets/images/watches.svg", "name": "Watches"},
    {"pImage": "assets/images/laptop.svg", "name": "Laptops"},
    {"pImage": "assets/images/vsSets.svg", "name": "VR Sets"},
    {"pImage": "assets/images/printers.svg", "name": "Printers"},
  ];
  List gridProducts = [
    {
      "pImage": "assets/images/img12.png",
      "name": "Monitor LG 22”inc 4K 120Fps",
      "price": "\$ 199.99",
      "isfav": false,
    },
    {
      "pImage": "assets/images/img.png",
      "name": "Aestechic Mug - white variant",
      "price": "\$ 1199.99",
      "isfav": false,
    },
    {
      "pImage": "assets/images/img12.png",
      "name": "Monitor LG 22”inc 4K 120Fps",
      "price": "\$ 193.99",
      "isfav": false,
    },
    {
      "pImage": "assets/images/img12.png",
      "name": "Monitor LG 22”inc 4K 120Fps",
      "price": "\$ 199.99",
      "isfav": false,
    },
    {
      "pImage": "assets/images/img.png",
      "name": "Aestechic Mug - white variant",
      "price": "\$ 9.99",
      "isfav": false,
    },
    {
      "pImage": "assets/images/img.png",
      "name": "Aestechic Mug - white variant",
      "price": "\$ 9.99",
      "isfav": false,
    },
  ];
  AppController appController = AppController();
  late ShopController shopController;
  final AuthController authController = Get.find<AuthController>();
  final DeliveryAddressController addressController = Get.find<DeliveryAddressController>();

  @override
  void initState() {
    super.initState();
    // Initialize shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }

    // Fetch all shops, featured products, and show modal banners
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shopController.fetchAllShops();
      shopController.fetchFeaturedProducts();
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().refreshUnreadCount();
      }
      if (Get.isRegistered<FavouriteController>()) {
        Get.find<FavouriteController>().fetchWishlist();
      }
      // Delay slightly so the home screen renders first
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) ModalBannerOverlay.showIfNeeded(context);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var a = MediaQuery.of(context).size.width;
    print(a);
    return Obx(
      () => Scaffold(
        backgroundColor: background.value,
        body: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification? overscroll) {
            overscroll?.disallowIndicator();
            return true;
          },
          child: SafeArea(
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    RepaintBoundary(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Profile Image (Top Left)
                            RepaintBoundary(
                              child: Obx(() {
                                final user = authController.currentUser.value;
                                final profilePic = user?.displayPicture;
                                return InkWell(
                                  onTap: () {
                                    // Navigate to profile screen
                                    Get.to(
                                      () => MyProfile(),
                                      transition: Transition.rightToLeftWithFade,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      color: lightGrey.value,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: primaryColor.value.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: profilePic != null && profilePic.isNotEmpty
                                        ? ClipOval(
                                            child: CachedNetworkImage(
                                              imageUrl: profilePic,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    primaryColor.value,
                                                  ),
                                                ),
                                              ),
                                              errorWidget: (context, url, error) =>
                                                  Icon(Icons.person, color: grey2.value, size: 20),
                                            ),
                                          )
                                        : Icon(Icons.person, color: grey2.value, size: 20),
                                  ),
                                );
                              }),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => MapPickerScreen.push(context),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Delivery address",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: "Nunito Sans",
                                        fontWeight: FontWeight.w400,
                                        color: grey2.value,
                                      ),
                                    ),
                                    RepaintBoundary(
                                      child: Obx(
                                        () => Row(
                                          children: [
                                            SvgPicture.asset(
                                              "assets/images/Group 19.svg",
                                              height: 11,
                                              width: 9,
                                            ),
                                            SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                addressController.deliveryAddress.value,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontFamily: "Nunito Sans",
                                                  fontWeight: FontWeight.w600,
                                                  color: darkGrey.value,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: grey3.value,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                RepaintBoundary(
                                  child: Obx(() {
                                    final user = authController.currentUser.value;
                                    final notifCtrl = Get.find<NotificationController>();
                                    final unread = notifCtrl.unreadCount.value;
                                    return InkWell(
                                      onTap: () {
                                        if (user == null) {
                                          controllerToast(
                                            'Sign in required',
                                            'Please sign in to view notifications',
                                            backgroundColor: Colors.orange.shade400,
                                            colorText: Colors.white,
                                          );
                                          return;
                                        }
                                        Get.to(
                                          () => const NotificationScreen(),
                                          transition: Transition.rightToLeftWithFade,
                                        )?.then((_) => notifCtrl.refreshUnreadCount());
                                      },
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        height: 40,
                                        width: 40,
                                        decoration: BoxDecoration(
                                          color: lightGrey.value,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Center(
                                              child: SvgPicture.asset(
                                                "assets/images/bell.svg",
                                                height: 16,
                                                width: 14.4,
                                              ),
                                            ),
                                            if (user != null && unread > 0)
                                              Positioned(
                                                right: 4,
                                                top: 4,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 1,
                                                  ),
                                                  constraints: const BoxConstraints(
                                                    minWidth: 14,
                                                    minHeight: 14,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: primaryColor.value,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      unread > 99 ? '99+' : unread.toString(),
                                                      style: TextStyle(
                                                        color: btnTxtColor.value,
                                                        fontSize: 9,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    // Navigate to cart screen
                                    Get.to(
                                      () => const MyCart(),
                                      transition: Transition.rightToLeftWithFade,
                                    );
                                  },
                                  child: Container(
                                    key: cartIconKey,
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      color: lightGrey.value,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Obx(() {
                                      final cartController = Get.find<CartController>();
                                      final count = cartController.cartItemCount.value;
                                      return Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Center(
                                            child: SvgPicture.asset(
                                              "assets/images/cart.svg",
                                              height: 16,
                                              width: 14.4,
                                            ),
                                          ),
                                          if (count > 0)
                                            Positioned(
                                              right: 4,
                                              top: 4,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 4,
                                                  vertical: 1,
                                                ),
                                                constraints: const BoxConstraints(
                                                  minWidth: 14,
                                                  minHeight: 14,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: primaryColor.value,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    count > 99 ? '99+' : count.toString(),
                                                    style: TextStyle(
                                                      color: btnTxtColor.value,
                                                      fontSize: 9,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ), // end RepaintBoundary (header row)
                    SizedBox(height: 24),
                    // ── Search tap target ──────────────────────────────
                    GestureDetector(
                      onTap: SearchScreen.push,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: lightGrey.value,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: lightGrey.value, width: 1),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 14),
                            SvgPicture.asset(
                              'assets/images/search.svg',
                              height: 16,
                              width: 16,
                              color: grey2.value,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Search products…',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w500,
                                color: grey2.value,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    Expanded(
                      child: CustomScrollView(
                        shrinkWrap: true,
                        slivers: [
                          SliverList(
                            delegate: SliverChildListDelegate([
                              // Promotional Carousel Slider — gap hidden when no banners
                              Obx(() {
                                final ctrl = Get.isRegistered<BannerController>()
                                    ? Get.find<BannerController>()
                                    : null;
                                final hasBanners =
                                    ctrl != null &&
                                    !ctrl.isLoadingCarousel.value &&
                                    ctrl.carouselBanners.isNotEmpty;
                                if (!hasBanners) return const SizedBox.shrink();
                                // Match spacing to carousel: multi-banner has dots (+12 inside widget); single has none.
                                final multi = ctrl.carouselBanners.length > 1;
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const RepaintBoundary(child: PromotionalCarousel()),
                                    SizedBox(height: multi ? 24 : 12),
                                  ],
                                );
                              }),

                              // Shops Section
                              _buildShopsSection(),
                              const SizedBox(height: 24),
                            ]),
                          ),
                          // Featured Products section — title + reactive grid
                          _buildFeaturedSection(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build shops section with horizontal ListView
  Widget _buildShopsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Featured Shops",
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            GestureDetector(
              onTap: AllShopsScreen.push,
              child: Text(
                "View All",
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w400,
                  color: primaryColor.value,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),

        // Shops List
        Obx(() {
          if (shopController.isLoading.value) {
            return _buildShopsLoadingState();
          } else if (shopController.allShops.isEmpty) {
            return _buildShopsEmptyState();
          } else {
            return _buildShopsList();
          }
        }),
      ],
    );
  }

  /// Build loading state for shops
  Widget _buildShopsLoadingState() {
    return SizedBox(
      height: 212,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(bottom: 12),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Skeletonizer(
            key: ValueKey('shop_skeleton_$index'), // Unique key for each skeleton
            enabled: true,
            child: ShopCard(
              shop: ShopModel(
                id: 'loading_$index',
                shopName: 'Loading Shop',
                description: 'Loading description',
                profileImage: '',
                isVerified: false,
              ),
              width: 160,
              height: 200,
            ),
          );
        },
      ),
    );
  }

  /// Build empty state for shops
  Widget _buildShopsEmptyState() {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store_outlined, size: 40, color: grey2.value),
            SizedBox(height: 8),
            Text(
              'No shops available',
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w500,
                color: grey2.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build shops list
  Widget _buildShopsList() {
    return SizedBox(
      height: 212,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(bottom: 12),
        itemCount: shopController.allShops.length,
        itemBuilder: (context, index) {
          final shop = shopController.allShops[index];
          return RepaintBoundary(
            child: ShopCard(shop: shop, width: 160, height: 200),
          );
        },
      ),
    );
  }

  /// Sliver that holds the "Featured Products" title + a reactive grid.
  /// Using SliverToBoxAdapter + Obx so the grid rebuilds independently when
  /// featuredProducts or isLoadingFeaturedProducts changes.
  Widget _buildFeaturedSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Featured Products",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: darkGrey.value,
                ),
              ),
              GestureDetector(
                onTap: AllProductsScreen.pushFeatured,
                child: Text(
                  "View All",
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w400,
                    color: primaryColor.value,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (shopController.isLoadingFeaturedProducts.value) {
              return _buildFeaturedProductsLoadingState();
            } else if (shopController.featuredProducts.isEmpty) {
              return _buildFeaturedProductsEmptyState();
            } else {
              return _buildFeaturedProductsList();
            }
          }),
        ],
      ),
    );
  }

  /// Shimmer loading grid (6 skeleton cards)
  Widget _buildFeaturedProductsLoadingState() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        clipBehavior: Clip.none,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 300,
          mainAxisExtent: 220,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Skeletonizer(
            key: ValueKey('skeleton_$index'),
            enabled: true,
            child: Container(
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 112.5,
                    decoration: BoxDecoration(
                      color: lightGrey.value,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(6),
                        topLeft: Radius.circular(6),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(13.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 14, width: double.infinity, color: lightGrey.value),
                        const SizedBox(height: 8),
                        Container(height: 16, width: 80, color: lightGrey.value),
                        const SizedBox(height: 11),
                        Container(
                          height: 31,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: lightGrey.value,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Empty state when no featured products exist
  Widget _buildFeaturedProductsEmptyState() {
    return Container(
      height: 200,
      margin: const EdgeInsets.only(bottom: 30),
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 48, color: grey2.value),
            const SizedBox(height: 12),
            Text(
              'No featured products available',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w500,
                color: grey2.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Non-scrollable product grid + load-more button (lives inside SliverToBoxAdapter)
  Widget _buildFeaturedProductsList() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30.0),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            clipBehavior: Clip.none,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              mainAxisExtent: 225,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: shopController.featuredProducts.length,
            itemBuilder: (context, index) {
              final product = shopController.featuredProducts[index];
              return RepaintBoundary(
                child: ProductGridCard(product: product, cartIconKey: cartIconKey),
              );
            },
          ),
          // Load-more / end indicator
          Obx(() {
            if (shopController.isLoadingMoreFeatured.value) {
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
            if (!shopController.hasMoreFeatured.value) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Center(
                  child: Text(
                    'All products loaded',
                    style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _LoadMoreButton(onTap: shopController.loadMoreFeaturedProducts),
            );
          }),
        ],
      ),
    );
  }

  /// Build individual product card (kept for legacy; new code uses ProductGridCard)
  Widget _buildProductCard(ProductModel product, int index) {
    // Get the primary image or use placeholder
    final imageUrl = product.primaryImage;
    final hasDiscount = product.hasDiscount;
    final effectivePrice = product.effectivePrice;
    final originalPrice = product.price;

    // Check if user owns this product's shop
    final currentUser = authController.currentUser.value;
    final isOwner = currentUser?.id != null && product.shopId != null
        ? shopController.allShops.any(
            (shop) => shop.id == product.shopId && shop.ownerId == currentUser!.id,
          )
        : false;

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ProductDetailBottomSheet(product: product, isOwner: isOwner),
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
                  child: RepaintBoundary(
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
                  SizedBox(height: 11),
                  // Animated Add to Cart Button
                  RepaintBoundary(
                    child: AnimatedAddToCartButton(product: product, cartIconKey: cartIconKey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared Load More button ───────────────────────────────────────────────────

class _LoadMoreButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LoadMoreButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: lightGrey.value,
          foregroundColor: primaryColor.value,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        icon: const Icon(Icons.expand_more_rounded, size: 20),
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
    );
  }
}
