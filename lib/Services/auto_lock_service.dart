import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

/// AutoLockService - Handles automatic app locking based on inactivity
class AutoLockService extends GetxService {
  // Observable state
  final RxBool isLocked = false.obs;
  final RxBool isAutoLockEnabled = true.obs;
  final RxInt autoLockTimeout = 5.obs; // in minutes
  
  Timer? _inactivityTimer;
  DateTime? _lastActivityTime;
  AppLifecycleState? _currentLifecycleState;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _setupLifecycleListener();
  }

  @override
  void onClose() {
    _inactivityTimer?.cancel();
    super.onClose();
  }

  /// Load auto-lock settings from storage
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isAutoLockEnabled.value = prefs.getBool('auto_lock_enabled') ?? true;
      autoLockTimeout.value = prefs.getInt('auto_lock_timeout') ?? 5;
      
      print('📱 Auto-lock settings loaded: enabled=${isAutoLockEnabled.value}, timeout=${autoLockTimeout.value}min');
    } catch (e) {
      print('Error loading auto-lock settings: $e');
    }
  }

  /// Save auto-lock enabled/disabled state
  Future<void> setAutoLockEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_lock_enabled', enabled);
      isAutoLockEnabled.value = enabled;
      
      if (enabled) {
        _startInactivityTimer();
      } else {
        _cancelInactivityTimer();
        unlock(); // Unlock if disabled
      }
      
      print('📱 Auto-lock ${enabled ? "enabled" : "disabled"}');
    } catch (e) {
      print('Error setting auto-lock enabled: $e');
    }
  }

  /// Save auto-lock timeout
  Future<void> setAutoLockTimeout(int minutes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('auto_lock_timeout', minutes);
      autoLockTimeout.value = minutes;
      
      // Restart timer with new timeout
      if (isAutoLockEnabled.value && !isLocked.value) {
        _startInactivityTimer();
      }
      
      print('📱 Auto-lock timeout set to $minutes minutes');
    } catch (e) {
      print('Error setting auto-lock timeout: $e');
    }
  }

  /// Setup app lifecycle listener
  void _setupLifecycleListener() {
    WidgetsBinding.instance.addObserver(_AppLifecycleObserver(this));
  }

  /// Handle app lifecycle changes
  void _handleLifecycleChange(AppLifecycleState state) {
    _currentLifecycleState = state;
    
    print('📱 App lifecycle changed: $state');
    
    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        // App went to background
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Handle app resumed (came to foreground)
  void _handleAppResumed() {
    if (!isAutoLockEnabled.value) return;

    // Check if we should lock based on time away
    if (_lastActivityTime != null) {
      final inactiveMinutes = DateTime.now().difference(_lastActivityTime!).inMinutes;
      
      print('📱 App resumed after $inactiveMinutes minutes');
      
      if (inactiveMinutes >= autoLockTimeout.value) {
        lock();
      } else {
        // Resume inactivity timer
        _startInactivityTimer();
      }
    } else {
      _startInactivityTimer();
    }
  }

  /// Handle app paused (went to background)
  void _handleAppPaused() {
    if (!isAutoLockEnabled.value) return;

    _lastActivityTime = DateTime.now();
    _cancelInactivityTimer();
    
    print('📱 App paused at ${_lastActivityTime}');
  }

  /// Start inactivity timer
  void _startInactivityTimer() {
    _cancelInactivityTimer();
    
    if (!isAutoLockEnabled.value || autoLockTimeout.value == 0) return;

    _lastActivityTime = DateTime.now();
    
    final timeoutDuration = Duration(minutes: autoLockTimeout.value);
    
    _inactivityTimer = Timer(timeoutDuration, () {
      print('⏱️ Inactivity timeout reached');
      lock();
    });
    
    print('⏱️ Inactivity timer started: ${autoLockTimeout.value} minutes');
  }

  /// Cancel inactivity timer
  void _cancelInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  /// Record user activity (reset inactivity timer)
  void recordActivity() {
    if (!isAutoLockEnabled.value || isLocked.value) return;
    
    _lastActivityTime = DateTime.now();
    _startInactivityTimer(); // Restart timer
  }

  /// Lock the app
  void lock() {
    if (isLocked.value) return; // Already locked
    
    isLocked.value = true;
    _cancelInactivityTimer();
    
    print('🔒 App locked');
    
    // Navigate to lock screen
    _showLockScreen();
  }

  /// Unlock the app
  void unlock() {
    isLocked.value = false;
    _startInactivityTimer();
    
    print('🔓 App unlocked');
  }

  /// Show lock screen
  void _showLockScreen() {
    // Navigate to lock screen
    // This will be handled by the main app to show lock overlay
    // We just set the isLocked flag and the UI will react
  }

  /// Check if app should be locked (for manual checks)
  bool shouldLock() {
    if (!isAutoLockEnabled.value) return false;
    if (_lastActivityTime == null) return false;
    
    final inactiveMinutes = DateTime.now().difference(_lastActivityTime!).inMinutes;
    return inactiveMinutes >= autoLockTimeout.value;
  }

  /// Get timeout options (in minutes)
  static List<Map<String, dynamic>> getTimeoutOptions() {
    return [
      {'label': 'Immediately', 'value': 0},
      {'label': '1 minute', 'value': 1},
      {'label': '5 minutes', 'value': 5},
      {'label': '15 minutes', 'value': 15},
      {'label': '30 minutes', 'value': 30},
      {'label': 'Never', 'value': -1},
    ];
  }

  /// Get timeout label
  String getTimeoutLabel() {
    final options = getTimeoutOptions();
    final option = options.firstWhere(
      (opt) => opt['value'] == autoLockTimeout.value,
      orElse: () => {'label': '${autoLockTimeout.value} minutes', 'value': autoLockTimeout.value},
    );
    return option['label'];
  }
}

/// App lifecycle observer
class _AppLifecycleObserver extends WidgetsBindingObserver {
  final AutoLockService service;

  _AppLifecycleObserver(this.service);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    service._handleLifecycleChange(state);
  }
}

