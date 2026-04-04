import 'dart:io';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Models/Shop/shop_model.dart';
import '../../Models/Shop/village_model.dart';
import '../../Models/Category/category_model.dart';
import '../../Models/Product/product_model.dart';
import '../../Services/Api/shop_api_service.dart';
import '../../Services/Api/product_api_service.dart';
import '../../Services/uploadMediaService.dart';
import '../../View/Screens/ShopDetail/shopDetail.dart';

/// ShopController - Manages shop operations
class ShopController extends GetxController {
  final ShopApiService _shopApiService = ShopApiService();
  final ProductApiService _productApiService = ProductApiService();

  // Observable state variables
  final isLoading = false.obs;
  final isCreatingShop = false.obs;
  final hasShop = false.obs;
  final isCheckingShop = false.obs;
  final isLoadingProducts = false.obs;
  final isLoadingFeaturedProducts = false.obs;

  // Text Controllers
  final shopNameController = TextEditingController();
  final descriptionController = TextEditingController();

  // Selected values
  final Rx<VillageModel?> selectedVillage = Rx<VillageModel?>(null);
  final Rx<CategoryModel?> selectedCategory = Rx<CategoryModel?>(null);
  final Rx<File?> profileImageFile = Rx<File?>(null);
  final Rx<File?> coverImageFile = Rx<File?>(null);

  // Lists
  final RxList<VillageModel> villages = <VillageModel>[].obs;
  final RxList<VillageModel> filteredVillages = <VillageModel>[].obs;
  final RxList<CategoryModel> shopCategories = <CategoryModel>[].obs;
  final RxList<CategoryModel> filteredShopCategories = <CategoryModel>[].obs;
  final RxList<ShopModel> myShops = <ShopModel>[].obs;
  final RxList<ShopModel> allShops = <ShopModel>[].obs;
  final RxList<ShopModel> followedShops = <ShopModel>[].obs;
  final RxBool isLoadingFollowedShops = false.obs;
  final RxList<ProductModel> shopProducts = <ProductModel>[].obs;
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;

  // Error messages
  final shopNameError = ''.obs;
  final villageError = ''.obs;
  final categoryError = ''.obs;

  // Search controllers
  final villageSearchController = TextEditingController();
  final categorySearchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Check if user has a shop
    checkUserHasShop();

    // Load initial data
    fetchVillages();
    fetchShopCategories();

