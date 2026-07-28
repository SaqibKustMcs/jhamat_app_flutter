import 'package:dio/dio.dart';
import 'package:cloth_shop_flutter/Constants/api_constants.dart';
import '../dataService.dart';

/// Stripe Connect + payment API calls.
class StripeApiService {
  /// Public config — no auth required (uses direct Dio, not shared DataService).
  Future<Map<String, dynamic>?> getConfig() async {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 45),
        headers: {'Accept': 'application/json'},
      ),
    );

    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        print('💳 Fetching Stripe config (attempt $attempt)...');
        final response = await dio.get('/stripe/config');
        if (response.statusCode != null && response.statusCode! <= 201) {
          final data = response.data;
          if (data is Map && data['data'] is Map) {
            print('✅ Stripe config loaded from server');
            return Map<String, dynamic>.from(data['data'] as Map);
          }
          if (data is Map) {
            return Map<String, dynamic>.from(data);
          }
        }
      } on DioException catch (e) {
        print('❌ Stripe config attempt $attempt failed: ${e.type} ${e.message}');
        if (attempt < 2) {
          await Future.delayed(const Duration(seconds: 2));
        }
      } catch (e) {
        print('❌ Stripe config error: $e');
      }
    }
    return null;
  }

  /// Seller: start Stripe Connect Express onboarding.
  Future<String?> startConnectOnboarding({required String shopId}) async {
    try {
      final result = await DataService().genericDioPostCall(
        '/stripe/connect/onboard',
        data: {'shopId': shopId},
      );
      if (result?.statusCode != null && result!.statusCode! <= 201) {
        final data = result.data;
        final payload = data is Map && data['data'] != null ? data['data'] : data;
        if (payload is Map && payload['url'] != null) {
          return payload['url'].toString();
        }
      }
    } catch (e) {
      print('❌ Stripe onboard error: $e');
    }
    return null;
  }

  /// Seller: check Connect status for a shop.
  Future<Map<String, dynamic>?> getConnectStatus(String shopId) async {
    try {
      final result = await DataService().genericDioGetCall('/stripe/connect/status/$shopId');
      if (result?.statusCode != null && result!.statusCode! <= 201) {
        final data = result.data;
        if (data is Map && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        }
      }
    } catch (e) {
      print('❌ Stripe status error: $e');
    }
    return null;
  }
}
