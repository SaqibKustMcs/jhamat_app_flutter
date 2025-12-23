import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  
  final AuthController authController = Get.find<AuthController>();

  bool isCurrentPasswordVisible = false;
  bool isNewPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  String currentPasswordError = '';
  String newPasswordError = '';
  String confirmPasswordError = '';

  // Password validation regex
  final RegExp lowerCase = RegExp(r'[a-z]');
  final RegExp upperCase = RegExp(r'[A-Z]');
  final RegExp number = RegExp(r'\d');
  final RegExp specialChar = RegExp(r'''[ !@#$%^&*()_+\-=\[\]{};:'\"\\|,.<>\/?]''');

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void clearErrors() {
    setState(() {
      currentPasswordError = '';
      newPasswordError = '';
      confirmPasswordError = '';
    });
  }

  bool validateFields() {
    clearErrors();
    bool isValid = true;

    // Validate current password
    if (currentPasswordController.text.isEmpty) {
      setState(() {
        currentPasswordError = 'Please enter your current password';
      });
      isValid = false;
    }

    // Validate new password
    if (newPasswordController.text.isEmpty) {
      setState(() {
        newPasswordError = 'Please enter your new password';
      });
      isValid = false;
    } else if (newPasswordController.text.length < 8) {
      setState(() {
        newPasswordError = 'Minimum 8 characters required';
      });
      isValid = false;
    } else if (!lowerCase.hasMatch(newPasswordController.text)) {
      setState(() {
        newPasswordError = 'Minimum 1 lowercase character required';
      });
      isValid = false;
    } else if (!upperCase.hasMatch(newPasswordController.text)) {
      setState(() {
        newPasswordError = 'Minimum 1 uppercase character required';
      });
      isValid = false;
    } else if (!number.hasMatch(newPasswordController.text)) {
      setState(() {
        newPasswordError = 'Minimum 1 digit required';
      });
      isValid = false;
    } else if (!specialChar.hasMatch(newPasswordController.text)) {
      setState(() {
        newPasswordError = 'Minimum 1 special character required';
      });
      isValid = false;
    }

    // Validate confirm password
    if (confirmPasswordController.text.isEmpty) {
      setState(() {
        confirmPasswordError = 'Please confirm your new password';
      });
      isValid = false;
    } else if (newPasswordController.text != confirmPasswordController.text) {
      setState(() {
        confirmPasswordError = 'Passwords do not match';
      });
      isValid = false;
    }

    // Check if new password is same as current
    if (currentPasswordController.text == newPasswordController.text) {
      setState(() {
        newPasswordError = 'New password must be different from current password';
      });
      isValid = false;
    }

    return isValid;
  }

  Future<void> handleChangePassword() async {
    if (!validateFields()) {
      return;
    }

    final success = await authController.changePassword(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
    );

    if (success) {
      // Clear fields
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      
      // Navigate back
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: darkGrey.value),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Change Password',
          style: TextStyle(
            fontSize: 20,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your password must be at least 8 characters with uppercase, lowercase, number, and special character.',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Current Password Field
            Text(
              'Current Password',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: currentPasswordController,
              obscureText: !isCurrentPasswordVisible,
              decoration: InputDecoration(
                hintText: 'Enter current password',
                filled: true,
                fillColor: lightGrey.value,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.lock_outline, color: primaryColor.value),
                suffixIcon: IconButton(
                  icon: Icon(
                    isCurrentPasswordVisible ? Icons.visibility_off : Icons.visibility,
                    color: grey2.value,
                  ),
                  onPressed: () {
                    setState(() {
                      isCurrentPasswordVisible = !isCurrentPasswordVisible;
                    });
                  },
                ),
                errorText: currentPasswordError.isEmpty ? null : currentPasswordError,
              ),
              onChanged: (_) => clearErrors(),
            ),

            const SizedBox(height: 24),

            // New Password Field
            Text(
              'New Password',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newPasswordController,
              obscureText: !isNewPasswordVisible,
              decoration: InputDecoration(
                hintText: 'Enter new password',
                filled: true,
                fillColor: lightGrey.value,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.lock, color: primaryColor.value),
                suffixIcon: IconButton(
                  icon: Icon(
                    isNewPasswordVisible ? Icons.visibility_off : Icons.visibility,
                    color: grey2.value,
                  ),
                  onPressed: () {
                    setState(() {
                      isNewPasswordVisible = !isNewPasswordVisible;
                    });
                  },
                ),
                errorText: newPasswordError.isEmpty ? null : newPasswordError,
              ),
              onChanged: (_) => clearErrors(),
            ),

            const SizedBox(height: 24),

            // Confirm Password Field
            Text(
              'Confirm New Password',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmPasswordController,
              obscureText: !isConfirmPasswordVisible,
              decoration: InputDecoration(
                hintText: 'Confirm new password',
                filled: true,
                fillColor: lightGrey.value,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.lock_outline, color: primaryColor.value),
                suffixIcon: IconButton(
                  icon: Icon(
                    isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                    color: grey2.value,
                  ),
                  onPressed: () {
                    setState(() {
                      isConfirmPasswordVisible = !isConfirmPasswordVisible;
                    });
                  },
                ),
                errorText: confirmPasswordError.isEmpty ? null : confirmPasswordError,
              ),
              onChanged: (_) => clearErrors(),
            ),

            const SizedBox(height: 32),

            // Password Requirements
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Password Requirements:',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRequirement('At least 8 characters', newPasswordController.text.length >= 8),
                  _buildRequirement('One lowercase letter', lowerCase.hasMatch(newPasswordController.text)),
                  _buildRequirement('One uppercase letter', upperCase.hasMatch(newPasswordController.text)),
                  _buildRequirement('One number', number.hasMatch(newPasswordController.text)),
                  _buildRequirement('One special character', specialChar.hasMatch(newPasswordController.text)),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Change Password Button
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authController.isLoading.value ? null : handleChangePassword,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: primaryColor.value,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: authController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Change Password',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirement(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: 18,
            color: isMet ? Colors.green : grey2.value,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w400,
              color: isMet ? Colors.green : grey2.value,
            ),
          ),
        ],
      ),
    );
  }
}

