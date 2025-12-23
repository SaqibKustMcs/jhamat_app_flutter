import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceInfoService {
  static final DeviceInfoService _instance = DeviceInfoService._internal();
  factory DeviceInfoService() => _instance;
  DeviceInfoService._internal();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Uuid _uuid = const Uuid();

  static const String _deviceIdKey = 'device_id';

  /// Get or generate unique device ID
  Future<String> getDeviceId() async {
    try {
      String? deviceId = await _storage.read(key: _deviceIdKey);
      
      if (deviceId == null || deviceId.isEmpty) {
        deviceId = _uuid.v4();
        await _storage.write(key: _deviceIdKey, value: deviceId);
      }
      
      return deviceId;
    } catch (e) {
      print('Error getting device ID: $e');
      return _uuid.v4();
    }
  }

  /// Get device name
  Future<String> getDeviceName() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return '${androidInfo.brand} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return '${iosInfo.name}';
      }
      return 'Unknown Device';
    } catch (e) {
      print('Error getting device name: $e');
      return 'Unknown Device';
    }
  }

  /// Get device type
  Future<String> getDeviceType() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        // Check if tablet based on screen size or model name
        if (androidInfo.model.toLowerCase().contains('tablet') ||
            androidInfo.model.toLowerCase().contains('tab')) {
          return 'tablet';
        }
        return 'mobile';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        if (iosInfo.model.toLowerCase().contains('ipad')) {
          return 'tablet';
        }
        return 'mobile';
      } else if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
        return 'desktop';
      }
      return 'other';
    } catch (e) {
      print('Error getting device type: $e');
      return 'mobile';
    }
  }

  /// Get platform/OS version
  Future<String> getPlatform() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return 'iOS ${iosInfo.systemVersion}';
      } else if (Platform.isMacOS) {
        return 'macOS';
      } else if (Platform.isWindows) {
        return 'Windows';
      } else if (Platform.isLinux) {
        return 'Linux';
      }
      return 'Unknown';
    } catch (e) {
      print('Error getting platform: $e');
      return 'Unknown';
    }
  }

  /// Get complete device info as a map
  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      final deviceId = await getDeviceId();
      final deviceName = await getDeviceName();
      final deviceType = await getDeviceType();
      final platform = await getPlatform();

      return {
        'deviceId': deviceId,
        'deviceName': deviceName,
        'deviceType': deviceType,
        'platform': platform,
        'browser': 'Flutter App',
      };
    } catch (e) {
      print('Error getting device info: $e');
      return {
        'deviceId': _uuid.v4(),
        'deviceName': 'Unknown Device',
        'deviceType': 'mobile',
        'platform': 'Unknown',
        'browser': 'Flutter App',
      };
    }
  }
}

