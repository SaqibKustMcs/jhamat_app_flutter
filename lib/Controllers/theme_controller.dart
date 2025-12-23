import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/colors.dart' as app_colors;

/// Theme Controller manages the app's theme (Light, Dark, System)
class ThemeController extends GetxController {
  // Observable theme mode
  var themeMode = ThemeMode.system.obs;
  var selectedTheme = 'System'.obs; // 'Light', 'Dark', 'System'
  
  // Observable for current brightness (used to track system theme)
  var currentBrightness = Brightness.light.obs;
  
  @override
  void onInit() {
    super.onInit();
    _loadThemeFromPrefs();
    _listenToSystemBrightness();
  }
  
  /// Load theme preference from SharedPreferences
  Future<void> _loadThemeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString('selected_theme') ?? 'System';
      
      selectedTheme.value = savedTheme;
      _applyThemeMode(savedTheme);
      
      print('🎨 Theme loaded: $savedTheme');
    } catch (e) {
      print('Error loading theme: $e');
    }
  }
  
  /// Listen to system brightness changes
  void _listenToSystemBrightness() {
    final window = SchedulerBinding.instance.platformDispatcher;
    window.onPlatformBrightnessChanged = () {
      final brightness = window.platformBrightness;
      currentBrightness.value = brightness;
      
      // If theme is set to system, update colors accordingly
      if (selectedTheme.value == 'System') {
        _updateColorsForBrightness(brightness);
      }
      
      print('🌓 System brightness changed: $brightness');
    };
    
    // Set initial brightness
    currentBrightness.value = window.platformBrightness;
  }
  
  /// Apply theme mode based on selection
  void _applyThemeMode(String theme) {
    switch (theme) {
      case 'Light':
        themeMode.value = ThemeMode.light;
        _updateColorsForBrightness(Brightness.light);
        break;
      case 'Dark':
        themeMode.value = ThemeMode.dark;
        _updateColorsForBrightness(Brightness.dark);
        break;
      case 'System':
      default:
        themeMode.value = ThemeMode.system;
        _updateColorsForBrightness(currentBrightness.value);
        break;
    }
  }
  
  /// Update app colors based on brightness
  void _updateColorsForBrightness(Brightness brightness) {
    if (brightness == Brightness.dark) {
      _applyDarkTheme();
    } else {
      _applyLightTheme();
    }
  }
  
  /// Apply light theme colors
  void _applyLightTheme() {
    app_colors.primaryColor.value = const Color(0xffe82643);
    app_colors.textHeadingColor.value = const Color(0xff2D2E4A);
    app_colors.hintColor.value = const Color(0xffA7A6B4);
    app_colors.lightGrey.value = const Color(0xFFF5F5F5);
    app_colors.grey2.value = const Color(0xFFA7A6B4);
    app_colors.grey3.value = const Color(0xFF676767);
    app_colors.darkGrey.value = const Color(0xFF2D2E4A);
    app_colors.background.value = const Color(0xFFFFFFFF);
    app_colors.primaryBackgroundColor.value = const Color(0xFFEF643F);
    app_colors.primaryColorDull.value = const Color(0xFF0C9D7D);
    app_colors.dividerColor.value = const Color(0xFFF2F2F2);
    app_colors.headingColor.value = const Color(0xFF030319);
    app_colors.labelColor.value = const Color(0xFF8F92A1);
    app_colors.dashLabelColor.value = const Color(0xFFB4B6DB);
    app_colors.dashBtnColor.value = const Color(0xFF292E9A);
    app_colors.inputFieldTextColor.value = const Color(0xFF0F001C);
    app_colors.inputFieldBackgroundColor.value = const Color(0xFFFAFAFA);
    app_colors.listCardColor.value = const Color(0xFFFAFAFA);
    app_colors.appBarColor.value = const Color(0xff462D81);
    app_colors.chatBoxBg.value = const Color(0xffF8F8F8);
    app_colors.cardColor.value = const Color(0xFFFFFFFF);
    app_colors.greenCardColor.value = const Color(0xFF39B171);
    app_colors.redCardColor.value = const Color(0xFFF16464);
    app_colors.bgCintainerColor.value = const Color(0xff27C19F);
    app_colors.bg2CintainerColor.value = const Color(0xffFED5D5);
    app_colors.iconUpColor.value = const Color(0xffE34446);
    app_colors.iconDownColor.value = const Color(0xff0C9D7D);
    app_colors.borderColor.value = const Color(0xFFF5F5F5);
    app_colors.grey1.value = const Color(0xFFE0E0E0);
    app_colors.yellowColor.value = const Color(0xFFFFC107);
    app_colors.primaryColorOpacity.value = const Color(0xFFEF643F).withOpacity(0.3);
    
    app_colors.appShadow.value = [
      BoxShadow(
        color: const Color.fromRGBO(155, 155, 155, 15).withOpacity(0.15),
        spreadRadius: 5,
        blurRadius: 7,
        offset: const Offset(0, 3),
      ),
    ];
    
    app_colors.homeCardBgShadow.value = [
      const BoxShadow(
        color: Color(0x00000000),
        offset: Offset(0.0, 4.0),
        blurRadius: 20.0,
      )
    ];
    
    print('☀️ Light theme applied');
  }
  
  /// Apply dark theme colors
  void _applyDarkTheme() {
    // Dark theme color palette
    app_colors.primaryColor.value = const Color(0xffFF4D6D); // Slightly lighter primary
    app_colors.textHeadingColor.value = const Color(0xFFE8E8F0); // Light text
    app_colors.hintColor.value = const Color(0xFF8B8B9A); // Medium grey
    app_colors.lightGrey.value = const Color(0xFF2A2A3E); // Dark grey
    app_colors.grey2.value = const Color(0xFF8B8B9A); // Medium grey
    app_colors.grey3.value = const Color(0xFFB0B0BE); // Light grey
    app_colors.darkGrey.value = const Color(0xFFE8E8F0); // Light for text
    app_colors.background.value = const Color(0xFF1A1A2E); // Dark background
    app_colors.primaryBackgroundColor.value = const Color(0xFFFF6B4A); // Lighter orange
    app_colors.primaryColorDull.value = const Color(0xFF10C49F); // Lighter teal
    app_colors.dividerColor.value = const Color(0xFF2A2A3E); // Dark divider
    app_colors.headingColor.value = const Color(0xFFFFFFFF); // White
    app_colors.labelColor.value = const Color(0xFF9B9BAA); // Light grey
    app_colors.dashLabelColor.value = const Color(0xFF7070A0); // Muted blue
    app_colors.dashBtnColor.value = const Color(0xFF4A4EE8); // Bright blue
    app_colors.inputFieldTextColor.value = const Color(0xFFFFFFFF); // White text
    app_colors.inputFieldBackgroundColor.value = const Color(0xFF252538); // Dark input bg
    app_colors.listCardColor.value = const Color(0xFF252538); // Dark card
    app_colors.appBarColor.value = const Color(0xFF2A2A3E); // Dark app bar
    app_colors.chatBoxBg.value = const Color(0xFF252538); // Dark chat bg
    app_colors.cardColor.value = const Color(0xFF252538); // Dark card
    app_colors.greenCardColor.value = const Color(0xFF4BD396); // Bright green
    app_colors.redCardColor.value = const Color(0xFFFF6B8A); // Bright red
    app_colors.bgCintainerColor.value = const Color(0xFF32E5BC); // Bright teal
    app_colors.bg2CintainerColor.value = const Color(0xFF4A2E3E); // Dark red bg
    app_colors.iconUpColor.value = const Color(0xFFFF5A5A); // Bright red
    app_colors.iconDownColor.value = const Color(0xFF10C49F); // Bright teal
    app_colors.borderColor.value = const Color(0xFF2A2A3E); // Dark border
    app_colors.grey1.value = const Color(0xFF3A3A4E); // Dark grey
    app_colors.yellowColor.value = const Color(0xFFFFD54F); // Bright yellow
    app_colors.primaryColorOpacity.value = const Color(0xFFFF6B4A).withOpacity(0.3);
    
    app_colors.appShadow.value = [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        spreadRadius: 5,
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ];
    
    app_colors.homeCardBgShadow.value = [
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        offset: const Offset(0.0, 4.0),
        blurRadius: 20.0,
      )
    ];
    
    print('🌙 Dark theme applied');
  }
  
  /// Change theme and save preference
  Future<void> changeTheme(String theme) async {
    try {
      selectedTheme.value = theme;
      _applyThemeMode(theme);
      
      // Save to preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_theme', theme);
      await prefs.setBool('dark_mode', theme == 'Dark');
      
      // Show feedback
      Get.snackbar(
        'Theme Changed',
        'Theme set to $theme',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: app_colors.primaryColor.value,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      
      print('🎨 Theme changed to: $theme');
    } catch (e) {
      print('Error changing theme: $e');
    }
  }
  
  /// Get current theme as string
  String get currentTheme => selectedTheme.value;
  
  /// Check if dark mode is active
  bool get isDarkMode {
    if (selectedTheme.value == 'System') {
      return currentBrightness.value == Brightness.dark;
    }
    return selectedTheme.value == 'Dark';
  }
  
  /// Check if light mode is active
  bool get isLightMode {
    if (selectedTheme.value == 'System') {
      return currentBrightness.value == Brightness.light;
    }
    return selectedTheme.value == 'Light';
  }
}

