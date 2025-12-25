import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../Constants/colors.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Controllers/Order/order_controller.dart';
import '../../../Models/Order/order_model.dart';
import '../AddProduct/addProduct.dart';

class ShopHub extends StatefulWidget {
  final ShopModel shop;

  const ShopHub({super.key, required this.shop});

  @override
  State<ShopHub> createState() => _ShopHubState();
}

class _ShopHubState extends State<ShopHub> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final shopController = Get.find<ShopController>();
  final orderController = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChange);

    // Fetch products for this shop
    if (widget.shop.id != null) {
      Future.delayed(Duration.zero, () {
        shopController.fetchShopProducts(widget.shop.id!);
        // Fetch orders for this shop
        orderController.fetchSellerOrders(shopId: widget.shop.id!);
      });
    }
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      // When Orders tab is selected, refresh orders
      if (_tabController.index == 1 && widget.shop.id != null) {
        orderController.fetchSellerOrders(shopId: widget.shop.id!);
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: primaryColor.value,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Get.back();
          },
          child: Icon(Icons.arrow_back, color: background.value),
        ),
        title: Text(
          "${widget.shop.shopName ?? 'Shop'} Hub",
          style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: background.value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: background.value,
          labelColor: background.value,
          unselectedLabelColor: background.value.withOpacity(0.6),
          labelStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600),
          tabs: [
            Tab(text: "Products"),
            Tab(text: "Orders"),
            Tab(text: "Analytics"),
          ],
        ),
      ),
      body: TabBarView(controller: _tabController, children: [_buildProductsTab(), _buildOrdersTab(), _buildAnalyticsTab()]),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Get.to(() => AddProduct(shop: widget.shop));
              },
              backgroundColor: primaryColor.value,
              icon: Icon(Icons.add, color: background.value),
              label: Text(
                'Add Product',
                style: TextStyle(color: background.value, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  Widget _buildProductsTab() {
    return Obx(() {
      final isLoading = shopController.isLoadingProducts.value;
      final products = shopController.shopProducts;

      if (isLoading) {
        return Skeletonizer(
          enabled: true,
          child: ListView.builder(padding: EdgeInsets.all(16), itemCount: 3, itemBuilder: (context, index) => _buildProductCard(null, index)),
        );
      }

      if (products.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_outlined, size: 80, color: grey2.value),
              SizedBox(height: 16),
              Text(
                'No Products Yet',
                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
              ),
              SizedBox(height: 8),
              Text(
                'Add your first product to get started',
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
              ),
            ],
          ),
        );
      }

      return ListView.builder(padding: EdgeInsets.all(16), itemCount: products.length, itemBuilder: (context, index) => _buildProductCard(products[index], index));
    });
  }

  Widget _buildProductCard(product, int index) {
    // Debug logging for images
    if (product != null) {
      print('🖼️ Product: ${product.name}');
      print('   Images: ${product.images}');
      print('   Primary Image: ${product.primaryImage}');
    }

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: product != null ? () => _showProductDetail(product) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Product Image
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
                child: product?.images != null && product.images!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          product.images!.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('❌ Image load error: $error');
                            return Icon(Icons.image, size: 40, color: grey2.value);
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                strokeWidth: 2,
                                color: primaryColor.value,
                              ),
                            );
                          },
                        ),
                      )
                    : Icon(Icons.image, size: 40, color: grey2.value),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ?? "Product ${index + 1}",
                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        // Stock Badge
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: product?.inStock == true ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            product?.inStock == true ? 'In Stock (${product?.stock})' : 'Out of Stock',
                            style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: product?.inStock == true ? Colors.green : Colors.red),
                          ),
                        ),
                        if (product?.hasDiscount == true) ...[
                          SizedBox(width: 6),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                            child: Text(
                              '${product?.discountPercentage.toStringAsFixed(0)}% OFF',
                              style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        if (product?.hasDiscount == true) ...[
                          Text(
                            "${product?.currency} ${product?.price?.toStringAsFixed(0)}",
                            style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value, decoration: TextDecoration.lineThrough),
                          ),
                          SizedBox(width: 6),
                        ],
                        Text(
                          "${product?.currency ?? 'PKR'} ${product?.effectivePrice.toStringAsFixed(0) ?? '0'}",
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      if (product?.id != null) {
                        _showEditProduct(product);
                      }
                    },
                    icon: Icon(Icons.edit, color: primaryColor.value, size: 20),
                  ),
                  IconButton(
                    onPressed: () {
                      if (product?.id != null) {
                        _showDeleteConfirmation(product.id!);
                      }
                    },
                    icon: Icon(Icons.delete, color: Colors.red, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProductDetail(product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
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
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Carousel
                      if (product.images != null && product.images!.isNotEmpty)
                        Container(
                          height: 300,
                          child: PageView.builder(
                            itemCount: product.images!.length,
                            itemBuilder: (context, index) {
                              return Container(
                                margin: EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: lightGrey.value),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    product.images![index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Center(child: Icon(Icons.image, size: 80, color: grey2.value)),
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

                      SizedBox(height: 24),

                      // Product Info
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            Text(
                              product.name ?? 'Product',
                              style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                            ),
                            SizedBox(height: 12),

                            // Badges Row
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                // Stock Badge
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: product.inStock ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(product.inStock ? Icons.check_circle : Icons.cancel, size: 16, color: product.inStock ? Colors.green : Colors.red),
                                      SizedBox(width: 6),
                                      Text(
                                        product.inStock ? 'In Stock (${product.stock})' : 'Out of Stock',
                                        style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: product.inStock ? Colors.green : Colors.red),
                                      ),
                                    ],
                                  ),
                                ),

                                // Condition Badge
                                if (product.condition != null)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      product.condition!,
                                      style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                    ),
                                  ),

                                // Featured Badge
                                if (product.isFeatured == true)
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
                                if (product.hasDiscount) ...[
                                  Text(
                                    "${product.currency ?? 'PKR'} ${product.price?.toStringAsFixed(0)}",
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
                                  "${product.currency ?? 'PKR'} ${product.effectivePrice.toStringAsFixed(0)}",
                                  style: TextStyle(fontSize: 28, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                                ),
                                if (product.hasDiscount) ...[
                                  SizedBox(width: 12),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                    child: Text(
                                      '${product.discountPercentage.toStringAsFixed(0)}% OFF',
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
                            if (product.description != null && product.description!.isNotEmpty) ...[
                              Text(
                                'Description',
                                style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                              ),
                              SizedBox(height: 8),
                              Text(
                                product.description!,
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

                            _buildDetailRow('SKU', product.sku ?? 'N/A'),
                            _buildDetailRow('Brand', product.brand ?? 'N/A'),
                            _buildDetailRow('Color', product.color ?? 'N/A'),
                            _buildDetailRow('Size', product.size ?? 'N/A'),
                            _buildDetailRow('Material', product.material ?? 'N/A'),
                            _buildDetailRow('Status', product.status ?? 'N/A'),

                            SizedBox(height: 32),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Get.back();
                                      if (product.id != null) {
                                        _showEditProduct(product);
                                      }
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
                                      if (product.id != null) {
                                        _showDeleteConfirmation(product.id!);
                                      }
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

  void _showEditProduct(product) {
    final nameController = TextEditingController(text: product.name);
    final descriptionController = TextEditingController(text: product.description ?? '');
    final priceController = TextEditingController(text: product.price?.toString() ?? '');
    final discountPriceController = TextEditingController(text: product.discountPrice?.toString() ?? '');
    final stockController = TextEditingController(text: product.stock?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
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
                      'Edit Product',
                      style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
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

                      // Product Name
                      Text(
                        'Product Name',
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          hintText: 'Enter product name',
                          filled: true,
                          fillColor: lightGrey.value,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Enter description',
                          filled: true,
                          fillColor: lightGrey.value,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Price Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Price (PKR)',
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '0.00',
                                    filled: true,
                                    fillColor: lightGrey.value,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Discount Price',
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: discountPriceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '0.00',
                                    filled: true,
                                    fillColor: lightGrey.value,
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      // Stock
                      Text(
                        'Stock Quantity',
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '0',
                          filled: true,
                          fillColor: lightGrey.value,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      SizedBox(height: 32),

                      // Save Button
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: shopController.isLoading.value
                                ? null
                                : () async {
                                    // Validation
                                    if (nameController.text.trim().isEmpty) {
                                      Get.snackbar(
                                        'Validation Error',
                                        'Please enter product name',
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.red.shade400,
                                        colorText: Colors.white,
                                      );
                                      return;
                                    }

                                    final price = double.tryParse(priceController.text.trim());
                                    if (price == null || price <= 0) {
                                      Get.snackbar(
                                        'Validation Error',
                                        'Please enter a valid price',
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.red.shade400,
                                        colorText: Colors.white,
                                      );
                                      return;
                                    }

                                    final stock = int.tryParse(stockController.text.trim());
                                    if (stock == null || stock < 0) {
                                      Get.snackbar(
                                        'Validation Error',
                                        'Please enter a valid stock quantity',
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.red.shade400,
                                        colorText: Colors.white,
                                      );
                                      return;
                                    }

                                    final discountPrice = discountPriceController.text.trim().isNotEmpty ? double.tryParse(discountPriceController.text.trim()) : null;

                                    // Close bottom sheet first
                                    Get.back();

                                    // Call update (will show success/error toast)
                                    await shopController.updateProduct(
                                      productId: product.id!,
                                      name: nameController.text.trim(),
                                      description: descriptionController.text.trim().isNotEmpty ? descriptionController.text.trim() : null,
                                      price: price,
                                      discountPrice: discountPrice,
                                      stock: stock,
                                    );

                                    // Dispose controllers
                                    nameController.dispose();
                                    descriptionController.dispose();
                                    priceController.dispose();
                                    discountPriceController.dispose();
                                    stockController.dispose();
                                  },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: primaryColor.value,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              shopController.isLoading.value ? 'Updating...' : 'Update Product',
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                            ),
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
      ),
    );
  }

  void _showDeleteConfirmation(String productId) {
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
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 24),

            // Warning Icon
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.warning_rounded, color: Colors.red, size: 48),
            ),
            SizedBox(height: 24),

            // Title
            Text(
              'Delete Product',
              style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
            ),
            SizedBox(height: 12),

            // Description
            Text(
              'Are you sure you want to delete this product? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
            ),
            SizedBox(height: 32),

            // Buttons
            Row(
              children: [
                // Cancel Button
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

                // Delete Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      shopController.deleteProduct(productId);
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

  Widget _buildOrdersTab() {
    return Obx(() {
      final isLoading = orderController.isLoading.value;
      final orders = orderController.sellerOrders;

      if (isLoading && orders.isEmpty) {
        return Skeletonizer(
          enabled: true,
          child: ListView.builder(padding: EdgeInsets.all(16), itemCount: 5, itemBuilder: (context, index) => _buildOrderCard(null, index)),
        );
      }

      if (orders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 80, color: grey2.value),
              SizedBox(height: 16),
              Text(
                'No Orders Yet',
                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
              ),
              SizedBox(height: 8),
              Text(
                'Orders will appear here when customers purchase your products',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          if (widget.shop.id != null) {
            await orderController.fetchSellerOrders(shopId: widget.shop.id!);
          }
        },
        child: ListView.builder(padding: EdgeInsets.all(16), itemCount: orders.length, itemBuilder: (context, index) => _buildOrderCard(orders[index], index)),
      );
    });
  }

  Widget _buildOrderCard(OrderModel? order, int index) {
    if (order == null) {
      // Skeleton card
      return Card(
        margin: EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(width: 100, height: 16, color: Colors.grey),
                  Container(width: 60, height: 24, color: Colors.grey),
                ],
              ),
              SizedBox(height: 8),
              Container(width: 150, height: 14, color: Colors.grey),
              SizedBox(height: 4),
              Container(width: 100, height: 16, color: Colors.grey),
            ],
          ),
        ),
      );
    }

    final statusColor = _getStatusColor(order.status);
    final statusText = order.statusDisplayName;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showOrderDetail(order),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.orderNumber ?? "Order #${index + 1}",
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                        if (order.createdAt != null) ...[
                          SizedBox(height: 4),
                          Text(
                            _formatDate(order.createdAt!),
                            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      statusText,
                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: statusColor),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 16, color: grey2.value),
                  SizedBox(width: 6),
                  Text(
                    "${order.itemCount} item${order.itemCount != 1 ? 's' : ''}",
                    style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total",
                    style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
                  ),
                  Text(
                    "${order.currency} ${order.total.toStringAsFixed(2)}",
                    style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                  ),
                ],
              ),
              if (order.status == OrderStatus.pending || order.status == OrderStatus.confirmed || order.status == OrderStatus.processing) ...[
                SizedBox(height: 12),
                Divider(),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showUpdateStatusDialog(order),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          side: BorderSide(color: primaryColor.value),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          'Update Status',
                          style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.purple;
      case OrderStatus.shipped:
        return Colors.indigo;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.refunded:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showOrderDetail(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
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
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
              ),

              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Details',
                            style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                          ),
                          if (order.orderNumber != null)
                            Text(
                              order.orderNumber!,
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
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
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: _getStatusColor(order.status).withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          order.statusDisplayName,
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: _getStatusColor(order.status)),
                        ),
                      ),

                      SizedBox(height: 24),

                      // Order Items
                      Text(
                        'Items (${order.itemCount})',
                        style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                      ),
                      SizedBox(height: 12),
                      ...order.items.map(
                        (item) => Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              if (item.product.images != null && item.product.images!.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item.product.images!.first,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 60,
                                      height: 60,
                                      color: grey2.value.withOpacity(0.2),
                                      child: Icon(Icons.image, color: grey2.value),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(color: grey2.value.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                  child: Icon(Icons.image, color: grey2.value),
                                ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name ?? 'Product',
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Qty: ${item.quantity} × ${item.product.currency ?? 'PKR'} ${item.product.effectivePrice.toStringAsFixed(2)}',
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${item.product.currency ?? 'PKR'} ${item.totalPrice.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 24),
                      Divider(),
                      SizedBox(height: 16),

                      // Order Summary
                      Text(
                        'Order Summary',
                        style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                      ),
                      SizedBox(height: 12),
                      _buildSummaryRow('Subtotal', '${order.currency} ${order.subtotal.toStringAsFixed(2)}'),
                      _buildSummaryRow('Delivery Fee', '${order.currency} ${order.deliveryFee.toStringAsFixed(2)}'),
                      if (order.discount > 0) _buildSummaryRow('Discount', '-${order.currency} ${order.discount.toStringAsFixed(2)}', isDiscount: true),
                      SizedBox(height: 8),
                      Divider(),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                          ),
                          Text(
                            '${order.currency} ${order.total.toStringAsFixed(2)}',
                            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: primaryColor.value),
                          ),
                        ],
                      ),

                      if (order.shippingAddress != null) ...[
                        SizedBox(height: 24),
                        Divider(),
                        SizedBox(height: 16),
                        Text(
                          'Shipping Address',
                          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                        ),
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.shippingAddress!.fullName,
                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              SizedBox(height: 4),
                              Text(
                                order.shippingAddress!.phone,
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                              ),
                              SizedBox(height: 8),
                              Text(
                                order.shippingAddress!.fullAddress,
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (order.notes != null && order.notes!.isNotEmpty) ...[
                        SizedBox(height: 24),
                        Divider(),
                        SizedBox(height: 16),
                        Text(
                          'Notes',
                          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                        ),
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            order.notes!,
                            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                          ),
                        ),
                      ],

                      SizedBox(height: 24),

                      // Update Status Button
                      if (order.status == OrderStatus.pending || order.status == OrderStatus.confirmed || order.status == OrderStatus.processing)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Get.back();
                              _showUpdateStatusDialog(order);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: primaryColor.value,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'Update Order Status',
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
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
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isDiscount = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: isDiscount ? Colors.green : darkGrey.value),
          ),
        ],
      ),
    );
  }

  void _showUpdateStatusDialog(OrderModel order) {
    final statusOptions = [
      if (order.status == OrderStatus.pending) OrderStatus.confirmed,
      if (order.status == OrderStatus.confirmed || order.status == OrderStatus.pending) OrderStatus.processing,
      if (order.status == OrderStatus.processing) OrderStatus.shipped,
      if (order.status == OrderStatus.shipped) OrderStatus.delivered,
    ].whereType<OrderStatus>().toList();

    if (statusOptions.isEmpty) {
      Get.snackbar('Info', 'This order cannot be updated further', snackPosition: SnackPosition.BOTTOM, backgroundColor: grey2.value, colorText: Colors.white);
      return;
    }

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
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: grey2.value.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 20),

            Text(
              'Update Order Status',
              style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
            ),
            SizedBox(height: 8),
            Text(
              'Current: ${order.statusDisplayName}',
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
            ),
            SizedBox(height: 24),

            ...statusOptions.map(
              (status) => Container(
                margin: EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () async {
                    Get.back();
                    final success = await orderController.updateOrderStatus(order.id!, status);
                    if (success && widget.shop.id != null) {
                      await orderController.fetchSellerOrders(shopId: widget.shop.id!);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: primaryColor.value,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Mark as ${status.name[0].toUpperCase()}${status.name.substring(1)}',
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 12),
            OutlinedButton(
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
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Stats Cards
          Row(
            children: [
              Expanded(child: _buildStatCard("Total Sales", "\$12,450", Icons.trending_up, Colors.green)),
              SizedBox(width: 16),
              Expanded(child: _buildStatCard("Orders", "124", Icons.shopping_bag, Colors.blue)),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard("Products", "45", Icons.inventory, Colors.orange)),
              SizedBox(width: 16),
              Expanded(child: _buildStatCard("Reviews", "4.8", Icons.star, Colors.amber)),
            ],
          ),
          SizedBox(height: 24),
          // Chart placeholder
          Container(
            height: 200,
            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 60, color: grey2.value),
                  SizedBox(height: 12),
                  Text(
                    "Sales Chart",
                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey2.value),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          // Top Products
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: background.value,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: lightGrey.value),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Top Products",
                  style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
                SizedBox(height: 16),
                ...List.generate(
                  3,
                  (index) => Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Product ${index + 1}",
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                        ),
                        Text(
                          "${(3 - index) * 50} sales",
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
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
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lightGrey.value),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
          ),
        ],
      ),
    );
  }
}
