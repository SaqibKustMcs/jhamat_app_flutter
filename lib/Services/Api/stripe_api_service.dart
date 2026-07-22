import '../dataService.dart';

/// Stripe Connect + payment API calls.
class StripeApiService {
  /// Public config (publishable key, platform fee %).
  Future<Map<String, dynamic>?> getConfig() async {
    try {
      final result = await DataService().genericDioGetCall('/stripe/config');
      if (result?.statusCode != null && result!.statusCode! <= 201) {
        final data = result.data;
        if (data is Map && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        }
      }
    } catch (e) {
      print('❌ Stripe config error: $e');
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
