import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/bottomNavBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shown after splash when the user has a valid session and biometric login is enabled.
/// Successful device authentication navigates to the main app.
class BiometricGateScreen extends StatefulWidget {
  const BiometricGateScreen({super.key});

  @override
  State<BiometricGateScreen> createState() => _BiometricGateScreenState();
}

class _BiometricGateScreenState extends State<BiometricGateScreen> {
  final AuthController authController = Get.find<AuthController>();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final biometricType = await authController.getBiometricDescription();
    final ok = await authController.authenticateWithBiometric(
      reason: 'Unlock with $biometricType',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Get.offAll(() => const BottomNavBar(), transition: Transition.fadeIn);
    }
  }

  Future<void> _signOut() async {
    await authController.logout();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: background.value,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.fingerprint, size: 80, color: primaryColor.value),
                const SizedBox(height: 24),
                FutureBuilder<String>(
                  future: authController.getBiometricDescription(),
                  builder: (context, snap) {
                    final label = snap.data ?? 'Biometric';
                    return Text(
                      'Unlock with $label',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: primaryColor.value,
                        fontFamily: 'Nunito Sans',
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  "Confirm it's you to continue.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor.value,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _busy ? null : _unlock,
                    child: _busy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Try again',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : _signOut,
                  child: const Text(
                    'Sign in with another account',
                    style: TextStyle(fontFamily: 'Nunito Sans'),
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
