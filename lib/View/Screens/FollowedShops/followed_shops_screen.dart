import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Models/Shop/shop_model.dart';
import '../ShopDetail/shopDetail.dart';

class FollowedShopsScreen extends StatelessWidget {
  const FollowedShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shopController = Get.find<ShopController>();
    final authController = Get.find<AuthController>();

    // Refresh on open so the list is always current
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shopController.fetchFollowedShops();
    });

    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: darkGrey.value, size: 20),
                    ),
                  ),
                  Text(
                    "Followed Shops",
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  // Refresh button
                  GestureDetector(
                    onTap: () => shopController.fetchFollowedShops(),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.refresh, color: darkGrey.value, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // ── List ──────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (shopController.isLoadingFollowedShops.value) {
                  return _buildLoadingState();
                }

                if (shopController.followedShops.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => shopController.fetchFollowedShops(),
                  color: primaryColor.value,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: shopController.followedShops.length,
                    itemBuilder: (context, index) {
                      final shop = shopController.followedShops[index];
                      final isOwner = authController.currentUser.value?.id == shop.ownerId;
                      return _FollowedShopCard(
                        shop: shop,
                        isOwner: isOwner,
                        onUnfollow: () => shopController.toggleFollowShop(shop.id ?? ''),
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

  Widget _buildLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 88,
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
          Icon(Icons.store_outlined, size: 72, color: grey2.value),
          const SizedBox(height: 16),
          Text(
            "No followed shops yet",
            style: TextStyle(
              fontSize: 18,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap \"Follow Shop\" on any shop\nto see it here",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
          ),
        ],
      ),
    );
  }
}

class _FollowedShopCard extends StatelessWidget {
  final ShopModel shop;
  final bool isOwner;
  final VoidCallback onUnfollow;

  const _FollowedShopCard({required this.shop, required this.isOwner, required this.onUnfollow});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ShopDetail(shop: shop, isOwner: isOwner)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: cardColor.value, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            // ── Shop image ───────────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 64,
                height: 64,
                color: lightGrey.value,
                child: shop.profileImage != null && shop.profileImage!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: shop.profileImage!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: lightGrey.value),
                        errorWidget: (_, __, ___) =>
                            Icon(Icons.store, color: grey2.value, size: 30),
                      )
                    : Icon(Icons.store, color: grey2.value, size: 30),
              ),
            ),
            const SizedBox(width: 12),

            // ── Info ─────────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          shop.shopName ?? 'Shop',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w600,
                            color: darkGrey.value,
                          ),
                        ),
                      ),
                      if (shop.isVerified == true) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.verified, size: 15, color: Colors.blue),
                      ],
                    ],
                  ),
                  if (shop.description != null && shop.description!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      shop.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: grey2.value),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.people_outline, size: 13, color: grey2.value),
                      const SizedBox(width: 4),
                      Text(
                        '${shop.followers?.length ?? 0} followers',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: "Nunito Sans",
                          color: grey2.value,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // ── Following indicator + unfollow ───────────────────────────
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onUnfollow,
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check, size: 13, color: yellowColor.value),
                    const SizedBox(width: 4),
                    Text(
                      "Following",
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: yellowColor.value,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
