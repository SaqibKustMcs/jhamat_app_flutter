import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/FogotPasswordEmail/forgotPasswordEmail.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/SignupScreen/signupScreen.dart';
import 'package:cloth_shop_flutter/View/Widgets/bottomNavBar.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController twoFactorCodeController = TextEditingController();
  bool show2FAField = false;

  @override
  void initState() {
    super.initState();
    show2FAField = false;
    twoFactorCodeController.clear();
  }

  @override
  void dispose() {
    twoFactorCodeController.dispose();
    super.dispose();
  }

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
            padding: EdgeInsets.only(bottom: keyboardBottom + bottomSafe + 16),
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
                const SizedBox(height: 30),
                Text(
                  'Login',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w600,
                    color: headingColor.value,
                  ),
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.loginEmailController,
                    headerText: '',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: SvgPicture.asset('assets/images/Group 4.svg'),
                    ),
                    hintText: 'Email',
                    hasHeader: false,
                    onChange: (val) {
                      controller.clearLoginErrors();
                    },
                  ),
                ),

                Obx(
                  () => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Row(
                      children: [
                        controller.loginEmailError.value.isNotEmpty
                            ? CommonWidgets.showErrorMessage(controller.loginEmailError.value)
                            : const SizedBox(height: 21),
                      ],
                    ),
                  ),
                ),

                InputFieldPassword(
                  textController: controller.loginPasswordController,
                  hintText: 'Password',
                  prefixIcon: SvgPicture.asset('assets/images/Group 3.svg'),
                  headerText: '',
                  onChange: (val) {
                    controller.clearLoginErrors();
                  },
                  isEditable: true,
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Obx(
                          () => controller.loginPasswordError.value.isNotEmpty
                              ? Row(
                                  children: [
                                    CommonWidgets.showErrorMessage(controller.loginPasswordError.value),
                                  ],
                                )
                              : const SizedBox(height: 25),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => ForgotPasswordEmail(), transition: Transition.rightToLeftWithFade);
                        },
                        child: Text(
                          'Forgot Password?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w400,
                            color: primaryColor.value,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (show2FAField) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: TextField(
                      controller: twoFactorCodeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      cursorColor: primaryColor.value,
                      cursorHeight: 20,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        fontSize: 16,
                        fontFamily: 'Nunito Sans',
                        color: textHeadingColor.value,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          child: Icon(Icons.security_rounded, color: primaryColor.value, size: 22),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                        hintStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          fontFamily: 'Nunito Sans',
                          color: grey2.value,
                        ),
                        filled: true,
                        fillColor: inputFieldBackgroundColor.value,
                        hintText: '6-digit code',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: hintColor.value, width: 1),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: hintColor.value, width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: hintColor.value, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: primaryColor.value, width: 1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          show2FAField = !show2FAField;
                        });
                      },
                      child: Text(
                        show2FAField ? 'Hide 2FA field' : 'Have 2FA enabled?',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: primaryColor.value,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Obx(
                  () => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: CustomButton(
                      title: controller.isLoading.value ? 'Signing in...' : 'Sign in',
                      onTap: controller.isLoading.value
                          ? null
                          : () async {
                              FocusManager.instance.primaryFocus?.unfocus();

                              if (show2FAField) {
                                await controller.loginWith2FA(
                                  twoFactorToken: twoFactorCodeController.text.trim(),
                                );
                              } else {
                                final result = await controller.login();
                                if (result == '2FA_REQUIRED') {
                                  setState(() {
                                    show2FAField = true;
                                  });
                                  controllerToast(
                                    'Info',
                                    'Please enter your 2FA code from your authenticator app',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: primaryColor.value,
                                    colorText: btnTxtColor.value,
                                    margin: const EdgeInsets.all(10),
                                    duration: const Duration(seconds: 3),
                                  );
                                }
                              }
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                FutureBuilder<bool>(
                  future: controller.isBiometricAvailable(),
                  builder: (context, snapshot) {
                    final isAvailable = snapshot.data ?? false;
                    final isBiometricEnabled = controller.isBiometricEnabled;

                    if (!isAvailable || !isBiometricEnabled) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: grey2.value)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Nunito Sans',
                                    fontWeight: FontWeight.w500,
                                    color: grey2.value,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: grey2.value)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: InkWell(
                            onTap: () async {
                              final success = await controller.loginWithBiometric();
                              if (success) {
                                Get.offAll(() => const BottomNavBar());
                              }
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: background.value,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: primaryColor.value, width: 1.5),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.fingerprint,
                                    color: primaryColor.value,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  FutureBuilder<String>(
                                    future: controller.getBiometricDescription(),
                                    builder: (context, snap) {
                                      final bioType = snap.data ?? 'Biometric';
                                      return Text(
                                        'Login with $bioType',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Nunito Sans',
                                          fontWeight: FontWeight.w600,
                                          color: primaryColor.value,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    );
                  },
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'No account yet?',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w400,
                          color: textHeadingColor.value,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => const SignupScreen(), transition: Transition.rightToLeftWithFade);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
                          child: Text(
                            'Create account',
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
