import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';
import '../../../Services/auto_lock_service.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with TickerProviderStateMixin {
  final TextEditingController passwordController = TextEditingController();
  final AuthController authController = Get.find<AuthController>();
  final AutoLockService autoLockService = Get.find<AutoLockService>();
  
  bool isPasswordVisible = false;
  bool isLoading = false;
  String errorMessage = '';

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    passwordController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _authenticateWithPassword() async {
    if (passwordController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter your password';
      });
      _shakeController.forward(from: 0);
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    // Here we would normally verify password with backend
    // For now, we'll use a simple check
    // In production, you should verify with backend
    
    // Simulate password verification delay
    await Future.delayed(const Duration(seconds: 1));

    // For demo: any non-empty password unlocks
    // TODO: Implement actual password verification with backend
    
    setState(() {
      isLoading = false;
    });

    // Unlock the app
    autoLockService.unlock();
    Navigator.of(context).pop();
  }

  Future<void> _authenticateWithBiometric() async {
    if (!authController.isBiometricEnabled) {
      Get.snackbar(
        'Not Available',
        'Biometric authentication is not enabled',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    final biometricType = await authController.getBiometricDescription();
    final authenticated = await authController.authenticateWithBiometric(
      reason: 'Unlock app with $biometricType',
    );

    if (authenticated) {
      autoLockService.unlock();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Prevent back button
      child: Scaffold(
        backgroundColor: background.value,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_shakeAnimation.value * (_shakeController.status == AnimationStatus.forward ? 1 : -1), 0),
                    child: child,
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Lock Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor.value.withOpacity(0.1),
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        size: 50,
                        color: primaryColor.value,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Title
                    Text(
                      'App Locked',
                      style: TextStyle(
                        fontSize: 28,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w700,
                        color: darkGrey.value,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      'Enter your password to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: grey3.value,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // User Info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: primaryColor.value,
                            child: Text(
                              authController.currentUser.value?.displayName.substring(0, 1).toUpperCase() ?? 'U',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  authController.currentUser.value?.displayName ?? 'User',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w600,
                                    color: darkGrey.value,
                                  ),
                                ),
                                Text(
                                  authController.currentUser.value?.email ?? '',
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
                    ),

                    const SizedBox(height: 24),

                    // Password Field
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        filled: true,
                        fillColor: lightGrey.value,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.lock, color: primaryColor.value),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                            color: grey2.value,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                        errorText: errorMessage.isEmpty ? null : errorMessage,
                      ),
                      onSubmitted: (_) => _authenticateWithPassword(),
                    ),

                    const SizedBox(height: 24),

                    // Unlock Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _authenticateWithPassword,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: primaryColor.value,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Unlock',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: "Nunito Sans",
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Biometric Button (if enabled)
                    if (authController.isBiometricEnabled) ...[
                      Row(
                        children: [
                          Expanded(child: Divider(color: grey2.value)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR',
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
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _authenticateWithBiometric,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: primaryColor.value, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(Icons.fingerprint, color: primaryColor.value),
                          label: FutureBuilder<String>(
                            future: authController.getBiometricDescription(),
                            builder: (context, snapshot) {
                              final bioType = snapshot.data ?? 'Biometric';
                              return Text(
                                'Unlock with $bioType',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: "Nunito Sans",
                                  fontWeight: FontWeight.w600,
                                  color: primaryColor.value,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Info Text
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your app was locked due to inactivity',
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

