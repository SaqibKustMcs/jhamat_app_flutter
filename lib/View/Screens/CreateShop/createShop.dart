import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../../Widgets/imagePickerActionSheet.dart';

class CreateShop extends StatefulWidget {
  const CreateShop({super.key});

  @override
  State<CreateShop> createState() => _CreateShopState();
}

class _CreateShopState extends State<CreateShop> {
  late ShopController shopController;

  @override
  void initState() {
    super.initState();
    // Initialize controller if not already exists
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }
    shopController.clearFields();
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
                    "Create Your Shop",
                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  SizedBox(width: 40),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16),

                    // Cover Image Section
                    Text(
                      "Cover Image",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    Obx(
                      () => InkWell(
                        onTap: () {
                          ImagePickerActionSheet(
                            onCompletion: (value) {
                              if (value != null) {
                                if (value is File) {
                                  shopController.setCoverImage(value);
                                } else if (value is XFile) {
                                  shopController.setCoverImage(File(value.path));
                                }
                              }
                            },
                          ).showImagePickerActionSheet(context);
                        },
                        child: Container(
                          height: 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: lightGrey.value,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: grey2.value.withOpacity(0.3)),
                          ),
                          child: shopController.coverImageFile.value != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(shopController.coverImageFile.value!, fit: BoxFit.cover),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate, size: 40, color: grey2.value),
                                    SizedBox(height: 8),
                                    Text(
                                      "Tap to add cover image",
                                      style: TextStyle(color: grey2.value, fontSize: 14, fontFamily: 'sfpro'),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Profile Image Section
                    Text(
                      "Profile Image",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    Obx(
                      () => InkWell(
                        onTap: () {
                          ImagePickerActionSheet(
                            onCompletion: (value) {
                              if (value != null) {
                                if (value is File) {
                                  shopController.setProfileImage(value);
                                } else if (value is XFile) {
                                  shopController.setProfileImage(File(value.path));
                                }
                              }
                            },
                          ).showImagePickerActionSheet(context);
                        },
                        child: Container(
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            color: lightGrey.value,
                            shape: BoxShape.circle,
                            border: Border.all(color: grey2.value.withOpacity(0.3), width: 2),
                          ),
                          child: shopController.profileImageFile.value != null
                              ? ClipOval(child: Image.file(shopController.profileImageFile.value!, fit: BoxFit.cover))
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, size: 35, color: grey2.value),
                                    SizedBox(height: 8),
                                    Text(
                                      "Add Photo",
                                      style: TextStyle(color: grey2.value, fontSize: 12, fontFamily: 'sfpro'),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Shop Name
                    Text(
                      "Shop Name",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    InputFields(textController: shopController.shopNameController, headerText: "Shop Name", hintText: 'Enter shop name', hasHeader: false, onChange: (val) {}),
                    Obx(
                      () => shopController.shopNameError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                shopController.shopNameError.value,
                                style: TextStyle(color: errorTxtColor.value, fontSize: 12, fontFamily: 'sfpro'),
                              ),
                            )
                          : SizedBox(),
                    ),
                    SizedBox(height: 24),

                    // Village Selection
                    Text(
                      "Village",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    Obx(
                      () => InkWell(
                        onTap: () => _showVillageBottomSheet(context),
                        child: Container(
                          height: 56,
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: background.value,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: shopController.villageError.value.isNotEmpty ? errorTxtColor.value : grey2.value.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                shopController.selectedVillage.value?.name ?? 'Select village',
                                style: TextStyle(color: shopController.selectedVillage.value != null ? darkGrey.value : grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                              ),
                              Icon(Icons.arrow_drop_down, color: grey2.value),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Obx(
                      () => shopController.villageError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                shopController.villageError.value,
                                style: TextStyle(color: errorTxtColor.value, fontSize: 12, fontFamily: 'sfpro'),
                              ),
                            )
                          : SizedBox(),
                    ),
                    SizedBox(height: 24),

                    // Category Selection
                    Text(
                      "Category",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    Obx(
                      () => InkWell(
                        onTap: () => _showCategoryBottomSheet(context),
                        child: Container(
                          height: 56,
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: background.value,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: shopController.categoryError.value.isNotEmpty ? errorTxtColor.value : grey2.value.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                shopController.selectedCategory.value?.name ?? 'Select category',
                                style: TextStyle(color: shopController.selectedCategory.value != null ? darkGrey.value : grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                              ),
                              Icon(Icons.arrow_drop_down, color: grey2.value),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Obx(
                      () => shopController.categoryError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                shopController.categoryError.value,
                                style: TextStyle(color: errorTxtColor.value, fontSize: 12, fontFamily: 'sfpro'),
                              ),
                            )
                          : SizedBox(),
                    ),
                    SizedBox(height: 24),

                    // Description
                    Text(
                      "Description (Optional)",
                      style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'sfpro'),
                    ),
                    SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: background.value,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: grey2.value.withOpacity(0.3)),
                      ),
                      child: TextField(
                        controller: shopController.descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Enter shop description',
                          hintStyle: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                          contentPadding: EdgeInsets.all(16),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 32),

                    // Create Button
                    Obx(
                      () => CustomButton(
                        onTap: shopController.isCreatingShop.value ? () {} : () => shopController.createShop(context),
                        title: shopController.isCreatingShop.value ? 'Creating...' : 'Create Shop',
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
    );
  }

  /// Show Village Selection Bottom Sheet
  void _showVillageBottomSheet(BuildContext context) {
    shopController.villageSearchController.clear();
    shopController.filteredVillages.value = shopController.villages;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.only(right: 16, left: 16, bottom: 18, top: 24),
          decoration: BoxDecoration(color: Colors.transparent),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              children: [
                Container(
                  height: 7,
                  width: 105,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(100)),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: background.value, borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(width: 30),
                              Text(
                                "Select Village",
                                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              InkWell(
                                onTap: () => Get.back(),
                                child: Icon(Icons.clear, color: darkGrey.value),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Search Field
                          Container(
                            height: 50,
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(10)),
                            child: TextField(
                              controller: shopController.villageSearchController,
                              decoration: InputDecoration(
                                hintText: 'Search villages...',
                                hintStyle: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                                prefixIcon: Icon(Icons.search, color: grey2.value),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),

                          // Village List
                          Expanded(
                            child: Obx(() {
                              if (shopController.isLoading.value) {
                                return Center(child: CircularProgressIndicator());
                              }

                              if (shopController.filteredVillages.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No villages found',
                                    style: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                                  ),
                                );
                              }

                              return ListView.builder(
                                itemCount: shopController.filteredVillages.length,
                                itemBuilder: (context, index) {
                                  final village = shopController.filteredVillages[index];
                                  return InkWell(
                                    onTap: () => shopController.selectVillage(village),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                                      decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: grey2.value.withOpacity(0.2), width: 1)),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  village.name ?? '',
                                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                                ),
                                                if (village.description != null && village.description!.isNotEmpty)
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 4.0),
                                                    child: Text(
                                                      village.description!,
                                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Icon(Icons.arrow_forward_ios, size: 16, color: grey2.value),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show Category Selection Bottom Sheet
  void _showCategoryBottomSheet(BuildContext context) {
    shopController.categorySearchController.clear();
    shopController.filteredShopCategories.value = shopController.shopCategories;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.only(right: 16, left: 16, bottom: 18, top: 24),
          decoration: BoxDecoration(color: Colors.transparent),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              children: [
                Container(
                  height: 7,
                  width: 105,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(100)),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: background.value, borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(width: 30),
                              Text(
                                "Select Category",
                                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                              InkWell(
                                onTap: () => Get.back(),
                                child: Icon(Icons.clear, color: darkGrey.value),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),

                          // Search Field
                          Container(
                            height: 50,
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(10)),
                            child: TextField(
                              controller: shopController.categorySearchController,
                              decoration: InputDecoration(
                                hintText: 'Search categories...',
                                hintStyle: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                                prefixIcon: Icon(Icons.search, color: grey2.value),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),

                          // Category List
                          Expanded(
                            child: Obx(() {
                              if (shopController.isLoading.value) {
                                return Center(child: CircularProgressIndicator());
                              }

                              if (shopController.filteredShopCategories.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No categories found',
                                    style: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'sfpro'),
                                  ),
                                );
                              }

                              return ListView.builder(
                                itemCount: shopController.filteredShopCategories.length,
                                itemBuilder: (context, index) {
                                  final category = shopController.filteredShopCategories[index];
                                  return InkWell(
                                    onTap: () => shopController.selectCategory(category),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                                      decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: grey2.value.withOpacity(0.2), width: 1)),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  category.name ?? '',
                                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                                ),
                                                if (category.description != null && category.description!.isNotEmpty)
                                                  Padding(
                                                    padding: const EdgeInsets.only(top: 4.0),
                                                    child: Text(
                                                      category.description!,
                                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Icon(Icons.arrow_forward_ios, size: 16, color: grey2.value),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
