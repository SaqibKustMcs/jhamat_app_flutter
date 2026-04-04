import 'dart:io';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../Constants/colors.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../../Widgets/imagePickerActionSheet.dart';

class EditShop extends StatefulWidget {
  final ShopModel shop;

  const EditShop({super.key, required this.shop});

  @override
  State<EditShop> createState() => _EditShopState();
}

class _EditShopState extends State<EditShop> {
  late ShopController shopController;
  TextEditingController shopNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  File? profileImageFile;
  File? coverImageFile;

  @override
  void initState() {
    super.initState();
    // Get shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }

    // Pre-fill with shop data
    shopNameController.text = widget.shop.shopName ?? "";
    descriptionController.text = widget.shop.description ?? "";
  }

  @override
  void dispose() {
    shopNameController.dispose();
    descriptionController.dispose();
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
          "Edit Shop",
          style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: background.value),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              // Shop Cover Image
              Text(
                "Cover Image",
                style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Nunito Sans'),
              ),
              SizedBox(height: 10),
              InkWell(
                onTap: () {
                  ImagePickerActionSheet(
                    onCompletion: (value) {
                      if (value != null) {
                        setState(() {
                          if (value is File) {
                            coverImageFile = value;
                          } else if (value is XFile) {
                            coverImageFile = File(value.path);
                          }
                        });
                      }
                    },
                  ).showImagePickerActionSheet(context);
                },
                child: Container(
                  height: 170,
                  width: Get.width,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: lightGrey.value,
                    border: Border.all(color: grey2.value.withOpacity(0.3)),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Show selected file or existing image
                      if (coverImageFile != null)
                        Image.file(coverImageFile!, fit: BoxFit.cover)
                      else if (widget.shop.coverImage != null && widget.shop.coverImage!.isNotEmpty)
                        Image.network(
                          widget.shop.coverImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildPlaceholder(Icons.store, 60);
                          },
                        )
                      else
                        _buildPlaceholder(Icons.store, 60),
                      // Camera overlay
                      Center(
                        child: Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                          child: Icon(Icons.camera_alt, color: background.value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              // Shop Logo
              Text(
                "Profile Image",
                style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Nunito Sans'),
              ),
              SizedBox(height: 10),
              Center(
                child: InkWell(
                  onTap: () {
                    ImagePickerActionSheet(
                      onCompletion: (value) {
                        if (value != null) {
                          setState(() {
                            if (value is File) {
                              profileImageFile = value;
                            } else if (value is XFile) {
                              profileImageFile = File(value.path);
                            }
                          });
                        }
                      },
                    ).showImagePickerActionSheet(context);
                  },
                  child: Stack(
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          color: lightGrey.value,
                          shape: BoxShape.circle,
                          border: Border.all(width: 2, color: grey2.value.withOpacity(0.2)),
                        ),
                        child: ClipOval(
                          child: profileImageFile != null
                              ? Image.file(profileImageFile!, fit: BoxFit.cover)
                              : (widget.shop.profileImage != null && widget.shop.profileImage!.isNotEmpty
                                    ? Image.network(
                                        widget.shop.profileImage!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Icon(Icons.store_outlined, size: 50, color: grey2.value);
                                        },
                                      )
                                    : Icon(Icons.store_outlined, size: 50, color: grey2.value)),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: primaryColor.value,
                            shape: BoxShape.circle,
                            border: Border.all(width: 2, color: background.value),
                          ),
                          child: Icon(Icons.camera_alt, size: 16, color: background.value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32),
              // Shop Name
              Text(
                "Shop Name",
                style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Nunito Sans'),
              ),
              SizedBox(height: 10),
              InputFields(textController: shopNameController, headerText: "Shop Name", hintText: 'Enter shop name', hasHeader: false, onChange: (val) {}),
              SizedBox(height: 16),
              // Description
              Text(
                "Description",
                style: TextStyle(color: placeholderColor, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Nunito Sans'),
              ),
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: inputFieldBackgroundColor.value,
                  border: Border.all(color: lightGrey.value),
                ),
                child: TextField(
                  controller: descriptionController,
                  maxLines: 4,
                  style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: darkGrey.value),
                  decoration: InputDecoration(
                    hintText: 'Enter shop description',
                    hintStyle: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey2.value),
                    border: InputBorder.none,
                  ),
                ),
              ),
              SizedBox(height: 32),
              // Save Button
              Obx(
                () => CustomButton(
                  onTap: shopController.isCreatingShop.value ? () {} : () => _updateShop(context),
                  title: shopController.isCreatingShop.value ? 'Updating...' : 'Save Changes',
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(IconData icon, double size) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [lightGrey.value, borderColor.value]),
      ),
      child: Center(
        child: Icon(icon, size: size, color: grey2.value.withOpacity(0.3)),
      ),
    );
  }

  Future<void> _updateShop(BuildContext context) async {
    // Validate shop name
    if (shopNameController.text.trim().isEmpty) {
      controllerToast('Error', 'Please enter shop name', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    await shopController.updateShop(
      context: context,
      shopId: widget.shop.id!,
      shopName: shopNameController.text.trim(),
      description: descriptionController.text.trim(),
      profileImageFile: profileImageFile,
      coverImageFile: coverImageFile,
    );
  }
}
