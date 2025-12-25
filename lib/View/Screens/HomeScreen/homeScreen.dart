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
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Controllers/Cart/cart_controller.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Models/Product/product_model.dart';
import '../../Widgets/commonWidgets.dart';
import '../../Widgets/searchBar.dart';
import '../../Widgets/promotional_carousel.dart';
import '../../Widgets/shop_card.dart';
import '../../Widgets/animated_add_to_cart.dart';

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
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 1199.99", "isfav": false},
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 193.99", "isfav": false},
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
  ];
  AppController appController = AppController();
  late ShopController shopController;

  @override
  void initState() {
    super.initState();
    // Initialize shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }

    // Fetch all shops and featured products when home screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shopController.fetchAllShops();
      shopController.fetchFeaturedProducts();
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
                    Container(
                      width: MediaQuery.of(context).size.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Delivery address",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                              ),
                              Row(
                                children: [
                                  SvgPicture.asset("assets/images/Group 19.svg", height: 11, width: 9),
                                  Container(
                                    width: 160,
                                    child: Text(
                                      "1901 Thornridge Cir. Shiloh, Hawaii 81063",
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down_rounded, color: grey3.value),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                child: Center(child: SvgPicture.asset("assets/images/bell.svg", height: 16, width: 14.4)),
                              ),
                              SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  // Navigate to cart screen
                                  Get.to(() => const MyCart(), transition: Transition.rightToLeftWithFade);
                                },
                                child: Container(
                                  key: cartIconKey,
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                  child: Stack(
                                    children: [
                                      Center(child: SvgPicture.asset("assets/images/cart.svg", height: 16, width: 14.4)),
                                      // Cart badge
                                      Obx(() {
                                        final cartController = Get.find<CartController>();
                                        if (cartController.cartItemCount.value > 0) {
                                          return Positioned(
                                            right: 6,
                                            top: 6,
                                            child: Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: primaryColor.value,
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
                                                      : cartController.cartItemCount.value.toString(),
                                                  style: TextStyle(
                                                    color: btnTxtColor.value,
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
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    SearchBarField(
                      hintText: "Search",
                      prefixIcon: Padding(padding: const EdgeInsets.all(15.0), child: SvgPicture.asset("assets/images/search.svg", height: 14, width: 14)),
                      suffixIcon: InkWell(
                        onTap: () {
                          CommonWidgets().bottomSheetSelectCategories(context);
                        },
                        child: Padding(padding: const EdgeInsets.only(top: 15, bottom: 15), child: SvgPicture.asset("assets/images/filter.svg", height: 13.09, width: 16)),
                      ),
                      headerText: '',
                      hasHeader: false,
                      onChange: () {},
                    ),
                    SizedBox(height: 24),

                    Expanded(
                      child: CustomScrollView(
                        shrinkWrap: true,
                        slivers: [
                          SliverList(
                            delegate: SliverChildListDelegate([
                              // Promotional Carousel Slider
                              const PromotionalCarousel(),
                              const SizedBox(height: 24),

                              // Shops Section
                              _buildShopsSection(),
                              const SizedBox(height: 24),
                            ]),
                          ),
                          SliverList(
                            delegate: SliverChildListDelegate([
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Categories",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      appController.selectedBOttomTabIndex.value = 1;
                                      print(appController.selectedBOttomTabIndex.value);

                                      Get.to(() => AllCategories(backIcon: true), transition: Transition.rightToLeftWithFade);
                                    },
                                    child: Text(
                                      "View All",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              Column(
                                children: [
                                  Container(
                                    height: 88.76,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: products.length,
                                      scrollDirection: Axis.horizontal,
                                      itemBuilder: (BuildContext context, int index) {
                                        return Padding(
                                          padding: index == 0 ? EdgeInsets.only(right: 12.0) : EdgeInsets.symmetric(horizontal: 12.0),
                                          child: Container(
                                            width: 56,
                                            child: Column(
                                              children: [
                                                Container(
                                                  height: 56,
                                                  width: 56,
                                                  padding: EdgeInsets.all(8),
                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
                                                  child: SvgPicture.asset("${products[index]['pImage']}", height: 26.82, width: 43.54),
                                                ),
                                                SizedBox(height: 12),
                                                Text(
                                                  "${products[index]["name"]}",
                                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Featured",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                      ),
                                      Text(
                                        "View All",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                            ]),
                          ),

                          // Featured Products Grid
                          _buildFeaturedProductsGrid(),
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
              style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
            ),
            Text(
              "View All",
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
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
    return Container(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) {
          return Skeletonizer(
            key: ValueKey('shop_skeleton_$index'), // Unique key for each skeleton
            enabled: true,
            child: ShopCard(
              shop: ShopModel(id: 'loading_$index', shopName: 'Loading Shop', description: 'Loading description', profileImage: '', isVerified: false),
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
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
            ),
          ],
        ),
      ),
    );
  }

  /// Build shops list
  Widget _buildShopsList() {
    return Container(
      height: 230,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: shopController.allShops.length,
        itemBuilder: (context, index) {
          final shop = shopController.allShops[index];
          return ShopCard(shop: shop, width: 160, height: 200);
        },
      ),
    );
  }

  /// Build featured products grid with loading and empty states
  Widget _buildFeaturedProductsGrid() {
    print('🔍 Building featured products grid...');
    print('   isLoading: ${shopController.isLoadingFeaturedProducts.value}');
    print('   products count: ${shopController.featuredProducts.length}');

    if (shopController.isLoadingFeaturedProducts.value) {
      print('   → Showing loading state');
      return _buildFeaturedProductsLoadingState();
    } else if (shopController.featuredProducts.isEmpty) {
      print('   → Showing empty state');
      return _buildFeaturedProductsEmptyState();
    } else {
      print('   → Showing products list');
      return _buildFeaturedProductsList();
    }
  }

  /// Build loading state with shimmer effect
  Widget _buildFeaturedProductsLoadingState() {
    return SliverPadding(
      padding: EdgeInsets.only(bottom: 30.0),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300, mainAxisExtent: 220, crossAxisSpacing: 9, mainAxisSpacing: 9),
        delegate: SliverChildBuilderDelegate(
          (BuildContext ctx, index) {
            return Skeletonizer(
              key: ValueKey('skeleton_$index'), // Unique key for each skeleton
              enabled: true,
              child: Container(
                decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 112.5,
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        borderRadius: BorderRadius.only(topRight: Radius.circular(6), topLeft: Radius.circular(6)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(13.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 14, width: double.infinity, color: lightGrey.value),
                          SizedBox(height: 8),
                          Container(height: 16, width: 80, color: lightGrey.value),
                          SizedBox(height: 11),
                          Container(
                            height: 31,
                            width: double.infinity,
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: 6, // Show 6 skeleton items while loading
        ),
      ),
    );
  }

  /// Build empty state
  Widget _buildFeaturedProductsEmptyState() {
    return SliverToBoxAdapter(
      child: Container(
        height: 200,
        margin: EdgeInsets.only(bottom: 30),
        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 48, color: grey2.value),
              SizedBox(height: 12),
              Text(
                'No featured products available',
                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build featured products list
  Widget _buildFeaturedProductsList() {
    return SliverPadding(
      padding: EdgeInsets.only(bottom: 30.0),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300, mainAxisExtent: 225, crossAxisSpacing: 9, mainAxisSpacing: 9),
        delegate: SliverChildBuilderDelegate((BuildContext ctx, index) {
          final product = shopController.featuredProducts[index];
          return _buildProductCard(product, index);
        }, childCount: shopController.featuredProducts.length),
      ),
    );
  }

  /// Build individual product card
  Widget _buildProductCard(ProductModel product, int index) {
    // Get the primary image or use placeholder
    final imageUrl = product.primaryImage;
    final hasDiscount = product.hasDiscount;
    final effectivePrice = product.effectivePrice;
    final originalPrice = product.price;

    return Container(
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
                  borderRadius: BorderRadius.only(topRight: Radius.circular(6), topLeft: Radius.circular(6)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(topRight: Radius.circular(6), topLeft: Radius.circular(6)),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: lightGrey.value,
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value))),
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
                    decoration: BoxDecoration(color: redCardColor.value, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      '-${product.discountPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(fontSize: 10, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                    ),
                  ),
                ),
              // Favorite Button
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () {
                    // TODO: Implement favorite functionality
                    print('Toggle favorite for product: ${product.id}');
                  },
                  child: Container(
                    width: 24,
                    height: 24.5,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: cardColor.value),
                    child: Center(child: SvgPicture.asset("assets/images/Heart.svg")),
                  ),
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
                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                ),
                SizedBox(height: 4),
                // Price
                Row(
                  children: [
                    Text(
                      '${product.currency ?? 'PKR'} ${effectivePrice.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    if (hasDiscount) ...[
                      SizedBox(width: 6),
                      Text(
                        '${product.currency ?? 'PKR'} ${originalPrice?.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value, decoration: TextDecoration.lineThrough),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 11),
                // Animated Add to Cart Button
                AnimatedAddToCartButton(
                  product: product,
                  cartIconKey: cartIconKey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
