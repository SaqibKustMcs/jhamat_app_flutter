import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class ResetPassword extends StatelessWidget {
  const ResetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find<AuthController>();

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: background.value,
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: 320,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.zero,
                    child: SvgPicture.asset(
                      "assets/images/Group 14.svg", 
                      fit: BoxFit.fill, 
                      height: 320, 
                      width: MediaQuery.of(context).size.width
                    ),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    child: InkWell(
                      onTap: () {
                        // Clear password fields when going back
                        controller.newPasswordController.clear();
                        controller.confirmPasswordController.clear();
                        controller.newPasswordError.value = '';
                        controller.confirmPasswordError.value = '';
                        Get.back();
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: btnTxtColor.value.withOpacity(0.30), 
                          shape: BoxShape.circle
                        ),
                        child: Icon(Icons.arrow_back, color: btnTxtColor.value),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Text(
                  "Create New Password",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25, 
                    fontFamily: "Nunito Sans", 
                    fontWeight: FontWeight.w600, 
                    color: headingColor.value
                  ),
                ),
              ),
              SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22.0),
                child: Text(
                  'Enter your new password below.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16, 
                    fontFamily: "Nunito Sans", 
                    fontWeight: FontWeight.w400, 
                    color: textHeadingColor.value
                  ),
                ),
              ),
              SizedBox(height: 60),

              // New Password Field (non-reactive)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: InputFieldPassword(
                  textController: controller.newPasswordController,
                  headerText: "New Password",
                  prefixIcon: Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: Icon(Icons.lock_outline, color: placeholderColor),
                  ),
                  hintText: "New Password",
                  onChange: (val) {
                    if (controller.newPasswordError.value.isNotEmpty) {
                      controller.newPasswordError.value = '';
                    }
                  },
                ),
              ),

              // Error message for new password (reactive - only rebuilds when error changes)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Obx(
                  () => controller.newPasswordError.value.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              controller.newPasswordError.value,
                              style: TextStyle(
                                color: errorTxtColor.value, 
                                fontSize: 14, 
                                fontFamily: "Nunito Sans"
                              ),
                            ),
                          ),
                        )
                      : SizedBox(height: 8),
                ),
              ),

              SizedBox(height: 16),

              // Confirm Password Field (non-reactive)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: InputFieldPassword(
                  textController: controller.confirmPasswordController,
                  headerText: "Confirm Password",
                  prefixIcon: Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: Icon(Icons.lock_outline, color: placeholderColor),
                  ),
                  hintText: "Confirm Password",
                  onChange: (val) {
                    if (controller.confirmPasswordError.value.isNotEmpty) {
                      controller.confirmPasswordError.value = '';
                    }
                  },
                ),
              ),

              // Error message for confirm password (reactive - only rebuilds when error changes)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Obx(
                  () => controller.confirmPasswordError.value.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              controller.confirmPasswordError.value,
                              style: TextStyle(
                                color: errorTxtColor.value, 
                                fontSize: 14, 
                                fontFamily: "Nunito Sans"
                              ),
                            ),
                          ),
                        )
                      : SizedBox(height: 8),
                ),
              ),

              SizedBox(height: 40),

              // Reset Password Button (reactive - only rebuilds when loading state changes)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Obx(
                  () => CustomButton(
                    title: controller.isLoading.value ? "Resetting..." : "Reset Password",
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            await controller.resetPassword();
                          },
                  ),
                ),
              ),
              
              SizedBox(height: 17),
            ],
          ),
        ),
      ),
    );
  }
}
