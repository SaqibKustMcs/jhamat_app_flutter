import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/FogotPasswordEmail/forgotPasswordEmail.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/SignupScreen/signupScreen.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get existing AuthController (initialized globally)
    final AuthController controller = Get.find<AuthController>();

    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(color: Color(0xffFFFFFF)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 220,
                  width: MediaQuery.of(context).size.width,
                  child: SvgPicture.asset("assets/images/Group 14.svg", fit: BoxFit.fill, color: primaryColor.value, height: 320, width: MediaQuery.of(context).size.width),
                ),
                Positioned.fill(child: Center(child: Image.asset("assets/images/white_logo_transparent.png", height: 100, width: 100))),
              ],
            ),
            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 30),
                  Text(
                    "Login",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: headingColor.value),
                  ),
                  const SizedBox(height: 16),

                  // Email Field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: InputFields(
                      textController: controller.loginEmailController,
                      headerText: "",
                      prefixIcon: Padding(padding: const EdgeInsets.symmetric(vertical: 15.0), child: SvgPicture.asset("assets/images/Group 4.svg")),
                      hintText: "Email",
                      hasHeader: false,
                      onChange: (val) {
                        controller.clearLoginErrors();
                      },
                    ),
                  ),

                  // Email Error
                  Obx(
                    () => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Row(
                        children: [controller.loginEmailError.value.isNotEmpty ? CommonWidgets.showErrorMessage(controller.loginEmailError.value) : const SizedBox(height: 21)],
                      ),
                    ),
                  ),

                  // Password Field
                  InputFieldPassword(
                    textController: controller.loginPasswordController,
                    hintText: "Password",
                    prefixIcon: SvgPicture.asset("assets/images/Group 3.svg"),
                    headerText: "",
                    onChange: (val) {
                      controller.clearLoginErrors();
                    },
                    isEditable: true,
                  ),

                  // Password Error & Forgot Password
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Obx(
                            () => controller.loginPasswordError.value.isNotEmpty
                                ? Row(children: [CommonWidgets.showErrorMessage(controller.loginPasswordError.value)])
                                : const SizedBox(height: 25),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Get.to(() => ForgotPasswordEmail(), transition: Transition.rightToLeftWithFade);
                          },
                          child: Text(
                            "Forgot Password?",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                const SizedBox(height: 24),

                // Login Button
                Obx(
                  () => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: CustomButton(
                      title: controller.isLoading.value ? "Signing in..." : "Sign in",
                      onTap: controller.isLoading.value
                          ? null
                          : () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              controller.login();
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Sign up link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Not registered yet?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: textHeadingColor.value),
                    ),
                    InkWell(
                      onTap: () {
                        Get.to(() => const SignupScreen(), transition: Transition.rightToLeftWithFade);
                      },
                      child: Text(
                        " Sign up",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
