import 'dart:io';

import 'package:cloth_shop_flutter/Constants/api_constants.dart';
import 'package:cloth_shop_flutter/Controllers/Notification/notification_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/bottomNavBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:local_auth/local_auth.dart';
import 'package:phone_form_field/phone_form_field.dart';
import '../../Services/Api/auth_api_service.dart';
import '../../Services/biometric_service.dart';
import '../../Services/device_info_service.dart';
import '../../Services/fcm_token_service.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../Models/Auth/user_model.dart';
import '../../Models/Shop/village_model.dart';
import '../../View/Screens/authModule/Verification/verification.dart';
import '../../View/Screens/authModule/LoginScreen/loginScreen.dart';
import '../../View/Screens/authModule/ResetPassword/resetPassword.dart';
import '../../View/Screens/authModule/CompleteProfile/completeProfile.dart';

/// AuthController - Manages all authentication operations (signup, login, verification, etc.)
class AuthController extends GetxController {
  final AuthApiService _authApiService = AuthApiService();
  final BiometricService _biometricService = BiometricService();
  final DeviceInfoService _deviceInfoService = DeviceInfoService();

  // Current user data
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Logged in users list
  final RxList<UserModel> loggedInUsers = <UserModel>[].obs;

  // Signup Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Login Text Controllers
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Verification Text Controller
  final otpController = TextEditingController();

  // Forgot Password Text Controllers
  final forgotPasswordEmailController = TextEditingController();
  final forgotPasswordOtpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Complete Profile Text Controllers
  final profileFullNameController = TextEditingController();
  late final PhoneController profilePhoneController; // PhoneController for phone form field
  final profileCountryController = TextEditingController();
  final profileAddressController = TextEditingController();
  final profileZipcodeController = TextEditingController();

  // Saved email for verification
  final savedEmail = ''.obs;

  // Observable state variables
  final isLoading = false.obs;
  final isChecked = false.obs;

  // Error messages (Signup)
  final nameError = ''.obs;
  final emailError = ''.obs;
  final passwordError = ''.obs;

  // Error messages (Login)
  final loginEmailError = ''.obs;
  final loginPasswordError = ''.obs;

  // Error messages (Forgot Password)
  final forgotPasswordEmailError = ''.obs;
  final forgotPasswordOtpError = ''.obs;
  final newPasswordError = ''.obs;
  final confirmPasswordError = ''.obs;

  // Error messages (Complete Profile)
  final profileFullNameError = ''.obs;
  final profilePhoneError = ''.obs;
  final profileVillageError = ''.obs;
  final profileCountryError = ''.obs;
  final profileAddressError = ''.obs;
  final profileZipcodeError = ''.obs;

  /// Village chosen from API list (complete profile / dropdown).
  final Rxn<VillageModel> profileSelectedVillage = Rxn<VillageModel>();

  // Password validation regex
  final RegExp lowerCase = RegExp(r'[a-z]');
  final RegExp upperCase = RegExp(r'[A-Z]');
  final RegExp number = RegExp(r'\d');
  final RegExp specialChar = RegExp(r'''[ !@#$%^&*()_+\-=\[\]{};:'\"\\|,.<>\/?]''');

  @override
  void onInit() {
    super.onInit();
    // Initialize phone controller (empty/no initial value)
    profilePhoneController = PhoneController();
    // Load saved email if exists
    _loadSavedEmail();
    // Load saved user data if exists
    _loadUserData();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    otpController.dispose();
    forgotPasswordEmailController.dispose();
    forgotPasswordOtpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    profileFullNameController.dispose();
    profilePhoneController.dispose();
    profileCountryController.dispose();
    profileAddressController.dispose();
    profileZipcodeController.dispose();
    super.onClose();
  }

  /// Load saved email for verification
  Future<void> _loadSavedEmail() async {
    final email = await _authApiService.getSavedEmailForVerification();
    if (email != null) {
      savedEmail.value = email;
    }
  }

  /// Load saved user data
  Future<void> _loadUserData() async {
    final user = await _authApiService.getUserData();
    if (user != null) {
      currentUser.value = user;
      print('User data loaded: ${user.email}');
    }
  }

  /// Reload user data (public method for external use)
  Future<void> reloadUserData() async {
    await _loadUserData();
  }

