import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dots_indicator/dots_indicator.dart';
import '../../Models/Product/product_model.dart';
import '../../Controllers/Auth/auth_controller.dart';
import '../../Controllers/Shop/shop_controller.dart';
import '../../Constants/colors.dart';
import '../Screens/AddProduct/addProduct.dart';
import '../Screens/ImageViewer/image_viewer.dart';

/// Reusable Product Detail Bottom Sheet Widget
/// Shows product details with edit/delete options if user is the owner
class ProductDetailBottomSheet extends StatefulWidget {
  final ProductModel product;
  final bool isOwner; // Whether current user owns this product/shop
  final VoidCallback? onProductUpdated;
  final VoidCallback? onProductDeleted;

  const ProductDetailBottomSheet({Key? key, required this.product, this.isOwner = false, this.onProductUpdated, this.onProductDeleted}) : super(key: key);

  @override
  State<ProductDetailBottomSheet> createState() => _ProductDetailBottomSheetState();
}

class _ProductDetailBottomSheetState extends State<ProductDetailBottomSheet> {
  late PageController _pageController;
  late double _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = 0.0;
    _pageController = PageController();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page ?? 0.0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shopController = Get.find<ShopController>();
    final hasMultipleImages = widget.product.images != null && widget.product.images!.length > 1;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Header with close button and product name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Product name
                  Expanded(
                    child: Text(
                      widget.product.name ?? 'Product',
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 12),
                  // Close button
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: darkGrey.value.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(Icons.close, color: darkGrey.value, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Carousel with Dot Indicator
                    Stack(
                      children: [
                        if (widget.product.images != null && widget.product.images!.isNotEmpty)
                          Container(
                            height: 300,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: widget.product.images!.length,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    // Open full-screen image viewer
                                    Get.to(
                                      () => ImageViewer(
                                        images: widget.product.images!,
                                        initialIndex: index,
                                      ),
                                      transition: Transition.fadeIn,
                                      duration: Duration(milliseconds: 300),
                                    );
                                  },
                                  child: Container(
                                    margin: EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: lightGrey.value),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.network(
                                        widget.product.images![index],
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Center(child: Icon(Icons.image, size: 80, color: grey2.value)),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        else
                          Container(
                            height: 300,
                            margin: EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: lightGrey.value),
                            child: Center(child: Icon(Icons.image, size: 80, color: grey2.value)),
                          ),
                        // Dot Indicator (only show if multiple images)
                        if (hasMultipleImages)
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: DotsIndicator(
                                dotsCount: widget.product.images!.length,
                                position: _currentPage,
                                decorator: DotsDecorator(
                                  size: Size.square(8.0),
                                  activeSize: Size(24.0, 8.0),
                                  color: Colors.white.withOpacity(0.5),
                                  activeColor: Colors.white,
                                  spacing: EdgeInsets.symmetric(horizontal: 4),
                                  activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    SizedBox(height: 24),

                    // Product Info
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name

                          // Badges Row
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              // Stock Badge
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: widget.product.inStock ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(widget.product.inStock ? Icons.check_circle : Icons.cancel, size: 16, color: widget.product.inStock ? Colors.green : Colors.red),
                                    SizedBox(width: 6),
                                    Text(
                                      widget.product.inStock ? 'In Stock (${widget.product.stock})' : 'Out of Stock',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontFamily: "Nunito Sans",
                                        fontWeight: FontWeight.w600,
                                        color: widget.product.inStock ? Colors.green : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Condition Badge
                              if (widget.product.condition != null)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    widget.product.condition!,
                                    style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                  ),
                                ),

                              // Featured Badge
                              if (widget.product.isFeatured == true)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.star, size: 16, color: Colors.amber),
                                      SizedBox(width: 4),
                                      Text(
                                        'Featured',
                                        style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.amber.shade700),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),

                          SizedBox(height: 20),

                          // Price
                          Row(
                            children: [
                              if (widget.product.hasDiscount) ...[
                                Text(
                                  "${widget.product.currency ?? 'PKR'} ${widget.product.price?.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w500,
                                    color: grey2.value,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                SizedBox(width: 12),
                              ],
                              Text(
                                "${widget.product.currency ?? 'PKR'} ${widget.product.effectivePrice.toStringAsFixed(0)}",
                                style: TextStyle(fontSize: 28, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                              ),
                              if (widget.product.hasDiscount) ...[
                                SizedBox(width: 12),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                  child: Text(
                                    '${widget.product.discountPercentage.toStringAsFixed(0)}% OFF',
                                    style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: Colors.red),
                                  ),
                                ),
                              ],
                            ],
                          ),

                          SizedBox(height: 24),
                          Divider(),
                          SizedBox(height: 16),

                          // Description
                          if (widget.product.description != null && widget.product.description!.isNotEmpty) ...[
                            Text(
                              'Description',
                              style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                            ),
                            SizedBox(height: 8),
                            Text(
                              widget.product.description!,
                              style: TextStyle(fontSize: 15, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value, height: 1.5),
                            ),
                            SizedBox(height: 24),
                          ],

                          // Details Grid
                          Text(
                            'Product Details',
                            style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                          ),
                          SizedBox(height: 12),

                          _buildDetailRow('SKU', widget.product.sku ?? 'N/A'),
                          _buildDetailRow('Brand', widget.product.brand ?? 'N/A'),
                          _buildDetailRow('Color', widget.product.color ?? 'N/A'),
                          _buildDetailRow('Size', widget.product.size ?? 'N/A'),
                          _buildDetailRow('Material', widget.product.material ?? 'N/A'),
                          _buildDetailRow('Status', widget.product.status ?? 'N/A'),

                          SizedBox(height: 32),

                          // Action Buttons (only show if owner)
                          if (widget.isOwner) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Get.back();
                                      _showEditProduct(context, widget.product);
                                    },
                                    icon: Icon(Icons.edit, color: primaryColor.value),
                                    label: Text(
                                      'Edit',
                                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 14),
                                      side: BorderSide(color: primaryColor.value, width: 2),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Get.back();
                                      _showDeleteConfirmation(context, widget.product.id!);
                                    },
                                    icon: Icon(Icons.delete, color: Colors.white),
                                    label: Text(
                                      'Delete',
                                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 14),
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 32),
                          ],
                        ],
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 15, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
        ],
      ),
    );
  }

  void _showEditProduct(BuildContext context, ProductModel product) {
    // Only allow editing if user is owner
    if (!widget.isOwner) {
      Get.snackbar(
        'Access Denied',
        'You can only edit your own products',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    // Get shop from product
    final shopController = Get.find<ShopController>();
    final shop = shopController.allShops.firstWhereOrNull((s) => s.id == product.shopId) ?? shopController.myShops.firstWhereOrNull((s) => s.id == product.shopId);

    if (shop != null) {
      // Navigate to AddProduct with product for edit mode
      Get.to(() => AddProduct(shop: shop, product: product));
      widget.onProductUpdated?.call();
    } else {
      Get.snackbar('Error', 'Shop not found', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white, margin: const EdgeInsets.all(10));
    }
  }

  void _showDeleteConfirmation(BuildContext context, String productId) {
    // Only allow deleting if user is owner
    if (!widget.isOwner) {
      Get.snackbar(
        'Access Denied',
        'You can only delete your own products',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    final shopController = Get.find<ShopController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.warning_rounded, color: Colors.red, size: 48),
            ),
            SizedBox(height: 24),
            Text(
              'Delete Product',
              style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
            ),
            SizedBox(height: 12),
            Text(
              'Are you sure you want to delete this product? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
            ),
            SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: grey2.value),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey2.value),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      shopController.deleteProduct(productId);
                      widget.onProductDeleted?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Delete',
                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