    // Setup search listeners
    villageSearchController.addListener(_onVillageSearchChanged);
    categorySearchController.addListener(_onCategorySearchChanged);
  }

  @override
  void onClose() {
    shopNameController.dispose();
    descriptionController.dispose();
    villageSearchController.dispose();
    categorySearchController.dispose();
    super.onClose();
  }

  /// Clear all errors
  void clearErrors() {
    shopNameError.value = '';
    villageError.value = '';
    categoryError.value = '';
  }

  /// Clear all fields
  void clearFields() {
    shopNameController.clear();
    descriptionController.clear();
    selectedVillage.value = null;
    selectedCategory.value = null;
    profileImageFile.value = null;
    coverImageFile.value = null;
    villageSearchController.clear();
    categorySearchController.clear();
    clearErrors();
  }

  /// Fetch villages from API
  Future<void> fetchVillages({String? search}) async {
    try {
      isLoading.value = true;
      final fetchedVillages = await _shopApiService.getVillages(status: 'active', search: search);
      villages.value = fetchedVillages;
      filteredVillages.value = fetchedVillages;
      print('✅ Fetched ${fetchedVillages.length} villages');
    } catch (e) {
      print('Error fetching villages: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch shop categories from API
  Future<void> fetchShopCategories({String? search}) async {
    try {
      isLoading.value = true;
      final fetchedCategories = await _shopApiService.getShopCategories(search: search);
      shopCategories.value = fetchedCategories;
      filteredShopCategories.value = fetchedCategories;
      print('✅ Fetched ${fetchedCategories.length} shop categories');
    } catch (e) {
      print('Error fetching shop categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Handle village search
  void _onVillageSearchChanged() {
    final query = villageSearchController.text.toLowerCase();
    if (query.isEmpty) {
      filteredVillages.value = villages;
    } else {
      filteredVillages.value = villages.where((village) => village.name?.toLowerCase().contains(query) ?? false).toList();
    }
  }

  /// Handle category search
  void _onCategorySearchChanged() {
    final query = categorySearchController.text.toLowerCase();
    if (query.isEmpty) {
      filteredShopCategories.value = shopCategories;
    } else {
      filteredShopCategories.value = shopCategories.where((category) => category.name?.toLowerCase().contains(query) ?? false).toList();
    }
  }

  /// Select village
  void selectVillage(VillageModel village) {
    print('📍 Village selected: ${village.toString()}');
    selectedVillage.value = village;
    villageError.value = '';
    Get.key.currentState?.maybePop(); // Close bottom sheet
  }

  /// Select category
  void selectCategory(CategoryModel category) {
    print('📁 Category selected: id=${category.id}, name=${category.name}');
    selectedCategory.value = category;
    categoryError.value = '';
    Get.key.currentState?.maybePop(); // Close bottom sheet
  }

  /// Set profile image (called from ImagePickerActionSheet)
  void setProfileImage(File file) {
    profileImageFile.value = file;
    print('✅ Profile image selected: ${file.path}');
  }

  /// Set cover image (called from ImagePickerActionSheet)
  void setCoverImage(File file) {
    coverImageFile.value = file;
    print('✅ Cover image selected: ${file.path}');
  }

  /// Validate form
  bool _validateForm() {
    clearErrors();
    bool isValid = true;

    // Validate shop name
    if (shopNameController.text.trim().isEmpty) {
      shopNameError.value = 'Please enter shop name';
      isValid = false;
    }

    // Validate village
    if (selectedVillage.value == null) {
      villageError.value = 'Please select a village';
      isValid = false;
    } else if (selectedVillage.value!.id == null || selectedVillage.value!.id!.isEmpty) {
      villageError.value = 'Selected village has no ID. Please select again.';
      isValid = false;
      print('⚠️ Village selected but ID is null: ${selectedVillage.value}');
    }

    // Validate category
    if (selectedCategory.value == null) {
      categoryError.value = 'Please select a category';
      isValid = false;
    } else if (selectedCategory.value!.id == null || selectedCategory.value!.id!.isEmpty) {
      categoryError.value = 'Selected category has no ID. Please select again.';
      isValid = false;
      print('⚠️ Category selected but ID is null: ${selectedCategory.value}');
    }

    return isValid;
  }

  /// Create shop
  Future<void> createShop(BuildContext context) async {
    // Validate form
    if (!_validateForm()) {
      return;
    }

    try {
      isCreatingShop.value = true;

      // Upload images if selected
      String? profileImageUrl;
      String? coverImageUrl;

      if (profileImageFile.value != null) {
        print('📤 Uploading profile image...');
        profileImageUrl = await UploadMediaService().callUploadMedia(
          context,
          'images', // folder name
          profileImageFile.value!,
        );
        print('✅ Profile image uploaded: $profileImageUrl');
      }

      if (coverImageFile.value != null) {
        print('📤 Uploading cover image...');
        coverImageUrl = await UploadMediaService().callUploadMedia(
          context,
          'images', // folder name
          coverImageFile.value!,
        );
        print('✅ Cover image uploaded: $coverImageUrl');
      }

      // Call create shop API
      print('🏪 Creating shop with:');
      print('  - Shop Name: ${shopNameController.text.trim()}');
      print('  - Village ID: ${selectedVillage.value?.id}');
      print('  - Category ID: ${selectedCategory.value?.id}');
      print('  - Profile Image: $profileImageUrl');
      print('  - Cover Image: $coverImageUrl');

      final result = await _shopApiService.createShop(
        shopName: shopNameController.text.trim(),
        villageId: selectedVillage.value!.id ?? '',
        categoryId: selectedCategory.value!.id ?? '',
        profileImage: profileImageUrl,
        coverImage: coverImageUrl,
        description: descriptionController.text.trim(),
      );

      if (result == "OK") {
        // Show success message
        controllerToast(
          'Success',
          'Shop created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );

        // Clear fields
        clearFields();

        // Update shop status
        await checkUserHasShop();

        // Navigate back
        await Future.delayed(const Duration(milliseconds: 500));
        Get.key.currentState?.maybePop();
      }
    } catch (e) {
      print('Error creating shop: $e');
      controllerToast(
        'Error',
        'Failed to create shop. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      isCreatingShop.value = false;
    }
  }

  /// Check if user has a shop
  Future<void> checkUserHasShop() async {
    try {
      isCheckingShop.value = true;
      final shops = await _shopApiService.getMyShops();
      myShops.value = shops;
      hasShop.value = shops.isNotEmpty;

      if (shops.isEmpty) {
        print('ℹ️ User has no shops yet');
      } else {
        print('✅ User has ${shops.length} shop(s)');
      }
    } catch (e) {
      print('⚠️ Error checking user shops: $e');
      hasShop.value = false;
      myShops.value = [];
    } finally {
      isCheckingShop.value = false;
    }
  }

  /// Fetch user's shops
  Future<void> fetchMyShops() async {
    try {
      isLoading.value = true;
      final shops = await _shopApiService.getMyShops();
      myShops.value = shops;
      hasShop.value = shops.isNotEmpty;

      if (shops.isEmpty) {
        print('ℹ️ User has no shops yet');
      } else {
        print('✅ Fetched ${shops.length} shops');
      }
    } catch (e) {
      print('⚠️ Error fetching my shops: $e');
      myShops.value = [];
      hasShop.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch all active shops, then sync isFollowing flags
  Future<void> fetchAllShops() async {
    try {
      isLoading.value = true;
      final shops = await _shopApiService.getAllShops();
      allShops.value = shops;

      if (shops.isEmpty) {
        print('ℹ️ No shops available');
      } else {
        print('✅ Fetched ${shops.length} shops');
        // Sync follow status in the background so the heart state is correct
        fetchFollowedShops();
      }
    } catch (e) {
      print('⚠️ Error fetching all shops: $e');
      allShops.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Navigate to user's shop (first shop if multiple)
  void openMyShop() {
    if (myShops.isNotEmpty) {
      final shop = myShops.first;
      print('🏪 Opening shop: ${shop.shopName}');
      // Navigate to shop detail screen
      Get.to(() => ShopDetail(shop: shop, isOwner: true));
    }
  }

  /// Update shop
  Future<void> updateShop({required BuildContext context, required String shopId, String? shopName, String? description, File? profileImageFile, File? coverImageFile}) async {
    try {
      isCreatingShop.value = true;

      // Upload images if new ones are selected
      String? profileImageUrl;
      String? coverImageUrl;

      if (profileImageFile != null) {
        print('📤 Uploading profile image...');
        profileImageUrl = await UploadMediaService().callUploadMedia(context, 'images', profileImageFile);
        print('✅ Profile image uploaded: $profileImageUrl');
      }

      if (coverImageFile != null) {
        print('📤 Uploading cover image...');
        coverImageUrl = await UploadMediaService().callUploadMedia(context, 'images', coverImageFile);
        print('✅ Cover image uploaded: $coverImageUrl');
      }

      // Call update shop API
      print('🏪 Updating shop with:');
      print('  - Shop ID: $shopId');
      print('  - Shop Name: $shopName');
      print('  - Description: $description');
      print('  - Profile Image: $profileImageUrl');
      print('  - Cover Image: $coverImageUrl');

      final result = await _shopApiService.updateShop(shopId: shopId, shopName: shopName, description: description, profileImage: profileImageUrl, coverImage: coverImageUrl);

      if (result == "OK") {
        // Show success message
        controllerToast(
          'Success',
          'Shop updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );

        // Refresh shop list
        await fetchMyShops();

        // Navigate back
        await Future.delayed(const Duration(milliseconds: 500));
        Get.key.currentState?.maybePop();
      }
    } catch (e) {
      print('Error updating shop: $e');
      controllerToast(
        'Error',
        'Failed to update shop. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      isCreatingShop.value = false;
    }
  }

  // ── Pagination state for shop products ──────────────────────────────────────
  static const int _shopProductsPageSize = 20;
  final RxBool isLoadingMoreShopProducts = false.obs;
  final RxBool hasMoreShopProducts = true.obs;
  int _shopProductsOffset = 0;
  int _shopProductsTotal = 0;
  String _lastShopId = '';

  /// Fetch products for a specific shop (first page)
  Future<void> fetchShopProducts(String shopId) async {
    try {
      isLoadingProducts.value = true;
      _lastShopId = shopId;
      _shopProductsOffset = 0;
      hasMoreShopProducts.value = true;

      final result = await _productApiService.getShopProducts(shopId, limit: _shopProductsPageSize, offset: 0);
      shopProducts.value = result.products;
      _shopProductsTotal = result.total;
      _shopProductsOffset = result.products.length;
      hasMoreShopProducts.value = _shopProductsOffset < _shopProductsTotal;
    } catch (e) {
      print('Error fetching shop products: $e');
      shopProducts.value = [];
    } finally {
      isLoadingProducts.value = false;
    }
  }

  /// Load next page of shop products
  Future<void> loadMoreShopProducts() async {
    if (isLoadingMoreShopProducts.value || !hasMoreShopProducts.value || _lastShopId.isEmpty) return;
    try {
      isLoadingMoreShopProducts.value = true;
      final result = await _productApiService.getShopProducts(_lastShopId, limit: _shopProductsPageSize, offset: _shopProductsOffset);
      shopProducts.addAll(result.products);
      _shopProductsOffset += result.products.length;
      hasMoreShopProducts.value = _shopProductsOffset < _shopProductsTotal;
    } catch (e) {
      print('Error loading more shop products: $e');
    } finally {
      isLoadingMoreShopProducts.value = false;
    }
  }

  /// Toggle follow/unfollow shop
  Future<bool> toggleFollowShop(String shopId) async {
    try {
      print('🔄 Toggling follow for shop: $shopId');

      final result = await _shopApiService.toggleFollowShop(shopId);

      if (result != null) {
        // Get isFollowing from result (at top level)
        final isFollowing = result['isFollowing'] ?? false;

        // Get shop data - may be in result['shop'] or result itself
        Map<String, dynamic>? shopData;
        if (result['shop'] != null) {
          shopData = result['shop'] is Map<String, dynamic> ? Map<String, dynamic>.from(result['shop'] as Map<String, dynamic>) : null;
        } else {
          shopData = Map<String, dynamic>.from(result);
        }

        if (shopData != null) {
          // Ensure isFollowing is in the shop data before parsing
          shopData['isFollowing'] = isFollowing;

          print('📦 Shop data before parsing: ${shopData.keys.toList()}');
          print('📦 isFollowing value: $isFollowing');

          final updatedShop = ShopModel.fromJson(shopData);

          // Double-check isFollowing is set
          updatedShop.isFollowing = isFollowing;

          print('✅ Parsed shop isFollowing: ${updatedShop.isFollowing}');

          // Update shop in allShops list
          final index = allShops.indexWhere((s) => s.id == shopId);
          if (index != -1) {
            allShops[index] = updatedShop;
            print('✅ Updated shop in allShops list at index $index');
          } else {
            // Shop not in allShops, add it if needed
            print('⚠️ Shop not found in allShops, adding it');
            allShops.add(updatedShop);
          }

          // Update shop in myShops list if it exists there
          final myShopIndex = myShops.indexWhere((s) => s.id == shopId);
          if (myShopIndex != -1) {
            myShops[myShopIndex] = updatedShop;
            print('✅ Updated shop in myShops list at index $myShopIndex');
          }

          // Sync followedShops list
          if (isFollowing) {
            if (!followedShops.any((s) => s.id == shopId)) {
              followedShops.add(updatedShop);
            }
          } else {
            followedShops.removeWhere((s) => s.id == shopId);
          }

          // Force update by reassigning the list (triggers Obx)
          allShops.refresh();
          myShops.refresh();
          followedShops.refresh();

          print('✅ Shop follow toggled: isFollowing=$isFollowing');
          return true;
        }
      }

      return false;
    } catch (e) {
      print('❌ Error toggling follow shop: $e');
      controllerToast(
        'Error',
        'Failed to follow/unfollow shop. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return false;
    }
  }

  /// Get shop by ID (with updated follow status)
  Future<ShopModel?> getShopById(String shopId) async {
    try {
      // Get current user ID for follow status
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id;

      final shop = await _shopApiService.getShopById(shopId, userId: userId);
      if (shop != null) {
        // Update shop in allShops list if it exists
        final index = allShops.indexWhere((s) => s.id == shopId);
        if (index != -1) {
          allShops[index] = shop;
        } else {
          allShops.add(shop);
        }

        // Update shop in myShops list if it exists
        final myShopIndex = myShops.indexWhere((s) => s.id == shopId);
        if (myShopIndex != -1) {
          myShops[myShopIndex] = shop;
        }
      }
      return shop;
    } catch (e) {
      print('❌ Error fetching shop by ID: $e');
      return null;
    }
  }

  /// Fetch all shops the current user is following
  Future<void> fetchFollowedShops() async {
    try {
      isLoadingFollowedShops.value = true;
      print('🔔 Fetching followed shops...');

      final shops = await _shopApiService.getFollowedShops();
      followedShops.value = shops;

      // Sync isFollowing flag on every entry in allShops
      final followedIds = shops.map((s) => s.id).toSet();
      for (int i = 0; i < allShops.length; i++) {
        final shop = allShops[i];
        final shouldFollow = followedIds.contains(shop.id);
        if (shop.isFollowing != shouldFollow) {
          shop.isFollowing = shouldFollow;
        }
      }
      allShops.refresh();

      print('✅ Followed shops: ${shops.length}');
    } catch (e) {
      print('❌ Error fetching followed shops: $e');
    } finally {
      isLoadingFollowedShops.value = false;
    }
  }

  /// Check if a shop is followed by the current user
  bool isShopFollowed(String shopId) {
    return followedShops.any((s) => s.id == shopId);
  }

  /// Get shop followers (shop owner only)
  final RxList<Map<String, dynamic>> shopFollowers = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingFollowers = false.obs;

  Future<void> fetchShopFollowers(String shopId) async {
    try {
      isLoadingFollowers.value = true;
      print('👥 Fetching followers for shop: $shopId');

      final result = await _shopApiService.getShopFollowers(shopId);

      if (result != null && result['followers'] != null) {
        final followers = result['followers'] as List;
        shopFollowers.value = followers.map((f) => f is Map<String, dynamic> ? f : {'id': f.toString()}).toList();
        print('✅ Loaded ${shopFollowers.length} followers');
      } else {
        shopFollowers.value = [];
        print('ℹ️ No followers found');
      }
    } catch (e) {
      print('❌ Error fetching shop followers: $e');
      shopFollowers.value = [];
      controllerToast(
        'Error',
        'Failed to load followers. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      isLoadingFollowers.value = false;
    }
  }

  /// Delete a product
  Future<void> deleteProduct(String productId) async {
    try {
      isLoading.value = true;
      print('🗑️ Deleting product: $productId');

      final success = await _productApiService.deleteProduct(productId);

      if (success) {
        // Remove from local list
        shopProducts.removeWhere((product) => product.id == productId);

        controllerToast(
          'Success',
          'Product deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      } else {
        controllerToast(
          'Error',
          'Failed to delete product',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      print('Error deleting product: $e');
      controllerToast(
        'Error',
        'Failed to delete product',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Create a new product
  Future<bool> createProduct({
    required BuildContext context,
    required String shopId,
    required String shopCategoryId,
    required String productCategoryId,
    required String name,
    required double price,
    required int stock,
    required List<File> imageFiles,
    String? subCategoryId,
    String? description,
    String? video,
    double? discountPrice,
    String? currency,
    String? sku,
    String? unit,
    String? status,
    List<String>? tags,
    bool? isFeatured,
    double? weight,
    Map<String, dynamic>? dimensions,
    String? warranty,
    String? brand,
    String? model,
    String? color,
    String? size,
    String? material,
    String? condition,
  }) async {
    try {
      isLoading.value = true;
      print('📦 Creating product: $name for shop: $shopId');

      // Upload images (REQUIRED)
      print('📸 Uploading ${imageFiles.length} product images...');
      List<String> imageUrls = [];

      for (var imageFile in imageFiles) {
        try {
          final uploadResult = await UploadMediaService().callUploadMedia(
            context,
            'products', // folder name
            imageFile,
          );

          imageUrls.add(uploadResult);
          print('✅ Image uploaded: $uploadResult');
        } catch (e) {
          print('⚠️ Failed to upload image: $e');
        }
      }

      if (imageUrls.isEmpty) {
        print('❌ No images were uploaded successfully');
        controllerToast(
          'Error',
          'Failed to upload product images. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        isLoading.value = false;
        return false;
      }

      // Create product via API
      final success = await _productApiService.createProduct(
        shopId: shopId,
        shopCategoryId: shopCategoryId,
        productCategoryId: productCategoryId,
        name: name,
        images: imageUrls,
        price: price,
        stock: stock,
        subCategoryId: subCategoryId,
        description: description,
        video: video,
        discountPrice: discountPrice,
        currency: currency,
        sku: sku,
        unit: unit,
        status: status,
        tags: tags,
        isFeatured: isFeatured,
        weight: weight,
        dimensions: dimensions,
        warranty: warranty,
        brand: brand,
        model: model,
        color: color,
        size: size,
        material: material,
        condition: condition,
      );

      if (success) {
        print('✅ Product created successfully');

        // Refresh shop products
        if (shopId.isNotEmpty) {
          fetchShopProducts(shopId);
        }

        isLoading.value = false;
        return true;
      } else {
        print('❌ Product creation failed');
        controllerToast(
          'Error',
          'Failed to create product. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print('❌ Create Product Exception: $e');
      controllerToast(
        'Error',
        'An error occurred while creating the product',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      isLoading.value = false;
      return false;
    }
  }

  /// Update a product — returns true on success, false on failure
  Future<bool> updateProduct({
    required String productId,
    String? name,
    String? description,
    List<String>? images,
    double? price,
    double? discountPrice,
    int? stock,
    String? status,
    bool? isFeatured,
  }) async {
    try {
      isLoading.value = true;
      print('📝 Updating product: $productId');

      final success = await _productApiService.updateProduct(
        productId: productId,
        name: name,
        description: description,
        images: images,
        price: price,
        discountPrice: discountPrice,
        stock: stock,
        status: status,
        isFeatured: isFeatured,
      );

      if (success) {
        print('✅ Product updated successfully');

        // Update local product in list
        final index = shopProducts.indexWhere((p) => p.id == productId);
        if (index != -1) {
          final updatedProduct = await _productApiService.getProductById(productId);
          if (updatedProduct != null) {
            shopProducts[index] = updatedProduct;
          }
        }

        return true;
      } else {
        print('❌ Product update failed');
        controllerToast(
          'Error',
          'Failed to update product. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        return false;
      }
    } catch (e) {
      print('❌ Update Product Exception: $e');
      controllerToast(
        'Error',
        'An error occurred while updating the product',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── Pagination state for featured products ──────────────────────────────────
  static const int _featuredPageSize = 10;
  final RxBool isLoadingMoreFeatured = false.obs;
  final RxBool hasMoreFeatured = true.obs;
  int _featuredOffset = 0;

  /// Fetch featured products for home page (first page)
  Future<void> fetchFeaturedProducts({int limit = _featuredPageSize}) async {
    try {
      isLoadingFeaturedProducts.value = true;
      _featuredOffset = 0;
      hasMoreFeatured.value = true;

      final result = await _productApiService.getFeaturedProducts(limit: limit, offset: 0);
      featuredProducts.value = result.products;
      _featuredOffset = result.products.length;
      hasMoreFeatured.value = _featuredOffset < result.total;
    } catch (e) {
      print('❌ Error fetching featured products: $e');
      featuredProducts.value = [];
    } finally {
      isLoadingFeaturedProducts.value = false;
    }
  }

  /// Load next page of featured products
  Future<void> loadMoreFeaturedProducts() async {
    if (isLoadingMoreFeatured.value || !hasMoreFeatured.value) return;
    try {
      isLoadingMoreFeatured.value = true;
      final result = await _productApiService.getFeaturedProducts(limit: _featuredPageSize, offset: _featuredOffset);
      featuredProducts.addAll(result.products);
      _featuredOffset += result.products.length;
      hasMoreFeatured.value = _featuredOffset < result.total;
    } catch (e) {
      print('❌ Error loading more featured products: $e');
    } finally {
      isLoadingMoreFeatured.value = false;
    }
  }
}
