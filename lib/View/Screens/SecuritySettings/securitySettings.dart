import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_switch/flutter_switch.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';
import '../../../Services/auto_lock_service.dart';
import '../TwoFactorSetup/twoFactorSetup.dart';
import '../ChangePassword/changePassword.dart';
import '../ManageDevices/manageDevices.dart';
import '../LoginHistory/loginHistory.dart';

class SecuritySettings extends StatefulWidget {
  const SecuritySettings({super.key});

  @override
  State<SecuritySettings> createState() => _SecuritySettingsState();
}

class _SecuritySettingsState extends State<SecuritySettings> {
  bool isBiometricEnabled = false;
  bool is2FAEnabled = false;
  bool isDarkMode = false;
  bool isNotificationEnabled = true;
  bool isLocationEnabled = false;
  bool isAutoLockEnabled = true;
  String selectedTheme = 'System';
  String biometricType = 'Biometric';
  bool isBiometricAvailable = false;

  late AuthController authController;
  late AutoLockService autoLockService;

  @override
  void initState() {
    super.initState();
    // Initialize auth controller
    if (Get.isRegistered<AuthController>()) {
      authController = Get.find<AuthController>();
    } else {
      authController = Get.put(AuthController());
    }
    // Initialize auto-lock service
    if (Get.isRegistered<AutoLockService>()) {
      autoLockService = Get.find<AutoLockService>();
    } else {
      autoLockService = Get.put(AutoLockService());
    }
    _loadSettings();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await authController.isBiometricAvailable();
      final biometricDesc = await authController.getBiometricDescription();
      
      setState(() {
        isBiometricAvailable = isAvailable;
        biometricType = biometricDesc;
      });
      
      print('📱 Biometric available: $isAvailable, Type: $biometricDesc');
    } catch (e) {
      print('Error checking biometric availability: $e');
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get biometric status from backend (via user model)
    final backendBiometricStatus = authController.isBiometricEnabled;
    
    setState(() {
      isBiometricEnabled = backendBiometricStatus;
      is2FAEnabled = authController.currentUser.value?.isTwoFactorEnabled ?? false;
      isDarkMode = prefs.getBool('dark_mode') ?? false;
      isNotificationEnabled = prefs.getBool('notification_enabled') ?? true;
      isLocationEnabled = prefs.getBool('location_enabled') ?? false;
      isAutoLockEnabled = autoLockService.isAutoLockEnabled.value;
      selectedTheme = prefs.getString('selected_theme') ?? 'System';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  void _showThemeBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Theme',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w700,
                  color: darkGrey.value,
                ),
              ),
              SizedBox(height: 20),
              _buildThemeOption('Light Mode', Icons.light_mode, 'Light'),
              SizedBox(height: 10),
              _buildThemeOption('Dark Mode', Icons.dark_mode, 'Dark'),
              SizedBox(height: 10),
              _buildThemeOption('System Default', Icons.brightness_auto, 'System'),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(String title, IconData icon, String value) {
    bool isSelected = selectedTheme == value;
    return InkWell(
      onTap: () {
        setState(() {
          selectedTheme = value;
          isDarkMode = value == 'Dark';
        });
        _saveSetting('selected_theme', value);
        _saveSetting('dark_mode', value == 'Dark');
        Navigator.pop(context);
        
        // Show a toast message
        Get.snackbar(
          'Theme Changed',
          'Theme set to $title',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: primaryColor.value,
          colorText: Colors.white,
          duration: Duration(seconds: 2),
          margin: EdgeInsets.all(16),
          borderRadius: 12,
        );
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.value.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryColor.value : lightGrey.value,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor.value : lightGrey.value,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : darkGrey.value,
                size: 20,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: "Nunito Sans",
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: darkGrey.value,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor.value,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _showBiometricSetupDialog() async {
    if (!isBiometricAvailable) {
      Get.snackbar(
        'Not Available',
        'Biometric authentication is not available on this device',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        margin: EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.fingerprint, color: primaryColor.value, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Enable $biometricType',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w700,
                    color: darkGrey.value,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Enable $biometricType authentication to secure your account and make login faster.',
            style: TextStyle(
              fontSize: 15,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w400,
              color: grey3.value,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: grey3.value,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                // Show loading
                Get.dialog(
                  Center(child: CircularProgressIndicator(color: primaryColor.value)),
                  barrierDismissible: false,
                );
                
                // Enable biometric
                final success = await authController.enableBiometric();
                
                // Hide loading
                Get.back();
                
                if (success) {
                  setState(() {
                    isBiometricEnabled = true;
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor.value,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Enable',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _enable2FASetup() async {
    // Show loading
    Get.dialog(
      Center(child: CircularProgressIndicator(color: primaryColor.value)),
      barrierDismissible: false,
    );

    // Call backend to get QR code
    final qrData = await authController.enable2FA();

    // Hide loading
    Get.back();

    if (qrData != null) {
      // Navigate to 2FA setup screen
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TwoFactorSetup(qrData: qrData),
        ),
      );

      // If setup was successful, reload settings
      if (result == true) {
        await _loadSettings();
      }
    }
  }

  void _show2FADisableDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Disable 2FA',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w700,
                    color: darkGrey.value,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to disable two-factor authentication? This will reduce the security of your account.',
            style: TextStyle(
              fontSize: 15,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w400,
              color: grey3.value,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: grey3.value,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();

                // Show loading
                Get.dialog(
                  Center(child: CircularProgressIndicator(color: primaryColor.value)),
                  barrierDismissible: false,
                );

                // Disable 2FA
                final success = await authController.disable2FA();

                // Hide loading
                Get.back();

                if (success) {
                  setState(() {
                    is2FAEnabled = false;
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Disable',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: BoxDecoration(
                color: background.value,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: lightGrey.value,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: darkGrey.value,
                        size: 18,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Security Settings",
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w700,
                        color: darkGrey.value,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.shield_outlined,
                    color: primaryColor.value,
                    size: 28,
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Authentication Section
                  _buildSectionTitle('Authentication'),
                  SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.fingerprint,
                    title: 'Biometric Authentication',
                    subtitle: isBiometricAvailable 
                        ? 'Use $biometricType to login'
                        : 'Not available on this device',
                    value: isBiometricEnabled,
                    onChanged: isBiometricAvailable 
                        ? (value) async {
                            if (!value) {
                              // Disable biometric
                              Get.dialog(
                                Center(child: CircularProgressIndicator(color: primaryColor.value)),
                                barrierDismissible: false,
                              );
                              
                              final success = await authController.disableBiometric();
                              
                              Get.back(); // Close loading
                              
                              if (success) {
                                setState(() {
                                  isBiometricEnabled = false;
                                });
                              }
                            } else {
                              // Enable biometric
                              _showBiometricSetupDialog();
                            }
                          }
                        : null, // Disable toggle if not available
                  ),
                  SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.security,
                    title: 'Two-Factor Authentication',
                    subtitle: 'Add an extra layer of security with TOTP',
                    value: is2FAEnabled,
                    onChanged: (value) async {
                      if (!value) {
                        // Disable 2FA
                        _show2FADisableDialog();
                      } else {
                        // Enable 2FA
                        await _enable2FASetup();
                      }
                    },
                  ),
                  SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.lock_clock,
                    title: 'Auto-Lock',
                    subtitle: isAutoLockEnabled 
                        ? 'Lock after ${autoLockService.getTimeoutLabel().toLowerCase()}'
                        : 'Disabled',
                    value: isAutoLockEnabled,
                    onChanged: (value) async {
                      await autoLockService.setAutoLockEnabled(value);
                      setState(() {
                        isAutoLockEnabled = value;
                      });
                    },
                  ),
                  if (isAutoLockEnabled) ...[
                    SizedBox(height: 12),
                    _buildAutoLockTimeoutCard(),
                  ],

                  SizedBox(height: 24),

                  // Appearance Section
                  _buildSectionTitle('Appearance'),
                  SizedBox(height: 12),
                  InkWell(
                    onTap: _showThemeBottomSheet,
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: background.value,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: lightGrey.value.withOpacity(0.5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: primaryColor.value.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              selectedTheme == 'Light'
                                  ? Icons.light_mode
                                  : selectedTheme == 'Dark'
                                      ? Icons.dark_mode
                                      : Icons.brightness_auto,
                              color: primaryColor.value,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Theme Mode',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w600,
                                    color: grey3.value,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  selectedTheme,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w400,
                                    color: grey2.value,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: grey2.value,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Privacy Section
                  _buildSectionTitle('Privacy'),
                  SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.notifications_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Receive notifications about your orders',
                    value: isNotificationEnabled,
                    onChanged: (value) {
                      setState(() {
                        isNotificationEnabled = value;
                      });
                      _saveSetting('notification_enabled', value);
                    },
                  ),
                  SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.location_on_outlined,
                    title: 'Location Services',
                    subtitle: 'Allow app to access your location',
                    value: isLocationEnabled,
                    onChanged: (value) {
                      setState(() {
                        isLocationEnabled = value;
                      });
                      _saveSetting('location_enabled', value);
                    },
                  ),

                  SizedBox(height: 24),

                  // Additional Options
                  _buildSectionTitle('Additional Settings'),
                  SizedBox(height: 12),
                  _buildActionCard(
                    icon: Icons.key,
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChangePasswordScreen(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12),
                  _buildActionCard(
                    icon: Icons.devices,
                    title: 'Manage Devices',
                    subtitle: 'View and manage logged-in devices',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ManageDevicesScreen(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12),
                  _buildActionCard(
                    icon: Icons.history,
                    title: 'Login History',
                    subtitle: 'View your recent login activities',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginHistoryScreen(),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontFamily: "Nunito Sans",
        fontWeight: FontWeight.w700,
        color: darkGrey.value,
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool)? onChanged,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background.value,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: lightGrey.value.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: primaryColor.value.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryColor.value, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w600,
                    color: grey3.value,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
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
          FlutterSwitch(
            width: 50.0,
            height: 28.0,
            toggleSize: 22.0,
            value: value,
            borderRadius: 30.0,
            padding: 3.0,
            activeColor: onChanged == null ? grey2.value : primaryColor.value,
            inactiveColor: lightGrey.value,
            disabled: onChanged == null,
            onToggle: onChanged ?? (_) {},
          ),
        ],
      ),
    );
  }

  Widget _buildAutoLockTimeoutCard() {
    return InkWell(
      onTap: _showAutoLockTimeoutDialog,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: lightGrey.value.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: primaryColor.value.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.timer, color: primaryColor.value, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lock Timeout',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: grey3.value,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    autoLockService.getTimeoutLabel(),
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w400,
                      color: primaryColor.value,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: grey2.value,
            ),
          ],
        ),
      ),
    );
  }

  void _showAutoLockTimeoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Auto-Lock Timeout',
            style: TextStyle(
              fontSize: 20,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w700,
              color: darkGrey.value,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: AutoLockService.getTimeoutOptions().map((option) {
              final isSelected = autoLockService.autoLockTimeout.value == option['value'];
              return InkWell(
                onTap: () async {
                  await autoLockService.setAutoLockTimeout(option['value']);
                  setState(() {});
                  Navigator.pop(context);
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  margin: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor.value.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? primaryColor.value : lightGrey.value,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: isSelected ? primaryColor.value : grey2.value,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option['label'],
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: "Nunito Sans",
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? primaryColor.value : darkGrey.value,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: primaryColor.value,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: lightGrey.value.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: primaryColor.value.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor.value, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: grey3.value,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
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
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: grey2.value,
            ),
          ],
        ),
      ),
    );
  }
}

