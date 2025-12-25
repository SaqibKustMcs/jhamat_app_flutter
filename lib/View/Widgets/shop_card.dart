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
        margin: EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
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
                    
                    // Shop Status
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
