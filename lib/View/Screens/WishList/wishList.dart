import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../Constants/colors.dart';
import '../../../Controllers/Cart/cart_controller.dart';
import '../../../Controllers/Favourite/favourite_controller.dart';
import '../../../Models/Product/product_model.dart';
import '../../Widgets/product_detail_bottom_sheet.dart';

class WishList extends StatelessWidget {
  const WishList({super.key});

  @override
  Widget build(BuildContext context) {
    final favController = Get.find<FavouriteController>();
    final cartController = Get.find<CartController>();

    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_back, color: darkGrey.value, size: 20),
                    ),
                  ),
                  Text(
                    "Wishlist",
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  // Refresh button
                  GestureDetector(
                    onTap: () => favController.fetchWishlist(),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.refresh, color: darkGrey.value, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // ── Content ─────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (favController.isLoading.value) {
                  return _buildLoadingState();
                }

                if (favController.wishlistProducts.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => favController.fetchWishlist(),
                  color: primaryColor.value,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    itemCount: favController.wishlistProducts.length,
                    itemBuilder: (context, index) {
                      final product = favController.wishlistProducts[index];
                      return _buildWishlistItem(
                        context,
                        product,
                        favController,
                        cartController,
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistItem(
    BuildContext context,
    ProductModel product,
    FavouriteController favController,
    CartController cartController,
  ) {
    final imageUrl = product.primaryImage;
    final hasDiscount = product.hasDiscount;
    final effectivePrice = product.effectivePrice;

    // No outer GestureDetector wrapping the whole card — each action area is
    // independently tappable so "Add to cart" and the heart never conflict.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: cardColor.value,
      ),
      child: Row(
        children: [
          // ── Remove from wishlist ───────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => favController.toggleFavourite(
              product.id ?? '',
              product: product,
            ),
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SvgPicture.asset(
                "assets/images/redheart.svg",
                height: 22,
                width: 22,
              ),
            ),
          ),

          // ── Product image (tappable → opens detail sheet) ─────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => ProductDetailBottomSheet(product: product),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 72,
                width: 72,
                color: lightGrey.value,
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: lightGrey.value),
                        errorWidget: (_, __, ___) =>
                            Icon(Icons.image_not_supported, color: grey2.value, size: 30),
                      )
                    : Icon(Icons.image, color: grey2.value, size: 30),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // ── Name & price (tappable → opens detail sheet) ──────────────
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => ProductDetailBottomSheet(product: product),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    product.name ?? 'Product',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w500,
                      color: darkGrey.value,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${product.currency ?? 'PKR'} ${effectivePrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: "Nunito Sans",
                          fontWeight: FontWeight.w700,
                          color: primaryColor.value,
                        ),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '${product.currency ?? 'PKR'} ${product.price?.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: "Nunito Sans",
                            color: grey2.value,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),  // closes Expanded
          const SizedBox(width: 8),

          // ── Add to cart ─────────────────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final added = await cartController.addToCart(product);
              if (added) {
                Fluttertoast.showToast(
                  msg: '${product.name ?? 'Item'} added to cart',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  backgroundColor: Colors.green.shade600,
                  textColor: Colors.white,
                );
              }
            },
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: primaryColor.value,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  "Add to cart",
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w600,
                    color: btnTxtColor.value,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 96,
          decoration: BoxDecoration(
            color: cardColor.value,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/images/redheart.svg",
            width: 64,
            height: 64,
            colorFilter: ColorFilter.mode(grey2.value, BlendMode.srcIn),
          ),
          const SizedBox(height: 16),
          Text(
            "Your wishlist is empty",
            style: TextStyle(
              fontSize: 18,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the heart icon on products\nto save them here",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Nunito Sans",
              color: grey2.value,
            ),
          ),
        ],
      ),
    );
  }
}
