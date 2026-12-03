class ApiConstants {
  // Base URL - Update this with your backend URL
  // static const String baseUrl = 'http://10.254.69.62:3201'; // LAN API — same Wi‑Fi as devices
  // static const String baseUrl = 'http://10.0.2.2:3101'; // For Android emulator
  static const String baseUrl = 'https://api.mandiqor.com'; // Production (Mandiqor / Hostinger)

  /// Stripe publishable key (safe to embed — used if /stripe/config fetch fails).
  static const String stripePublishableKey =
      'pk_test_51TvwtvQNdTVXv6tZi1WfN5E2f7CfD6WQsFur77PA7sWLCq45e72vNf5qo7ipZaBXKlEjnzRFEmEjDtvW3A90izJR004cPTItiU';

  /// Apple Pay merchant ID (must match iOS entitlements + Stripe Dashboard).
  static const String stripeAppleMerchantId = 'merchant.com.app.clothShopFlutter';

  // WebSocket URL - Derived from baseUrl
  static const String wsUrl = '$baseUrl/chat'; // WebSocket connection URL

  /// Public — no auth. Mobile app checks this before normal navigation.
  static const String appMaintenance = '/app/maintenance';

  /// Sent with device / FCM payloads so the backend can key `User.fcmTokens` per app.
  static const String fcmAppId = 'cloth_shop_flutter';

  // Auth Endpoints
  static const String signup = '/auth/signup';
  static const String login = '/auth/login';
  static const String verifyOtp = '/auth/verifyOtp';
  static const String isEmailExists = '/auth/isEmailExists';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> getAuthHeaders(String token) {
    return {...headers, 'Authorization': 'Bearer $token'};
  }

  /// Normalizes media URLs for display.
  /// - Cloudinary / external HTTPS URLs → unchanged
  /// - Legacy LAN IP URLs → rewritten to [baseUrl]
  /// - Relative paths → prefixed with [baseUrl]
  static String fixMediaUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';

    final uri = Uri.tryParse(trimmed);

    // Relative path (no scheme/host) — prepend API base
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
      return '$baseUrl$path';
    }

    final host = uri.host.toLowerCase();

    // Cloudinary and other external CDNs — never rewrite
    if (host.contains('cloudinary.com')) {
      return trimmed;
    }

    // Legacy local/LAN backend URLs → current API
    if (_isLegacyLocalHost(host)) {
      return baseUrl + uri.path + (uri.query.isNotEmpty ? '?${uri.query}' : '');
    }

    // Already on current API or any other external host — use as-is
    return trimmed;
  }

  static bool _isLegacyLocalHost(String host) {
    if (host == 'localhost' || host == '127.0.0.1') return true;
    if (host.startsWith('10.')) return true;
    if (host.startsWith('192.168.')) return true;
    if (host.startsWith('172.')) return true;
    return false;
  }
}
