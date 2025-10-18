import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Category/category_controller.dart';
import 'package:cloth_shop_flutter/Models/Category/category_model.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddCategoryScreen extends StatelessWidget {
  const AddCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CategoryController controller = Get.put(CategoryController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor.value,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Add Category',
          style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Category Type Dropdown
            const Text(
              "Category Type",
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xFF2D2E4A)),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedCategoryType.value,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: placeholderColor),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    items: const [
                      DropdownMenuItem(
                        value: 'SHOP_CATEGORY',
                        child: Text('Shop Category', style: TextStyle(fontFamily: "Nunito Sans", fontSize: 16)),
                      ),
                      DropdownMenuItem(
                        value: 'PRODUCT_CATEGORY',
                        child: Text('Product Category', style: TextStyle(fontFamily: "Nunito Sans", fontSize: 16)),
                      ),
                      DropdownMenuItem(
                        value: 'SUBCATEGORY',
                        child: Text('Subcategory', style: TextStyle(fontFamily: "Nunito Sans", fontSize: 16)),
                      ),
                    ],
                    onChanged: controller.onCategoryTypeChanged,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Category Name
            InputFields(
              textController: controller.nameController,
              headerText: "Category Name",
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Icon(Icons.category_outlined, color: placeholderColor),
              ),
              hintText: "Enter category name",
              onChange: (val) {
                if (controller.nameError.value.isNotEmpty) {
                  controller.nameError.value = '';
                }
              },
              hasHeader: true,
            ),
            Obx(
              () => controller.nameError.value.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          controller.nameError.value,
                          style: const TextStyle(color: Colors.red, fontSize: 14, fontFamily: "Nunito Sans"),
                        ),
                      ),
                    )
                  : const SizedBox(height: 8),
            ),

            const SizedBox(height: 16),

            // Shop Category Dropdown (for PRODUCT_CATEGORY and SUBCATEGORY)
            Obx(() {
              if (controller.selectedCategoryType.value == 'PRODUCT_CATEGORY' || controller.selectedCategoryType.value == 'SUBCATEGORY') {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Shop Category",
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xFF2D2E4A)),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: controller.shopCategoryError.value.isNotEmpty ? Colors.red : Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<CategoryModel>(
                            value: controller.selectedShopCategory.value,
                            isExpanded: true,
                            hint: Text(
                              'Select shop category',
                              style: TextStyle(color: placeholderColor, fontFamily: "Nunito Sans"),
                            ),
                            icon: Icon(Icons.keyboard_arrow_down, color: placeholderColor),
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            items: controller.shopCategories.map((category) {
                              return DropdownMenuItem<CategoryModel>(
                                value: category,
                                child: Text(category.name, style: const TextStyle(fontFamily: "Nunito Sans", fontSize: 16)),
                              );
                            }).toList(),
                            onChanged: controller.onShopCategorySelected,
                          ),
                        ),
                      ),
                    ),
                    Obx(
                      () => controller.shopCategoryError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.shopCategoryError.value,
                                  style: const TextStyle(color: Colors.red, fontSize: 14, fontFamily: "Nunito Sans"),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),

            // Product Category Dropdown (for SUBCATEGORY only)
            Obx(() {
              if (controller.selectedCategoryType.value == 'SUBCATEGORY') {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Product Category",
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xFF2D2E4A)),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: controller.productCategoryError.value.isNotEmpty ? Colors.red : Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<CategoryModel>(
                            value: controller.selectedProductCategory.value,
                            isExpanded: true,
                            hint: Text(
                              controller.selectedShopCategory.value == null ? 'Select shop category first' : 'Select product category',
                              style: TextStyle(color: placeholderColor, fontFamily: "Nunito Sans"),
                            ),
                            icon: Icon(Icons.keyboard_arrow_down, color: placeholderColor),
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            items: controller.productCategories.map((category) {
                              return DropdownMenuItem<CategoryModel>(
                                value: category,
                                child: Text(category.name, style: const TextStyle(fontFamily: "Nunito Sans", fontSize: 16)),
                              );
                            }).toList(),
                            onChanged: controller.selectedShopCategory.value == null ? null : controller.onProductCategorySelected,
                          ),
                        ),
                      ),
                    ),
                    Obx(
                      () => controller.productCategoryError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.productCategoryError.value,
                                  style: const TextStyle(color: Colors.red, fontSize: 14, fontFamily: "Nunito Sans"),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),

            // Description
            InputFields(
              onChange: (v) {},
              hasHeader: true,
              textController: controller.descriptionController,
              headerText: "Description (Optional)",
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Icon(Icons.description_outlined, color: placeholderColor),
              ),
              hintText: "Enter description",
              // maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Icon URL
            InputFields(
              hasHeader: true,
              textController: controller.iconController,
              headerText: "Icon URL (Optional)",
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Icon(Icons.image_outlined, color: placeholderColor),
              ),
              hintText: "Enter icon URL",
              onChange: (val) {},
            ),
            const SizedBox(height: 16),

            // Sort Order
            InputFields(
              onChange: (v) {},
              hasHeader: true,

              textController: controller.sortOrderController,
              headerText: "Sort Order (Optional)",
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                child: Icon(Icons.sort_outlined, color: placeholderColor),
              ),
              hintText: "Enter sort order (0, 1, 2...)",
              inputType: TextInputType.number,
            ),
            const SizedBox(height: 40),

            // Create Button
            Obx(
              () => CustomButton(
                title: controller.isLoading.value ? "Creating..." : "Create Category",
                onTap: controller.isLoading.value
                    ? () {}
                    : () async {
                        await controller.createCategory();
                      },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
