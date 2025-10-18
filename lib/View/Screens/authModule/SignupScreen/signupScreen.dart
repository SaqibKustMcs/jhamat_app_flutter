import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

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
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Header Image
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
            const SizedBox(height: 20),

            // Form Content
            Expanded(
              child: ListView(
                children: [
                  // Title
                  const Text(
                    "Create an account",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xFF2D2E4A)),
                  ),
                  const SizedBox(height: 26),

                  // Name Field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: InputFields(
                      textController: controller.nameController,
                      headerText: "",
                      prefixIcon: Padding(padding: const EdgeInsets.symmetric(vertical: 15.0), child: SvgPicture.asset("assets/images/Group 5.svg")),
                      hintText: "Johnson Wood",
                      hasHeader: false,
                      onChange: (val) => controller.clearNameError(),
                    ),
                  ),

                  // Name Error Message
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => Row(children: [controller.nameError.value.isNotEmpty ? CommonWidgets.showErrorMessage(controller.nameError.value) : const SizedBox(height: 21)]),
                    ),
                  ),

                  // Email Field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: InputFields(
                      textController: controller.emailController,
                      headerText: "",
                      prefixIcon: Padding(padding: const EdgeInsets.symmetric(vertical: 15.0), child: SvgPicture.asset("assets/images/Group 4.svg")),
                      hintText: "Email",
                      hasHeader: false,
                      onChange: (val) => controller.clearEmailError(),
                    ),
                  ),

                  // Email Error Message
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => Row(children: [controller.emailError.value.isNotEmpty ? CommonWidgets.showErrorMessage(controller.emailError.value) : const SizedBox(height: 21)]),
                    ),
                  ),

                  // Password Field
                  InputFieldPassword(
                    textController: controller.passwordController,
                    hintText: "Password",
                    prefixIcon: SvgPicture.asset("assets/images/Group 3.svg"),
                    headerText: "",
                    onChange: (val) => controller.clearPasswordError(),
                    isEditable: true,
                  ),

                  // Password Error Message
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () =>
                          Row(children: [controller.passwordError.value.isNotEmpty ? CommonWidgets.showErrorMessage(controller.passwordError.value) : const SizedBox(height: 21)]),
                    ),
                  ),

                  // Terms & Conditions Checkbox
                ],
              ),
            ),
            Column(
              children: [
                // Title

                // Terms & Conditions Checkbox
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => Row(
                      children: [
                        SizedBox(
                          height: 30,
                          width: 30,
                          child: Checkbox(activeColor: primaryColor.value, value: controller.isChecked.value, onChanged: controller.toggleCheckbox),
                        ),
                        const Text(
                          "I agree with the",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xFFA7A6B4)),
                        ),
                        Text(
                          " terms & conditions.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Sign Up Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => controller.isLoading.value ? const Center(child: CircularProgressIndicator()) : CustomButton(title: "Sign Up", onTap: () => controller.signup()),
                  ),
                ),
                const SizedBox(height: 14),

                // Already have account - Sign In
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have account?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xFFA7A6B4)),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        " Sign in",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
