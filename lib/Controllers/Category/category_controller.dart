import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Models/Category/category_model.dart';
import '../../Services/Api/category_api_service.dart';

/// CategoryController - Manages category operations
class CategoryController extends GetxController {
  final CategoryApiService _categoryApiService = CategoryApiService();

  // Observable state variables
  final isLoading = false.obs;
  final selectedCategoryType = 'SHOP_CATEGORY'.obs;

  // Text Controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final iconController = TextEditingController();
  final sortOrderController = TextEditingController();

  // Selected parent categories
  final Rx<CategoryModel?> selectedShopCategory = Rx<CategoryModel?>(null);
  final Rx<CategoryModel?> selectedProductCategory = Rx<CategoryModel?>(null);

  // Lists
  final RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  final RxList<CategoryModel> shopCategories = <CategoryModel>[].obs;
  final RxList<CategoryModel> productCategories = <CategoryModel>[].obs;
  final RxList<CategoryModel> subCategories = <CategoryModel>[].obs;

  // Error messages
  final nameError = ''.obs;
  final shopCategoryError = ''.obs;
  final productCategoryError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Load categories on init
    fetchAllCategories();
    fetchShopCategories();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    iconController.dispose();
    sortOrderController.dispose();
    super.onClose();
  }

  /// Clear all errors
  void clearErrors() {
    nameError.value = '';
    shopCategoryError.value = '';
    productCategoryError.value = '';
  }

  /// Clear all fields
  void clearFields() {
    nameController.clear();
    descriptionController.clear();
    iconController.clear();
    sortOrderController.text = '0';
    selectedShopCategory.value = null;
    selectedProductCategory.value = null;
    clearErrors();
  }

  /// Create a new category
  Future<void> createCategory() async {
    // Clear previous errors
    clearErrors();

    // Validate name
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Please enter category name';
      return;
    }

    // Validate based on category type
    if (selectedCategoryType.value == 'PRODUCT_CATEGORY') {
      if (selectedShopCategory.value == null) {
        shopCategoryError.value = 'Please select a shop category';
        return;
      }
    } else if (selectedCategoryType.value == 'SUBCATEGORY') {
      if (selectedShopCategory.value == null) {
        shopCategoryError.value = 'Please select a shop category';
        return;
      }
      if (selectedProductCategory.value == null) {
        productCategoryError.value = 'Please select a product category';
        return;
      }
    }

    // Show loading
    isLoading.value = true;

    // Call create category API
    final result = await _categoryApiService.createCategory(
      name: nameController.text.trim(),
      type: selectedCategoryType.value,
      shopCategoryId: selectedShopCategory.value?.id,
      productCategoryId: selectedProductCategory.value?.id,
      description: descriptionController.text.trim(),
      icon: iconController.text.trim(),
      sortOrder: int.tryParse(sortOrderController.text) ?? 0,
    );

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'Category created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );

      // Clear fields
      clearFields();

      // Refresh categories
      fetchAllCategories();
      fetchShopCategories();

      // Navigate back
      await Future.delayed(const Duration(milliseconds: 500));
      Get.key.currentState?.maybePop();
    }
  }

  /// Fetch all categories
  Future<void> fetchAllCategories() async {
    try {
      final categories = await _categoryApiService.getAllCategories();
      allCategories.value = categories;
      print('✅ Fetched ${categories.length} categories');
    } catch (e) {
      print('Error fetching categories: $e');
    }
  }

  /// Fetch shop categories
  Future<void> fetchShopCategories() async {
    try {
      final categories = await _categoryApiService.getCategoriesByType('SHOP_CATEGORY');
      shopCategories.value = categories;
      print('✅ Fetched ${categories.length} shop categories');
    } catch (e) {
      print('Error fetching shop categories: $e');
    }
  }

  /// Fetch product categories for selected shop category
  Future<void> fetchProductCategories(String shopCategoryId) async {
    try {
      final categories = await _categoryApiService.getAllCategories(
        type: 'PRODUCT_CATEGORY',
        shopCategoryId: shopCategoryId,
      );
      productCategories.value = categories;
      print('✅ Fetched ${categories.length} product categories');
    } catch (e) {
      print('Error fetching product categories: $e');
    }
  }

  /// Handle category type change
  void onCategoryTypeChanged(String? type) {
    if (type != null) {
      selectedCategoryType.value = type;
      // Reset selected parent categories when type changes
      selectedShopCategory.value = null;
      selectedProductCategory.value = null;
      productCategories.clear();
      clearErrors();
    }
  }

  /// Handle shop category selection
  void onShopCategorySelected(CategoryModel? category) {
    selectedShopCategory.value = category;
    shopCategoryError.value = '';
    
    // If SUBCATEGORY, fetch product categories for the selected shop category
    if (selectedCategoryType.value == 'SUBCATEGORY' && category != null) {
      selectedProductCategory.value = null;
      fetchProductCategories(category.id!);
    }
  }

  /// Handle product category selection
  void onProductCategorySelected(CategoryModel? category) {
    selectedProductCategory.value = category;
    productCategoryError.value = '';
  }
}











