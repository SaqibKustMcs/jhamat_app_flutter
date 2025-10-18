import 'dart:async';

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

class Verification extends StatefulWidget {
  final bool? forgotPassword;
  final String? email;
  
  const Verification({super.key, this.forgotPassword, this.email});

  @override
  State<Verification> createState() => _VerificationState();
}

class _VerificationState extends State<Verification> {
  late AuthController controller;
  late ValueNotifier<int> _timerValue;
  int _seconds = 120; // 2 minutes timer

  void startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_timerValue.value > 0) {
        _timerValue.value--;
        startTimer();
      } else {
        setState(() {});
      }
    });
  }

  void resetTimer() {
    _timerValue.value = _seconds;
    startTimer();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    controller = Get.find<AuthController>();
    _timerValue = ValueNotifier<int>(_seconds);
    startTimer();
    
    // If email is passed, save it
    if (widget.email != null) {
      controller.savedEmail.value = widget.email!;
    }
  }

  @override
  void dispose() {
    _timerValue.dispose();
    super.dispose();
  }

  final defaultPinTheme = PinTheme(
    width: 45,
    height: 45,
    textStyle: const TextStyle(
      fontSize: 16, 
      color: Color(0xffA7A6B4), 
      fontWeight: FontWeight.w600
    ),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xffA7A6B4)),
      borderRadius: BorderRadius.circular(16),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(width: 1, color: primaryColor.value),
      borderRadius: BorderRadius.circular(16),
    );
    
    final submittedPinTheme = defaultPinTheme.copyWith(
      textStyle: TextStyle(
        color: textHeadingColor.value, 
        fontSize: 16, 
        fontWeight: FontWeight.w600
      ),
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(width: 1, color: primaryColor.value),
        borderRadius: BorderRadius.circular(16),
      ),
    );

    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        color: const Color(0xffFFFFFF),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 320,
                    width: MediaQuery.of(context).size.width,
                    child: SvgPicture.asset(
                      "assets/images/Group 14.svg",
                      fit: BoxFit.fill,
                      height: 320,
                      width: MediaQuery.of(context).size.width,
                    ),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    child: InkWell(
                      onTap: () {
                        // Clear OTP fields when going back
                        if (widget.forgotPassword == true) {
                          controller.forgotPasswordOtpController.clear();
                        } else {
                          controller.otpController.clear();
                        }
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xffFFFFFF).withOpacity(0.30),
                          shape: BoxShape.circle
                        ),
                        child: const Icon(Icons.arrow_back, color: Color(0xffFFFFFF)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                "Verification",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: headingColor.value
                ),
              ),
              const SizedBox(height: 24),
              Obx(() => Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: 'A 6 digits verification code has been sent on your email ',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: headingColor.value
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: controller.savedEmail.value,
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w600,
                            color: headingColor.value
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )),
              const SizedBox(height: 24),
              ValueListenableBuilder<int>(
                valueListenable: _timerValue,
                builder: (context, value, child) {
                  final minutes = (value ~/ 60).toString().padLeft(2, '0');
                  final seconds = (value % 60).toString().padLeft(2, '0');
                  
                  return Text(
                    "$minutes:$seconds",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 31,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w700,
                      color: primaryColor.value
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Pinput(
                    length: 6,
                    controller: widget.forgotPassword == true 
                      ? controller.forgotPasswordOtpController 
                      : controller.otpController,
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    submittedPinTheme: submittedPinTheme,
                    autofocus: true,
                    closeKeyboardWhenCompleted: true,
                    showCursor: true,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(() => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: CustomButton(
                  title: controller.isLoading.value ? "Verifying..." : "Verify",
                  onTap: controller.isLoading.value 
                    ? null 
                    : () {
                        if (widget.forgotPassword == true) {
                          // For forgot password flow
                          controller.verifyOtpForForgotPassword();
                        } else {
                          // For email verification flow
                          controller.verifyEmail(
                            email: widget.email ?? controller.savedEmail.value
                          );
                        }
                      },
                ),
              )),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w400,
                      color: textHeadingColor.value
                    ),
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: _timerValue,
                    builder: (context, value, child) {
                      return InkWell(
                        onTap: value == 0
                            ? () {
                                if (widget.forgotPassword == true) {
                                  // For forgot password flow
                                  controller.resendForgotPasswordOtp();
                                } else {
                                  // For email verification flow
                                  controller.resendOtp(
                                    email: widget.email ?? controller.savedEmail.value
                                  );
                                }
                                resetTimer();
                              }
                            : null,
                        child: Text(
                          " Send Again",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w400,
                            color: value == 0 
                              ? const Color(0xFFEF643F)
                              : const Color(0xFFCCCCCC),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
