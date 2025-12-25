import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Models/Category/category_model.dart';
import '../../../Services/Api/category_api_service.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../../Widgets/imagePickerActionSheet.dart';

class AddProduct extends StatefulWidget {
  final ShopModel shop;

  const AddProduct({super.key, required this.shop});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  final shopController = Get.find<ShopController>();
  final categoryApiService = CategoryApiService();

  // Text Controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final discountPriceController = TextEditingController();
  final stockController = TextEditingController();
  final skuController = TextEditingController();
  final brandController = TextEditingController();
  final colorController = TextEditingController();
  final sizeController = TextEditingController();
  final materialController = TextEditingController();

  // Image files
  final List<File> productImages = [];

  // Categories
  List<CategoryModel> shopCategories = [];
  List<CategoryModel> productCategories = [];
  CategoryModel? selectedShopCategory;
  CategoryModel? selectedProductCategory;
  
  bool isLoadingCategories = true;

  // Dropdown values
  String? selectedCondition = 'NEW';
  String? selectedStatus = 'ACTIVE';
  bool isFeatured = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      isLoadingCategories = true;
    });

    try {
      // Fetch shop categories only
      final shopCats = await categoryApiService.getCategoriesByType('SHOP_CATEGORY');

      setState(() {
        shopCategories = shopCats;
        
        // Pre-select the shop's category if available
        if (widget.shop.categoryId != null && shopCategories.isNotEmpty) {
          selectedShopCategory = shopCategories.firstWhereOrNull((cat) => cat.id == widget.shop.categoryId);
          
          // Load product categories for pre-selected shop category
          if (selectedShopCategory != null) {
            _loadProductCategories(selectedShopCategory!.id!);
          }
        }
        
        isLoadingCategories = false;
      });

      print('✅ Loaded ${shopCategories.length} shop categories');
    } catch (e) {
      print('❌ Error loading categories: $e');
      setState(() {
        isLoadingCategories = false;
      });
    }
  }

  Future<void> _loadProductCategories(String shopCategoryId) async {
    try {
      print('📦 Loading product categories for shop category: $shopCategoryId');
      
      // Fetch product categories for the selected shop category
      final prodCats = await categoryApiService.getAllCategories(
        type: 'PRODUCT_CATEGORY',
        shopCategoryId: shopCategoryId,
      );

      setState(() {
        productCategories = prodCats;
        selectedProductCategory = null; // Reset selection when shop category changes
      });

      print('✅ Loaded ${productCategories.length} product categories');
    } catch (e) {
      print('❌ Error loading product categories: $e');
      setState(() {
        productCategories = [];
        selectedProductCategory = null;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    discountPriceController.dispose();
    stockController.dispose();
    skuController.dispose();
    brandController.dispose();
    colorController.dispose();
    sizeController.dispose();
    materialController.dispose();
    super.dispose();
  }

  void _pickImage() {
    if (productImages.length >= 5) {
      Get.snackbar('Limit Reached', 'You can only add up to 5 images', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange.shade400, colorText: Colors.white);
      return;
    }

    ImagePickerActionSheet(
      onCompletion: (value) {
        if (value != null) {
          setState(() {
            if (value is File) {
              productImages.add(value);
            } else if (value is XFile) {
              productImages.add(File(value.path));
            }
          });
        }
      },
    ).showImagePickerActionSheet(context);
  }

  void _removeImage(int index) {
    setState(() {
      productImages.removeAt(index);
    });
  }

  Future<void> _saveProduct() async {
    // Validation
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Please enter product name', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (selectedShopCategory == null) {
      Get.snackbar('Validation Error', 'Please select shop category', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (selectedProductCategory == null) {
      Get.snackbar('Validation Error', 'Please select product category', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (productImages.isEmpty) {
      Get.snackbar('Validation Error', 'Please add at least one product image', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (priceController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Please enter product price', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    final price = double.tryParse(priceController.text.trim());
    if (price == null || price <= 0) {
      Get.snackbar('Validation Error', 'Please enter a valid price', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (stockController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Please enter stock quantity', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    final stock = int.tryParse(stockController.text.trim());
    if (stock == null || stock < 0) {
      Get.snackbar('Validation Error', 'Please enter a valid stock quantity', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Parse optional fields
    final discountPrice = discountPriceController.text.trim().isNotEmpty ? double.tryParse(discountPriceController.text.trim()) : null;

    // Call create product
    final success = await shopController.createProduct(
      context: context,
      shopId: widget.shop.id!,
      shopCategoryId: selectedShopCategory!.id!,
      productCategoryId: selectedProductCategory!.id!,
      name: nameController.text.trim(),
      price: price,
      stock: stock,
      description: descriptionController.text.trim().isNotEmpty ? descriptionController.text.trim() : null,
      discountPrice: discountPrice,
      sku: skuController.text.trim().isNotEmpty ? skuController.text.trim() : null,
      brand: brandController.text.trim().isNotEmpty ? brandController.text.trim() : null,
      color: colorController.text.trim().isNotEmpty ? colorController.text.trim() : null,
      size: sizeController.text.trim().isNotEmpty ? sizeController.text.trim() : null,
      material: materialController.text.trim().isNotEmpty ? materialController.text.trim() : null,
      condition: selectedCondition,
      status: selectedStatus,
      isFeatured: isFeatured,
      imageFiles: productImages,
    );

    // If product created successfully, navigate back and show success toast
    if (success) {
      Get.back(); // Navigate back one screen
      Get.snackbar(
        'Success',
        'Product created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
        icon: Icon(Icons.check_circle, color: Colors.white),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: darkGrey.value),
                    ),
                  ),
                  Text(
                    "Add New Product",
                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  SizedBox(width: 40),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: isLoadingCategories
                  ? Center(child: CircularProgressIndicator(color: primaryColor.value))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 16),

                          // Product Images Section
                          Row(
                            children: [
                              Text(
                                "Product Images *",
                                style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                child: Text(
                                  "${productImages.length}/5",
                                  style: TextStyle(color: primaryColor.value, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'sfpro'),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),

                          // Image Grid
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              // Existing images
                              ...productImages.asMap().entries.map((entry) {
                                final index = entry.key;
                                final image = entry.value;
                                return Stack(
                                  children: [
                                    Container(
                                      height: 100,
                                      width: 100,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value, image: DecorationImage(image: FileImage(image), fit: BoxFit.cover)),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: InkWell(
                                        onTap: () => _removeImage(index),
                                        child: Container(
                                          height: 24,
                                          width: 24,
                                          decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle),
                                          child: Icon(Icons.close, color: Colors.white, size: 16),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }),

                              // Add image button
                              if (productImages.length < 5)
                                InkWell(
                                  onTap: _pickImage,
                                  child: Container(
                                    height: 100,
                                    width: 100,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value, border: Border.all(color: primaryColor.value, width: 2)),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_photo_alternate, color: primaryColor.value, size: 32),
                                        SizedBox(height: 4),
                                        Text('Add Image', style: TextStyle(color: primaryColor.value, fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          SizedBox(height: 24),

                          // Product Name
                          Text("Product Name *", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: nameController, hintText: "Enter product name"),
                          SizedBox(height: 20),

                          // Shop Category Dropdown
                          Text("Shop Category *", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButton<CategoryModel>(
                              value: selectedShopCategory,
                              isExpanded: true,
                              underline: SizedBox(),
                              hint: Text('Select shop category', style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: grey2.value)),
                              items: shopCategories.map((category) {
                                return DropdownMenuItem<CategoryModel>(
                                  value: category,
                                  child: Text(category.name ?? 'Unknown', style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: darkGrey.value)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedShopCategory = value;
                                });
                                
                                // Load product categories for selected shop category
                                if (value != null && value.id != null) {
                                  _loadProductCategories(value.id!);
                                }
                              },
                            ),
                          ),
                          SizedBox(height: 20),

                          // Product Category Dropdown
                          Text("Product Category *", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButton<CategoryModel>(
                              value: selectedProductCategory,
                              isExpanded: true,
                              underline: SizedBox(),
                              hint: Text(
                                selectedShopCategory == null 
                                  ? 'Select shop category first' 
                                  : productCategories.isEmpty 
                                    ? 'No categories available'
                                    : 'Select product category',
                                style: TextStyle(
                                  fontFamily: 'Nunito Sans', 
                                  fontSize: 14, 
                                  color: selectedShopCategory == null ? Colors.orange : grey2.value,
                                ),
                              ),
                              items: productCategories.isEmpty 
                                ? null 
                                : productCategories.map((category) {
                                    return DropdownMenuItem<CategoryModel>(
                                      value: category,
                                      child: Text(category.name ?? 'Unknown', style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: darkGrey.value)),
                                    );
                                  }).toList(),
                              onChanged: selectedShopCategory == null || productCategories.isEmpty 
                                ? null 
                                : (value) {
                                    setState(() {
                                      selectedProductCategory = value;
                                    });
                                  },
                            ),
                          ),
                          SizedBox(height: 20),

                          // Description
                          Text("Description", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: descriptionController, hintText: "Enter product description"),
                          SizedBox(height: 20),

                          // Price Row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Price (PKR) *", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: priceController, hintText: "0.00", inputType: TextInputType.number),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Discount Price", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: discountPriceController, hintText: "0.00", inputType: TextInputType.number),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Stock and SKU Row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Stock Quantity *", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: stockController, hintText: "0", inputType: TextInputType.number),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("SKU", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: skuController, hintText: "SKU-001"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Brand
                          Text("Brand", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: brandController, hintText: "Enter brand name"),
                          SizedBox(height: 20),

                          // Color, Size, Material Row
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Color", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: colorController, hintText: "Red"),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Size", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                                    SizedBox(height: 10),
                                    InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: sizeController, hintText: "M"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Material
                          Text("Material", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          InputFields(headerText: '', hasHeader: false, onChange: (v) {}, textController: materialController, hintText: "Cotton"),
                          SizedBox(height: 20),

                          // Condition Dropdown
                          Text("Condition", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButton<String>(
                              value: selectedCondition,
                              isExpanded: true,
                              underline: SizedBox(),
                              items: ['NEW', 'USED', 'REFURBISHED'].map((condition) {
                                return DropdownMenuItem<String>(value: condition, child: Text(condition, style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: darkGrey.value)));
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedCondition = value;
                                });
                              },
                            ),
                          ),
                          SizedBox(height: 20),

                          // Status Dropdown
                          Text("Status", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                          SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButton<String>(
                              value: selectedStatus,
                              isExpanded: true,
                              underline: SizedBox(),
                              items: ['ACTIVE', 'INACTIVE', 'OUT_OF_STOCK'].map((status) {
                                return DropdownMenuItem<String>(value: status, child: Text(status.replaceAll('_', ' '), style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: darkGrey.value)));
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedStatus = value;
                                });
                              },
                            ),
                          ),
                          SizedBox(height: 20),

                          // Featured Toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Featured Product", style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro')),
                              Switch(
                                value: isFeatured,
                                onChanged: (value) {
                                  setState(() {
                                    isFeatured = value;
                                  });
                                },
                                activeColor: primaryColor.value,
                              ),
                            ],
                          ),
                          SizedBox(height: 32),

                          // Save Button
                          Obx(() => CustomButton(title: shopController.isLoading.value ? "Creating..." : "Add Product", onTap: shopController.isLoading.value ? null : _saveProduct)),
                          SizedBox(height: 32),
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
