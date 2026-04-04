import 'package:cloth_shop_flutter/Constants/api_constants.dart';
import 'package:dio/dio.dart';

/// Server-driven maintenance gate for the shopping app.
class PlatformMaintenanceService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: ApiConstants.headers,
    ),
  );

  /// If API is unreachable, returns [enabled: false] so the app can still open (offline).
  static Future<MaintenanceStatus> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiConstants.appMaintenance,
      );
      final body = res.data;
      if (body == null) {
        return MaintenanceStatus.disabled();
      }
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        final mode = data['maintenanceMode'] == true;
        final raw = data['maintenanceMessage'];
        final msg = raw != null && raw.toString().trim().isNotEmpty
            ? raw.toString().trim()
            : 'We are temporarily unavailable. Please try again later.';
        return MaintenanceStatus(
          enabled: mode,
          message: msg,
        );
      }
    } catch (_) {
      // Network error: allow app (same Wi‑Fi / server issues shouldn't brick the app)
    }
    return MaintenanceStatus.disabled();
  }
}

class MaintenanceStatus {
  final bool enabled;
  final String message;

  MaintenanceStatus({required this.enabled, required this.message});

  factory MaintenanceStatus.disabled() =>
      MaintenanceStatus(enabled: false, message: '');
}
