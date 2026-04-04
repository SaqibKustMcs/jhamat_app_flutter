import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/LoginScreen/loginScreen.dart';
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
    final AuthController controller = Get.find<AuthController>();
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: background.value),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: keyboardBottom + bottomSafe + 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: SvgPicture.asset(
                        'assets/images/Group 14.svg',
                        fit: BoxFit.fill,
                        colorFilter: ColorFilter.mode(primaryColor.value, BlendMode.srcIn),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Image.asset(
                          'assets/images/white_logo_transparent.png',
                          height: 100,
                          width: 100,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Create an account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w600,
                    color: headingColor.value,
                  ),
                ),
                const SizedBox(height: 26),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.nameController,
                    headerText: '',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: SvgPicture.asset('assets/images/Group 5.svg'),
                    ),
                    hintText: 'Johnson Wood',
                    hasHeader: false,
                    onChange: (val) => controller.clearNameError(),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => Row(
                      children: [
                        controller.nameError.value.isNotEmpty
                            ? CommonWidgets.showErrorMessage(controller.nameError.value)
                            : const SizedBox(height: 21),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.emailController,
                    headerText: '',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: SvgPicture.asset('assets/images/Group 4.svg'),
                    ),
                    hintText: 'Email',
                    hasHeader: false,
                    onChange: (val) => controller.clearEmailError(),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => Row(
                      children: [
                        controller.emailError.value.isNotEmpty
                            ? CommonWidgets.showErrorMessage(controller.emailError.value)
                            : const SizedBox(height: 21),
                      ],
                    ),
                  ),
                ),

                InputFieldPassword(
                  textController: controller.passwordController,
                  hintText: 'Password',
                  prefixIcon: SvgPicture.asset('assets/images/Group 3.svg'),
                  headerText: '',
                  onChange: (val) => controller.clearPasswordError(),
                  isEditable: true,
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => Row(
                      children: [
                        controller.passwordError.value.isNotEmpty
                            ? CommonWidgets.showErrorMessage(controller.passwordError.value)
                            : const SizedBox(height: 21),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 30,
                          width: 30,
                          child: Checkbox(
                            activeColor: primaryColor.value,
                            value: controller.isChecked.value,
                            onChanged: controller.toggleCheckbox,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Nunito Sans',
                                  fontWeight: FontWeight.w400,
                                  color: grey2.value,
                                ),
                                children: [
                                  const TextSpan(text: 'I agree with the '),
                                  TextSpan(
                                    text: 'terms & conditions.',
                                    style: TextStyle(color: primaryColor.value),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => controller.isLoading.value
                        ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                        : CustomButton(title: 'Sign Up', onTap: () => controller.signup()),
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: grey2.value,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Get.off(() => const LoginScreen(), transition: Transition.leftToRightWithFade);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
                          child: Text(
                            'Sign in',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                              color: primaryColor.value,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
