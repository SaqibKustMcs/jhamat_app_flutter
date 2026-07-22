import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Favourite/favourite_controller.dart';
import 'package:cloth_shop_flutter/Models/Product/product_model.dart';
import 'package:cloth_shop_flutter/View/Widgets/animated_add_to_cart.dart';
import 'package:cloth_shop_flutter/View/Widgets/product_detail_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

/// Shared product grid card — identical to the one on HomeScreen and ShopDetail.
/// Pass [cartIconKey] from the parent if you have a cart icon to animate toward;
/// omit it and the add-to-cart button still works without the fly animation.
class ProductGridCard extends StatelessWidget {
  final ProductModel product;
  final bool isOwner;
  final GlobalKey? cartIconKey;

  const ProductGridCard({
    super.key,
    required this.product,
    this.isOwner = false,
    this.cartIconKey,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.primaryImage;
    final hasDiscount = product.hasDiscount;
    final effectivePrice = product.effectivePrice;
    final originalPrice = product.price;

    return InkWell(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ProductDetailBottomSheet(product: product, isOwner: isOwner),
      ),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image + badges ────────────────────────────────────────────
            Stack(
              children: [
                Container(
                  height: 112.5,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), topLeft: Radius.circular(8)),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), topLeft: Radius.circular(8)),
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: lightGrey.value,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(primaryColor.value))),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: lightGrey.value,
                              child: Icon(Icons.image_not_supported, color: grey2.value, size: 40),
                            ),
                          )
                        : Container(color: lightGrey.value, child: Icon(Icons.image, color: grey2.value, size: 40)),
                  ),
                ),

                // Discount badge
                if (hasDiscount)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: redCardColor.value, borderRadius: BorderRadius.circular(4)),
                      child: Text(
                        '-${product.discountPercentage.toStringAsFixed(0)}%',
                        style: TextStyle(fontSize: 10, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: btnTxtColor.value),
                      ),
                    ),
                  ),

                // Favourite button
                Positioned(
                  top: 10, right: 10,
                  child: RepaintBoundary(
                    child: Obx(() {
                      final fav = Get.find<FavouriteController>();
                      final isFav = fav.isFavourite(product.id);
                      return InkWell(
                        onTap: () => fav.toggleFavourite(product.id ?? '', product: product),
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: cardColor.value),
                          child: Center(
                            child: SvgPicture.asset(
                              isFav ? 'assets/images/redheart.svg' : 'assets/images/Heart.svg',
                              width: 16, height: 16,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),

            // ── Details ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? 'Unnamed Product',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w400, color: darkGrey.value),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${product.currency ?? 'PKR'} ${effectivePrice.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '${product.currency ?? 'PKR'} ${originalPrice?.toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value, decoration: TextDecoration.lineThrough),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 11),
                  RepaintBoundary(
                    child: AnimatedAddToCartButton(
                      product: product,
                      cartIconKey: cartIconKey ?? GlobalKey(),
                    ),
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
