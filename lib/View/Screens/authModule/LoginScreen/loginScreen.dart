import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/FogotPasswordEmail/forgotPasswordEmail.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/SignupScreen/signupScreen.dart';
import 'package:cloth_shop_flutter/View/Widgets/bottomNavBar.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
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
    // Reset 2FA field when screen loads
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

                  // 2FA Code Field (shown when user has 2FA enabled)
                  if (show2FAField) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "2FA Code",
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w600,
                              color: darkGrey.value,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: twoFactorCodeController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: InputDecoration(
                              hintText: 'Enter 6-digit code',
                              filled: true,
                              fillColor: lightGrey.value,
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: Icon(Icons.security, color: primaryColor.value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Toggle 2FA Field Button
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
                          show2FAField ? "Hide 2FA field" : "Have 2FA enabled?",
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w400,
                            color: primaryColor.value,
                          ),
                        ),
                      ),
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
                          : () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              
                              print('🔴 LOGIN BUTTON CLICKED');
                              print('2FA field visible: $show2FAField');
                              
                              if (show2FAField) {
                                // 2FA field is visible - call 2FA API
                                print('🔴 Calling 2FA login...');
                                final result = await controller.loginWith2FA(
                                  twoFactorToken: twoFactorCodeController.text.trim()
                                );
                                print('🔴 2FA login result: $result');
                                
                                // If successful, proceed, otherwise error is already shown
                              } else {
                                // 2FA field is NOT visible - call simple login API
                                print('🔴 Calling simple login...');
                                final result = await controller.login();
                                print('🔴 Simple login result: $result');
                                
                                // If 2FA is required, show the 2FA field
                                if (result == '2FA_REQUIRED') {
                                  print('🔴 2FA required, showing field');
                                  setState(() {
                                    show2FAField = true;
                                  });
                                  Get.snackbar(
                                    'Info',
                                    'Please enter your 2FA code from your authenticator app',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.orange.shade400,
                                    colorText: Colors.white,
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

                // Biometric Login Button (if enabled and available)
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
                        // Divider with "OR"
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: grey2.value)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Text(
                                  "OR",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w500,
                                    color: grey2.value,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: grey2.value)),
                            ],
                          ),
                        ),

                        // Biometric Login Button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: InkWell(
                            onTap: () async {
                              final success = await controller.loginWithBiometric();
                              if (success) {
                                // Biometric auth successful
                                // User should already be logged in from previous session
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
                                    builder: (context, snapshot) {
                                      final bioType = snapshot.data ?? 'Biometric';
                                      return Text(
                                        "Login with $bioType",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: "Nunito Sans",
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
