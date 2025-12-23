import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart' show CustomButton;
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class ForgotPasswordEmail extends StatefulWidget {
  const ForgotPasswordEmail({super.key});

  @override
  State<ForgotPasswordEmail> createState() => _ForgotPasswordEmailState();
}

class _ForgotPasswordEmailState extends State<ForgotPasswordEmail> {
  late AuthController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AuthController>();
    // Clear forgot password flow when entering this screen
    controller.clearForgotPasswordFlow();
  }

  @override
  Widget build(BuildContext context) {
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
                  SizedBox(
                    height: 220,
                    width: MediaQuery.of(context).size.width,
                    child: SvgPicture.asset("assets/images/Group 14.svg", fit: BoxFit.fill, color: primaryColor.value, height: 320, width: MediaQuery.of(context).size.width),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    child: InkWell(
                      onTap: () {
                        // Clear fields when going back
                        controller.clearForgotPasswordFlow();
                        Get.back();
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(color: btnTxtColor.value.withOpacity(0.30), shape: BoxShape.circle),
                        child: Icon(Icons.arrow_back, color: btnTxtColor.value),
                      ),
                    ),
                  ),
                  Positioned.fill(child: Center(child: Image.asset("assets/images/white_logo_transparent.png", height: 100, width: 100))),
                ],
              ),
              Expanded(
                child: ListView(
                  children: [
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Text(
                        "Enter the associated\nemail ID",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: headingColor.value),
                      ),
                    ),
                    SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22.0),
                      child: Text(
                        'Enter the associated email with the account to get verification code on. ',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: textHeadingColor.value),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Email Input Field (non-reactive)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: InputFields(
                        textController: controller.forgotPasswordEmailController,
                        headerText: "",
                        prefixIcon: Padding(padding: EdgeInsets.symmetric(vertical: 15.0), child: SvgPicture.asset("assets/images/Group 4.svg")),
                        hintText: "Email",
                        hasHeader: false,
                        onChange: (val) {
                          if (controller.forgotPasswordEmailError.value.isNotEmpty) {
                            controller.forgotPasswordEmailError.value = '';
                          }
                        },
                      ),
                    ),

                    // Error Message (reactive - only rebuilds when error changes)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Obx(
                        () => controller.forgotPasswordEmailError.value.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    controller.forgotPasswordEmailError.value,
                                    style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                                  ),
                                ),
                              )
                            : SizedBox(height: 21),
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                children: [
                  SizedBox(height: 47),

                  // Button (reactive - only rebuilds when loading state changes)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => CustomButton(
                        title: controller.isLoading.value ? "Sending..." : "Get verification code",
                        onTap: controller.isLoading.value
                            ? null
                            : () async {
                                await controller.forgotPassword();
                              },
                      ),
                    ),
                  ),

                  SizedBox(height: 17),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
