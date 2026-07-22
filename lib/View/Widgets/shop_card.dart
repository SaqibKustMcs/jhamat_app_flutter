import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Constants/colors.dart';
import '../../Models/Shop/shop_model.dart';
import '../Screens/ShopDetail/shopDetail.dart';
import '../../Controllers/Auth/auth_controller.dart';

class ShopCard extends StatelessWidget {
  final ShopModel shop;
  final double width;
  final double height;

  const ShopCard({
    super.key,
    required this.shop,
    this.width = 160,
    this.height = 200,
  });

  Color _badgeColor(String badge) {
    switch (badge) {
      case 'top_seller':  return const Color(0xffB34E10);
      case 'new_arrival': return Colors.green.shade600;
      case 'premium':     return Colors.purple.shade600;
      case 'hot_deal':    return Colors.red.shade600;
      case 'flash_sale':  return Colors.pink.shade600;
      case 'trusted':     return Colors.blue.shade600;
      case 'best_value':  return Colors.teal.shade600;
      case 'staff_pick':  return Colors.indigo.shade600;
      default:            return Colors.grey.shade600;
    }
  }

  String _badgeLabel(String badge) {
    const labels = {
      'top_seller': 'Top Seller', 'new_arrival': 'New Arrival',
      'premium': 'Premium',       'hot_deal': 'Hot Deal',
      'flash_sale': 'Flash Sale', 'trusted': 'Trusted',
      'best_value': 'Best Value', 'staff_pick': 'Staff Pick',
    };
    return labels[badge] ?? badge;
  }

  bool _isOwnerShop() {
    final authController = Get.find<AuthController>();
    final currentUser = authController.currentUser.value;
    if (currentUser?.id != null && shop.ownerId != null) {
      return currentUser!.id == shop.ownerId;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Check if current user is the shop owner
        final isOwner = _isOwnerShop();
        // Navigate to shop detail page with correct owner status
        Get.to(() => ShopDetail(shop: shop, isOwner: isOwner));
      },
      child: Container(
        width: width,
        height: height,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Image
            Container(
              height: height * 0.6,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                color: lightGrey.value,
              ),
              child: shop.profileImage != null && shop.profileImage!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: Image.network(
                        shop.profileImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: lightGrey.value,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: Icon(
                              Icons.store,
                              size: 40,
                              color: grey2.value,
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            decoration: BoxDecoration(
                              color: lightGrey.value,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null,
                                strokeWidth: 2,
                                color: primaryColor.value,
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Icon(
                        Icons.store,
                        size: 40,
                        color: grey2.value,
                      ),
                    ),
            ),
            
            // Shop Info
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shop Name
                    Text(
                      shop.shopName ?? 'Shop',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: darkGrey.value,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 4),
                    
                    // Shop Description
                    if (shop.description != null && shop.description!.isNotEmpty)
                      Expanded(
                        child: Text(
                          shop.description!,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w400,
                            color: grey2.value,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    
                    SizedBox(height: 8),
                    
                    // Shop Status + first badge
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: shop.isVerified == true
                                ? Colors.green.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            shop.isVerified == true ? 'Verified' : 'Pending',
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w500,
                              color: shop.isVerified == true ? Colors.green : Colors.orange,
                            ),
                          ),
                        ),
                        if (shop.badges != null && shop.badges!.isNotEmpty) ...[
                          SizedBox(width: 4),
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _badgeColor(shop.badges!.first).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _badgeLabel(shop.badges!.first),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontFamily: "Nunito Sans",
                                  fontWeight: FontWeight.w600,
                                  color: _badgeColor(shop.badges!.first),
                                ),
                              ),
                            ),
                          ),
                        ],
                        Spacer(),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: grey2.value,
                        ),
                      ],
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
