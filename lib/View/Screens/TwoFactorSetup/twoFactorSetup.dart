import 'dart:convert';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pinput/pinput.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';

class TwoFactorSetup extends StatefulWidget {
  final Map<String, dynamic> qrData;

  const TwoFactorSetup({
    super.key,
    required this.qrData,
  });

  @override
  State<TwoFactorSetup> createState() => _TwoFactorSetupState();
}

class _TwoFactorSetupState extends State<TwoFactorSetup> {
  final TextEditingController tokenController = TextEditingController();
  final AuthController authController = Get.find<AuthController>();
  int currentStep = 0;

  @override
  void dispose() {
    tokenController.dispose();
    super.dispose();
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
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Setup Two-Factor Authentication',
          style: TextStyle(
            fontSize: 18,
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
            // Progress Indicator
            _buildProgressIndicator(),

            const SizedBox(height: 30),

            // Step Content
            if (currentStep == 0) _buildStep1() else _buildStep2(),

            const SizedBox(height: 30),

            // Navigation Buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: [
        _buildStepCircle(1, currentStep >= 0),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep >= 1 ? primaryColor.value : lightGrey.value,
          ),
        ),
        _buildStepCircle(2, currentStep >= 1),
      ],
    );
  }

  Widget _buildStepCircle(int step, bool isActive) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? primaryColor.value : lightGrey.value,
      ),
      child: Center(
        child: Text(
          '$step',
          style: TextStyle(
            fontSize: 16,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 1: Scan QR Code',
          style: TextStyle(
            fontSize: 22,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Use Google Authenticator or any TOTP authenticator app to scan this QR code.',
          style: TextStyle(
            fontSize: 15,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey3.value,
          ),
        ),
        const SizedBox(height: 30),

        // QR Code
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: widget.qrData['qrCode'] != null
                ? Image.memory(
                    _base64ToImage(widget.qrData['qrCode']),
                    width: 250,
                    height: 250,
                  )
                : QrImageView(
                    data: widget.qrData['otpauthUrl'] ?? '',
                    version: QrVersions.auto,
                    size: 250,
                  ),
          ),
        ),

        const SizedBox(height: 30),

        // Manual Entry Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: lightGrey.value,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: primaryColor.value, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Can\'t scan QR code?',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Enter this code manually:',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w400,
                  color: grey3.value,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.qrData['manualEntryKey'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: "Courier",
                          fontWeight: FontWeight.w600,
                          color: darkGrey.value,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: widget.qrData['manualEntryKey'] ?? ''),
                      );
                      controllerToast(
                        'Copied',
                        'Manual entry key copied to clipboard',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green.shade400,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2),
                        margin: const EdgeInsets.all(10),
                      );
                    },
                    icon: Icon(Icons.copy, color: primaryColor.value),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Instructions
        _buildInstructionCard(
          icon: Icons.download,
          title: 'Download Authenticator App',
          description: 'Get Google Authenticator from App Store or Play Store',
        ),
        const SizedBox(height: 12),
        _buildInstructionCard(
          icon: Icons.qr_code_scanner,
          title: 'Scan QR Code',
          description: 'Open the app and scan the QR code above',
        ),
        const SizedBox(height: 12),
        _buildInstructionCard(
          icon: Icons.verified_user,
          title: 'Verify Setup',
          description: 'Enter the 6-digit code to complete setup',
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2: Verify Code',
          style: TextStyle(
            fontSize: 22,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Enter the 6-digit code from your authenticator app to complete the setup.',
          style: TextStyle(
            fontSize: 15,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey3.value,
          ),
        ),
        const SizedBox(height: 40),

        // PIN Input
        Center(
          child: Pinput(
            controller: tokenController,
            length: 6,
            autofocus: true,
            defaultPinTheme: PinTheme(
              width: 50,
              height: 60,
              textStyle: TextStyle(
                fontSize: 20,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: grey2.value.withOpacity(0.3)),
              ),
            ),
            focusedPinTheme: PinTheme(
              width: 50,
              height: 60,
              textStyle: TextStyle(
                fontSize: 20,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryColor.value, width: 2),
              ),
            ),
            onCompleted: (pin) {
              _verifyToken();
            },
          ),
        ),

        const SizedBox(height: 30),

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
              Icon(Icons.info, color: Colors.blue.shade700, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'The code changes every 30 seconds. Make sure to enter the current code.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w400,
                    color: Colors.blue.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lightGrey.value),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor.value.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryColor.value, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w600,
                    color: darkGrey.value,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w400,
                    color: grey2.value,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (currentStep == 1)
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  currentStep = 0;
                });
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: primaryColor.value),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Back',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: primaryColor.value,
                ),
              ),
            ),
          ),
        if (currentStep == 1) const SizedBox(width: 12),
        Expanded(
          child: Obx(
            () => ElevatedButton(
              onPressed: authController.isLoading.value
                  ? null
                  : () {
                      if (currentStep == 0) {
                        setState(() {
                          currentStep = 1;
                        });
                      } else {
                        _verifyToken();
                      }
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: primaryColor.value,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: authController.isLoading.value
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      currentStep == 0 ? 'Next' : 'Verify & Enable',
                      style: const TextStyle(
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
    );
  }

  Future<void> _verifyToken() async {
    if (tokenController.text.length != 6) {
      controllerToast(
        'Invalid Code',
        'Please enter a 6-digit code',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final success = await authController.verify2FA(token: tokenController.text);

    if (success) {
      // Close this screen and return to security settings
      Get.back(result: true);
    }
  }

  Uint8List _base64ToImage(String base64String) {
    // Remove data:image/png;base64, prefix if present
    final base64Data = base64String.split(',').last;
    return base64Decode(base64Data);
  }
}

