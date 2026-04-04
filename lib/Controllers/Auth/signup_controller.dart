import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Services/Api/auth_api_service.dart';
import '../../View/Screens/authModule/Verification/verification.dart';

/// SignupController - Manages the signup screen state and business logic using GetX
class SignupController extends GetxController {
  final AuthApiService _authApiService = AuthApiService();

  // Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Observable state variables
  final isLoading = false.obs;
  final isChecked = false.obs;
  
  // Error messages
  final nameError = ''.obs;
  final emailError = ''.obs;
  final passwordError = ''.obs;

  // Password validation regex
  final RegExp lowerCase = RegExp(r'[a-z]');
  final RegExp upperCase = RegExp(r'[A-Z]');
  final RegExp number = RegExp(r'\d');
  final RegExp specialChar = RegExp(r'''[ !@#$%^&*()_+\-=\[\]{};:'\"\\|,.<>\/?]''');

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  /// Clear all error messages
  void clearErrors() {
    nameError.value = '';
    emailError.value = '';
    passwordError.value = '';
  }

  /// Clear error on field change
  void clearNameError() {
    if (nameError.value.isNotEmpty) {
      nameError.value = '';
    }
  }

  void clearEmailError() {
    if (emailError.value.isNotEmpty) {
      emailError.value = '';
    }
  }

  void clearPasswordError() {
    if (passwordError.value.isNotEmpty) {
      passwordError.value = '';
    }
  }

  /// Toggle terms and conditions checkbox
  void toggleCheckbox(bool? value) {
    isChecked.value = value ?? false;
  }

  /// Validate email format
  bool isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  /// Validate all fields
  bool validateFields() {
    clearErrors();
    bool isValid = true;

    // Validate name
    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Please enter your full name!';
      isValid = false;
    }

    // Validate email
    if (emailController.text.trim().isEmpty) {
      emailError.value = 'Please enter your email!';
      isValid = false;
    } else if (!isValidEmail(emailController.text.trim())) {
      emailError.value = 'Invalid email format';
      isValid = false;
    }

    // Validate password
    if (passwordController.text.trim().isEmpty) {
      passwordError.value = 'Please enter your password';
      isValid = false;
    } else if (passwordController.text.length < 8) {
      passwordError.value = 'Minimum 8 characters required';
      isValid = false;
    } else if (!lowerCase.hasMatch(passwordController.text)) {
      passwordError.value = 'Minimum 1 lowercase character required';
      isValid = false;
    } else if (!upperCase.hasMatch(passwordController.text)) {
      passwordError.value = 'Minimum 1 uppercase character required';
      isValid = false;
    } else if (!number.hasMatch(passwordController.text)) {
      passwordError.value = 'Minimum 1 digit required';
      isValid = false;
    } else if (!specialChar.hasMatch(passwordController.text)) {
      passwordError.value = 'Minimum 1 special character required';
      isValid = false;
    }

    // Validate terms acceptance
    if (!isChecked.value) {
      controllerToast(
        'Terms & Conditions',
        'Please agree to the terms & conditions',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      isValid = false;
    }

    return isValid;
  }

  /// Handle signup
  Future<void> signup() async {
    // Validate all fields
    if (!validateFields()) {
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call auth API service
    final result = await _authApiService.signup(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'Account created successfully! Please check your email for OTP.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );

      // Navigate to verification screen after a short delay
      await Future.delayed(const Duration(milliseconds: 500));
      Get.to(() => Verification());
    }
  }
}
