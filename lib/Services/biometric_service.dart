import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

/// BiometricService - Handles device-level biometric authentication
class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  /// Check if the device supports biometric authentication
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      
      print('📱 Biometric available: $canAuthenticate');
      return canAuthenticate;
    } on PlatformException catch (e) {
      print('Error checking biometric availability: $e');
      return false;
    }
  }

  /// Get list of available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      final List<BiometricType> availableBiometrics = await _localAuth.getAvailableBiometrics();
      
      print('📱 Available biometrics: $availableBiometrics');
      return availableBiometrics;
    } on PlatformException catch (e) {
      print('Error getting available biometrics: $e');
      return [];
    }
  }

  /// Authenticate using biometrics
  /// Returns true if authentication is successful
  Future<bool> authenticate({
    String localizedReason = 'Please authenticate to continue',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      // Check if biometrics are available
      final bool isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        print('❌ Biometric authentication not available on this device');
        return false;
      }

      // Attempt biometric authentication
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: false, // Allow PIN/Pattern as fallback
        ),
      );

      if (didAuthenticate) {
        print('✅ Biometric authentication successful');
      } else {
        print('❌ Biometric authentication failed');
      }

      return didAuthenticate;
    } on PlatformException catch (e) {
      print('❌ Biometric authentication error: ${e.code} - ${e.message}');
      
      // Handle specific error codes
      if (e.code == auth_error.notAvailable) {
        print('Biometric authentication not available');
      } else if (e.code == auth_error.notEnrolled) {
        print('No biometrics enrolled on device');
      } else if (e.code == auth_error.passcodeNotSet) {
        print('Passcode not set on device');
      } else if (e.code == auth_error.lockedOut || e.code == auth_error.permanentlyLockedOut) {
        print('Biometric authentication locked');
      }
      
      return false;
    } catch (e) {
      print('❌ Unexpected error during biometric authentication: $e');
      return false;
    }
  }

  /// Stop biometric authentication
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
      print('🛑 Biometric authentication stopped');
    } catch (e) {
      print('Error stopping authentication: $e');
    }
  }

  /// Get user-friendly name for biometric type
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong Biometric';
      case BiometricType.weak:
        return 'Weak Biometric';
      default:
        return 'Biometric';
    }
  }

  /// Get description of available biometrics for display
  Future<String> getBiometricDescription() async {
    try {
      final List<BiometricType> availableBiometrics = await getAvailableBiometrics();
      
      if (availableBiometrics.isEmpty) {
        return 'No biometric methods available';
      }
      
      if (availableBiometrics.length == 1) {
        return getBiometricTypeName(availableBiometrics.first);
      }
      
      // Multiple biometric types available
      final names = availableBiometrics.map((type) => getBiometricTypeName(type)).toList();
      return names.join(' or ');
    } catch (e) {
      print('Error getting biometric description: $e');
      return 'Biometric Authentication';
    }
  }

  /// Check if biometrics are enrolled on the device
  Future<bool> areBiometricsEnrolled() async {
    try {
      final List<BiometricType> availableBiometrics = await getAvailableBiometrics();
      final bool isEnrolled = availableBiometrics.isNotEmpty;
      
      print('📱 Biometrics enrolled: $isEnrolled');
      return isEnrolled;
    } catch (e) {
      print('Error checking biometric enrollment: $e');
      return false;
    }
  }
}