  /// Clear all error messages
  void clearErrors() {
    nameError.value = '';
    emailError.value = '';
    passwordError.value = '';
    loginEmailError.value = '';
    loginPasswordError.value = '';
  }

  /// Clear login error messages
  void clearLoginErrors() {
    loginEmailError.value = '';
    loginPasswordError.value = '';
  }

  /// Clear forgot password errors
  void clearForgotPasswordErrors() {
    forgotPasswordEmailError.value = '';
    forgotPasswordOtpError.value = '';
    newPasswordError.value = '';
    confirmPasswordError.value = '';
  }

  /// Clear all forgot password fields and errors
  void clearForgotPasswordFlow() {
    // Clear text controllers
    forgotPasswordEmailController.clear();
    forgotPasswordOtpController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();

    // Clear errors
    clearForgotPasswordErrors();

    print('🧹 Forgot password flow cleared');
  }

  /// Clear profile errors
  void clearProfileErrors() {
    profileFullNameError.value = '';
    profilePhoneError.value = '';
    profileVillageError.value = '';
    profileCountryError.value = '';
    profileAddressError.value = '';
    profileZipcodeError.value = '';
  }

  /// Village picker on complete-profile screen (update after bottom sheet closes).
  void selectProfileVillage(VillageModel village) {
    profileSelectedVillage.value = village;
    if (profileVillageError.value.isNotEmpty) {
      profileVillageError.value = '';
    }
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
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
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
    final result = await _authApiService.signup(email: emailController.text.trim(), password: passwordController.text);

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

      // Save email and navigate to verification screen
      savedEmail.value = emailController.text.trim();
      await Future.delayed(const Duration(milliseconds: 500));
      Get.to(() => Verification());
    }
  }

  /// Device fields for auth APIs plus optional [fcmToken] when Firebase is available.
  Future<Map<String, dynamic>?> _deviceInfoWithFcm() async {
    Map<String, dynamic>? deviceInfo;
    try {
      deviceInfo = await _deviceInfoService.getDeviceInfo();
    } catch (e) {
      print('Error getting device info: $e');
    }
    if (deviceInfo == null) return null;

    deviceInfo['appId'] = ApiConstants.fcmAppId;

    try {
      if (Platform.isAndroid) {
        var status = await Permission.notification.status;
        if (!status.isGranted) {
          await Permission.notification.request();
        }
      }

      String? fcm;
      for (var i = 0; i < 6; i++) {
        fcm = await FcmTokenService.instance.getToken();
        if (fcm != null && fcm.isNotEmpty) break;
        await Future.delayed(const Duration(milliseconds: 450));
      }
      if (fcm != null && fcm.isNotEmpty) {
        deviceInfo['fcmToken'] = fcm;
      }
    } catch (e) {
      print('Error getting FCM token: $e');
    }
    return deviceInfo;
  }

  /// After JWT is stored, persist FCM on the user (covers late token / cold start).
  Future<void> _syncFcmTokenAfterAuth() async {
    try {
      final deviceId = await _deviceInfoService.getDeviceId();
      String? fcm;
      for (var i = 0; i < 8; i++) {
        if (Platform.isAndroid) {
          final s = await Permission.notification.status;
          if (!s.isGranted) {
            await Permission.notification.request();
          }
        }
        fcm = await FcmTokenService.instance.getToken();
        if (fcm != null && fcm.isNotEmpty) break;
        await Future.delayed(const Duration(milliseconds: 400));
      }
      if (fcm == null || fcm.isEmpty) return;
      await _authApiService.registerFcmToken(
        deviceId: deviceId,
        fcmToken: fcm,
        appId: ApiConstants.fcmAppId,
      );
    } catch (e) {
      print('FCM sync after auth: $e');
    }
  }

  /// Verify Email with OTP
  Future<void> verifyEmail({String? email}) async {
    // Use provided email or saved email
    final verificationEmail = email ?? savedEmail.value;

    if (verificationEmail.isEmpty) {
      controllerToast('Error', 'Email not found. Please signup again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    if (otpController.text.trim().isEmpty) {
      controllerToast('Error', 'Please enter the OTP code', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call verify email API (register device + FCM when email is verified)
    final result = await _authApiService.verifyEmail(
      email: verificationEmail,
      otp: otpController.text.trim(),
      deviceInfo: await _deviceInfoWithFcm(),
    );

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      await _syncFcmTokenAfterAuth();
      // Show success message
      controllerToast(
        'Success',
        'Email verified successfully! Welcome aboard!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );

      // Clear OTP field
      otpController.clear();

      // Load user data
      await _loadUserData();

      // Navigate based on profile completion
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if profile is complete
      if (currentUser.value?.isProfileComplete ?? false) {
        // Profile already complete, go to home
        Get.offAll(() => const BottomNavBar());
      } else {
        // Profile incomplete, go to complete profile
        Get.offAll(() => const CompleteProfile());
      }
    }
  }

  /// Resend OTP
  Future<void> resendOtp({String? email}) async {
    // Use provided email or saved email
    final verificationEmail = email ?? savedEmail.value;

    if (verificationEmail.isEmpty) {
      controllerToast('Error', 'Email not found. Please signup again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call resend OTP API
    final result = await _authApiService.resendOtp(email: verificationEmail);

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'OTP has been resent to your email!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Login
  Future<String> login() async {
    print('🟢 AUTH CONTROLLER: login() method called');
    // Clear previous errors
    clearLoginErrors();

    // Validate fields
    if (loginEmailController.text.trim().isEmpty) {
      loginEmailError.value = 'Please enter your email';
      return 'ERROR';
    }

    // Email validation regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(loginEmailController.text.trim())) {
      loginEmailError.value = 'Please enter a valid email';
      return 'ERROR';
    }

    if (loginPasswordController.text.isEmpty) {
      loginPasswordError.value = 'Please enter your password';
      return 'ERROR';
    }

    // Show loading
    isLoading.value = true;

    final deviceInfo = await _deviceInfoWithFcm();

    // Call login API
    final result = await _authApiService.login(
      email: loginEmailController.text.trim(), 
      password: loginPasswordController.text,
      deviceInfo: deviceInfo,
    );

    // Hide loading
    isLoading.value = false;

    final status = result['status'] ?? 'ERROR';
    
    if (status == '2FA_REQUIRED') {
      // 2FA is required, return status to show 2FA field
      return '2FA_REQUIRED';
    } else if (status == 'OK') {
      await _syncFcmTokenAfterAuth();
      // Show success message
      controllerToast(
        'Success',
        'Welcome back!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );

      // Load user data
      await _loadUserData();

      // Navigate based on profile completion
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if profile is complete
      if (currentUser.value?.isProfileComplete ?? false) {
        // Profile complete, go to home
        Get.offAll(() => const BottomNavBar());
      } else {
        // Profile incomplete, go to complete profile
        Get.offAll(() => const CompleteProfile());
      }
      
      return 'OK';
    } else {
      // Login failed
      controllerToast(
        'Error',
        result['message'] ?? 'Login failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
      
      return 'ERROR';
    }
  }

  /// Logout
  Future<void> logout() async {
    // Clear token and user data
    await _authApiService.clearToken();
    currentUser.value = null;

    if (Get.isRegistered<NotificationController>()) {
      await Get.find<NotificationController>().refreshUnreadCount();
    }

    // Show success message
    controllerToast(
      'Success',
      'Logged out successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade400,
      colorText: Colors.white,
      margin: const EdgeInsets.all(10),
      duration: const Duration(seconds: 2),
    );

    // Navigate to login screen
    Get.offAll(() => const LoginScreen());
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _authApiService.isLoggedIn();
  }

  /// Update user data
  Future<void> updateUser(UserModel user) async {
    await _authApiService.updateUserData(user);
    currentUser.value = user;
  }

  /// Fetch logged in users
  Future<void> fetchLoggedInUsers() async {
    try {
      print('Fetching logged in users from AuthController...');
      final users = await _authApiService.getLoggedInUsers();
      loggedInUsers.value = users;
      print('Logged in users updated: ${users.length} users');
    } catch (e) {
      print('Error fetching logged in users: $e');
    }
  }

  // ============ FORGOT PASSWORD FLOW ============

  /// Step 1: Send OTP to email for forgot password
  Future<void> forgotPassword() async {
    // Clear previous errors
    forgotPasswordEmailError.value = '';

    // Validate email
    if (forgotPasswordEmailController.text.trim().isEmpty) {
      forgotPasswordEmailError.value = 'Please enter your email';
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(forgotPasswordEmailController.text.trim())) {
      forgotPasswordEmailError.value = 'Please enter a valid email';
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call forgot password API
    final result = await _authApiService.forgotPassword(email: forgotPasswordEmailController.text.trim());

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'OTP has been sent to your email!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );

      // Save email for next steps
      savedEmail.value = forgotPasswordEmailController.text.trim();

      // Navigate to verification screen (for forgot password)
      await Future.delayed(const Duration(milliseconds: 500));
      Get.to(() => Verification(forgotPassword: true));
    }
  }

  /// Step 2: Verify OTP for forgot password
  Future<void> verifyOtpForForgotPassword() async {
    // Clear previous errors
    forgotPasswordOtpError.value = '';

    // Validate OTP
    if (forgotPasswordOtpController.text.trim().isEmpty) {
      forgotPasswordOtpError.value = 'Please enter the OTP';
      return;
    }

    if (savedEmail.value.isEmpty) {
      controllerToast('Error', 'Email not found. Please start again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call verify OTP API
    final result = await _authApiService.verifyOtpForForgotPassword(email: savedEmail.value, otp: forgotPasswordOtpController.text.trim());

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'OTP verified successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );

      // Navigate to reset password screen
      await Future.delayed(const Duration(milliseconds: 500));
      Get.off(() => const ResetPassword());
    }
  }

  /// Step 3: Reset password
  Future<void> resetPassword() async {
    // Clear previous errors
    newPasswordError.value = '';
    confirmPasswordError.value = '';

    // Validate new password
    if (newPasswordController.text.trim().isEmpty) {
      newPasswordError.value = 'Please enter your new password';
      return;
    }

    if (newPasswordController.text.length < 8) {
      newPasswordError.value = 'Minimum 8 characters required';
      return;
    }

    if (!lowerCase.hasMatch(newPasswordController.text)) {
      newPasswordError.value = 'Minimum 1 lowercase character required';
      return;
    }

    if (!upperCase.hasMatch(newPasswordController.text)) {
      newPasswordError.value = 'Minimum 1 uppercase character required';
      return;
    }

    if (!number.hasMatch(newPasswordController.text)) {
      newPasswordError.value = 'Minimum 1 digit required';
      return;
    }

    if (!specialChar.hasMatch(newPasswordController.text)) {
      newPasswordError.value = 'Minimum 1 special character required';
      return;
    }

    // Validate confirm password
    if (confirmPasswordController.text.isEmpty) {
      confirmPasswordError.value = 'Please confirm your password';
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      confirmPasswordError.value = 'Passwords do not match';
      return;
    }

    if (savedEmail.value.isEmpty || forgotPasswordOtpController.text.trim().isEmpty) {
      controllerToast('Error', 'Session expired. Please start again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call reset password API (user info comes from JWT token)
    final result = await _authApiService.resetPassword(newPassword: newPasswordController.text);

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Show success message
      controllerToast(
        'Success',
        'Password reset successfully! Please login with your new password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );

      // Clear all forgot password fields
      forgotPasswordEmailController.clear();
      forgotPasswordOtpController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      savedEmail.value = '';

      // Navigate to login screen
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAll(() => const LoginScreen());
    }
  }

  /// Resend OTP for forgot password
  Future<void> resendForgotPasswordOtp() async {
    if (savedEmail.value.isEmpty) {
      controllerToast('Error', 'Email not found. Please start again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade400, colorText: Colors.white);
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call forgot password API again
    final result = await _authApiService.forgotPassword(email: savedEmail.value);

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      controllerToast(
        'Success',
        'OTP has been resent to your email!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Complete user profile
  Future<void> completeProfile() async {
    // Clear previous errors
    clearProfileErrors();

    // Validate fields
    if (profileFullNameController.text.trim().isEmpty) {
      profileFullNameError.value = 'Please enter your full name';
      return;
    }

    // Validate phone number
    if (profilePhoneController.value == null) {
      profilePhoneError.value = 'Please enter your phone number';
      return;
    }

    // Check if phone number is valid
    if (profilePhoneController.value?.nsn == null || profilePhoneController.value!.nsn.isEmpty) {
      profilePhoneError.value = 'Please enter a valid phone number';
      return;
    }

    if (profileSelectedVillage.value == null) {
      profileVillageError.value = 'Please select your village';
      return;
    }

    if (profileCountryController.text.trim().isEmpty) {
      profileCountryError.value = 'Please enter your country';
      return;
    }

    if (profileAddressController.text.trim().isEmpty) {
      profileAddressError.value = 'Please enter your home address';
      return;
    }

    if (profileZipcodeController.text.trim().isEmpty) {
      profileZipcodeError.value = 'Please enter your zipcode';
      return;
    }

    // Show loading
    isLoading.value = true;

    // Call update profile API
    final v = profileSelectedVillage.value!;
    final villageStr = (v.id != null && v.id!.isNotEmpty) ? v.id! : (v.name ?? '');

    final result = await _authApiService.updateProfile(
      fullName: profileFullNameController.text.trim(),
      phoneNumber: profilePhoneController.value!.international, // Get international format (+1234567890)
      village: villageStr,
      country: profileCountryController.text.trim(),
      homeAddress: profileAddressController.text.trim(),
      profilePic: null, // Optional, can be added later
      zipcode: profileZipcodeController.text.trim(),
    );

    // Hide loading
    isLoading.value = false;

    if (result == "OK") {
      // Reload user data
      await _loadUserData();

      // Show success message
      controllerToast(
        'Success',
        'Profile completed successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );

      // Navigate to home screen
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAll(() => const BottomNavBar());
    }
  }

  /// Check if current user profile is complete
  bool get isCurrentUserProfileComplete {
    return currentUser.value?.isProfileComplete ?? false;
  }

  /// Update existing user profile (for edit profile)
  Future<bool> updateExistingProfile({
    required String fullName,
    required String homeAddress,
    String? profilePic,
  }) async {
    final user = currentUser.value;
    if (user == null) return false;

    // Call update profile API with existing data
    final result = await _authApiService.updateProfile(
      fullName: fullName,
      phoneNumber: user.phoneNumber ?? '',
      village: user.village ?? '',
      country: user.country ?? '',
      homeAddress: homeAddress,
      profilePic: profilePic ?? user.displayPicture, // Use new profile pic or keep existing
      zipcode: user.zipcode ?? '',
    );

    if (result == "OK") {
      // Reload user data
      await _loadUserData();
      return true;
    }

    return false;
  }

  // ============ BIOMETRIC AUTHENTICATION ============

  /// Check if biometric authentication is available on device
  Future<bool> isBiometricAvailable() async {
    return await _biometricService.isBiometricAvailable();
  }

  /// Check if biometrics are enrolled on device
  Future<bool> areBiometricsEnrolled() async {
    return await _biometricService.areBiometricsEnrolled();
  }

  /// Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    return await _biometricService.getAvailableBiometrics();
  }

  /// Get biometric description (e.g., "Face ID", "Fingerprint")
  Future<String> getBiometricDescription() async {
    return await _biometricService.getBiometricDescription();
  }

  /// Authenticate using biometrics (device-level)
  Future<bool> authenticateWithBiometric({String? reason}) async {
    final localizedReason = reason ?? 'Please authenticate to continue';
    return await _biometricService.authenticate(localizedReason: localizedReason);
  }

  /// Enable biometric authentication (both device and backend)
  Future<bool> enableBiometric() async {
    try {
      // Step 1: Check if biometrics are available
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        controllerToast(
          'Not Available',
          'Biometric authentication is not available on this device',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return false;
      }

      // Step 2: Check if biometrics are enrolled
      final isEnrolled = await areBiometricsEnrolled();
      if (!isEnrolled) {
        controllerToast(
          'Not Enrolled',
          'Please set up biometric authentication in your device settings first',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
        return false;
      }

      // Step 3: Authenticate to confirm
      final biometricType = await getBiometricDescription();
      final authenticated = await authenticateWithBiometric(reason: 'Authenticate to enable $biometricType');

      if (!authenticated) {
        controllerToast(
          'Authentication Failed',
          'Could not verify your identity',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return false;
      }

      // Step 4: Update backend
      final result = await _authApiService.updateBiometricStatus(isBiometric: true);

      if (result == "OK") {
        // Keep local user cache in sync immediately.
        final user = currentUser.value;
        if (user != null) {
          final updatedUser = user.copyWith(isBiometric: true);
          currentUser.value = updatedUser;
          await _authApiService.updateUserData(updatedUser);
        } else {
          await _loadUserData();
        }

        controllerToast(
          'Success',
          'Biometric authentication enabled successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Error enabling biometric: $e');
      controllerToast(
        'Error',
        'Failed to enable biometric authentication',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    }
  }

  /// Disable biometric authentication (backend only)
  Future<bool> disableBiometric() async {
    try {
      // Update backend
      final result = await _authApiService.updateBiometricStatus(isBiometric: false);

      if (result == "OK") {
        // Keep local user cache in sync immediately.
        final user = currentUser.value;
        if (user != null) {
          final updatedUser = user.copyWith(isBiometric: false);
          currentUser.value = updatedUser;
          await _authApiService.updateUserData(updatedUser);
        } else {
          await _loadUserData();
        }

        controllerToast(
          'Success',
          'Biometric authentication disabled',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Error disabling biometric: $e');
      controllerToast(
        'Error',
        'Failed to disable biometric authentication',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    }
  }

  /// Login with biometric authentication
  /// This checks backend setting and authenticates locally
  Future<bool> loginWithBiometric() async {
    try {
      // Step 1: Check if user has biometric enabled on backend
      final isBiometricEnabled = currentUser.value?.isBiometric ?? false;
      if (!isBiometricEnabled) {
        controllerToast(
          'Not Enabled',
          'Please enable biometric authentication in Security Settings first',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return false;
      }

      // Step 2: Authenticate with biometric
      final biometricType = await getBiometricDescription();
      final authenticated = await authenticateWithBiometric(reason: 'Login with $biometricType');

      if (authenticated) {
        controllerToast(
          'Success',
          'Welcome back!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Error during biometric login: $e');
      return false;
    }
  }

  /// Get biometric status from current user
  bool get isBiometricEnabled {
    return currentUser.value?.isBiometric ?? false;
  }

  // ============ TWO-FACTOR AUTHENTICATION (2FA) ============

  /// Enable 2FA - Returns QR code data for setup
  Future<Map<String, dynamic>?> enable2FA() async {
    try {
      isLoading.value = true;

      final result = await _authApiService.enable2FA();

      isLoading.value = false;

      if (result != null) {
        return result;
      }

      controllerToast(
        'Error',
        'Failed to initiate 2FA setup',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return null;
    } catch (e) {
      isLoading.value = false;
      print('Error enabling 2FA: $e');
      controllerToast(
        'Error',
        'Failed to enable 2FA',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return null;
    }
  }

  /// Verify 2FA token to complete setup
  Future<bool> verify2FA({required String token}) async {
    try {
      isLoading.value = true;

      final result = await _authApiService.verify2FA(token: token);

      isLoading.value = false;

      if (result == "OK") {
        // Reload user data to get updated 2FA status
        await _loadUserData();

        controllerToast(
          'Success',
          '2FA enabled successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      controllerToast(
        'Error',
        'Invalid 2FA token. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      print('Error verifying 2FA: $e');
      return false;
    }
  }

  /// Disable 2FA
  Future<bool> disable2FA() async {
    try {
      isLoading.value = true;

      final result = await _authApiService.disable2FA();

      isLoading.value = false;

      if (result == "OK") {
        // Reload user data
        await _loadUserData();

        controllerToast(
          'Success',
          '2FA disabled successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      controllerToast(
        'Error',
        'Failed to disable 2FA',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      print('Error disabling 2FA: $e');
      return false;
    }
  }

  /// Login with 2FA
  Future<String> loginWith2FA({String? twoFactorToken}) async {
    print('🟢 AUTH CONTROLLER: loginWith2FA() method called');
    print('2FA token provided: ${twoFactorToken != null ? "YES" : "NO"}');
    // Clear previous errors
    clearLoginErrors();

    // Validate fields
    if (loginEmailController.text.trim().isEmpty) {
      loginEmailError.value = 'Please enter your email';
      return 'ERROR';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(loginEmailController.text.trim())) {
      loginEmailError.value = 'Please enter a valid email';
      return 'ERROR';
    }

    if (loginPasswordController.text.isEmpty) {
      loginPasswordError.value = 'Please enter your password';
      return 'ERROR';
    }

    // Show loading
    isLoading.value = true;

    final deviceInfo = await _deviceInfoWithFcm();

    // Call login with 2FA API
    final result = await _authApiService.loginWith2FA(
      email: loginEmailController.text.trim(),
      password: loginPasswordController.text,
      token: twoFactorToken,
      deviceInfo: deviceInfo,
    );

    // Hide loading
    isLoading.value = false;

    final status = result['status'] ?? 'ERROR';
    
    if (status == '2FA_REQUIRED') {
      // 2FA is required, return status to show 2FA field
      return '2FA_REQUIRED';
    } else if (status == 'OK') {
      await _syncFcmTokenAfterAuth();
      // Show success message
      controllerToast(
        'Success',
        'Welcome back!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );

      // Load user data
      await _loadUserData();

      // Navigate based on profile completion
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if profile is complete
      if (currentUser.value?.isProfileComplete ?? false) {
        // Profile complete, go to home
        Get.offAll(() => const BottomNavBar());
      } else {
        // Profile incomplete, go to complete profile
        Get.offAll(() => const CompleteProfile());
      }
      
      return 'OK';
    } else {
      // Login failed
      controllerToast(
        'Error',
        result['message'] ?? 'Login failed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
      
      return 'ERROR';
    }
  }

  /// Get 2FA status from current user
  bool get is2FAEnabled {
    return currentUser.value?.isTwoFactorEnabled ?? false;
  }

  // ============ CHANGE PASSWORD ============

  /// Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      final result = await _authApiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      isLoading.value = false;

      if (result == "OK") {
        controllerToast(
          'Success',
          'Password changed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      controllerToast(
        'Error',
        'Failed to change password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      print('Error changing password: $e');
      controllerToast(
        'Error',
        'Failed to change password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    }
  }

  // ============ DEVICE MANAGEMENT ============

  /// Get all user devices
  Future<List<Map<String, dynamic>>> getUserDevices() async {
    try {
      final currentDeviceId = await _deviceInfoService.getDeviceId();
      final devices = await _authApiService.getUserDevices(
        currentDeviceId: currentDeviceId,
      );
      return devices;
    } catch (e) {
      print('Error getting user devices: $e');
      return [];
    }
  }

  /// Logout from a specific device
  Future<bool> logoutDevice(String deviceId) async {
    try {
      isLoading.value = true;

      final result = await _authApiService.logoutDevice(deviceId);

      isLoading.value = false;

      if (result == "OK") {
        controllerToast(
          'Success',
          'Device logged out successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      controllerToast(
        'Error',
        'Failed to logout device',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      print('Error logging out device: $e');
      return false;
    }
  }

  /// Logout from all devices except current
  Future<bool> logoutAllDevices() async {
    try {
      isLoading.value = true;

      final currentDeviceId = await _deviceInfoService.getDeviceId();
      final result = await _authApiService.logoutAllDevices(
        currentDeviceId: currentDeviceId,
      );

      isLoading.value = false;

      if (result == "OK") {
        controllerToast(
          'Success',
          'All other devices logged out',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return true;
      }

      controllerToast(
        'Error',
        'Failed to logout all devices',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      print('Error logging out all devices: $e');
      return false;
    }
  }

  // ==================== Login History ====================

  /// Get login history
  Future<List<Map<String, dynamic>>> getLoginHistory({
    int? limit,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('📜 Getting login history...');
      final history = await _authApiService.getLoginHistory(
        limit: limit,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );
      print('✅ Login history retrieved: ${history.length} entries');
      return history;
    } catch (e) {
      print('❌ Error getting login history: $e');
      return [];
    }
  }

  /// Get login statistics
  Future<Map<String, dynamic>?> getLoginStatistics() async {
    try {
      print('📊 Getting login statistics...');
      final statistics = await _authApiService.getLoginStatistics();
      print('✅ Login statistics retrieved');
      return statistics;
    } catch (e) {
      print('❌ Error getting login statistics: $e');
      return null;
    }
  }
}
