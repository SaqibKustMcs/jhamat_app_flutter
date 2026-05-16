class ApiConstants {
  // Base URL - Update this with your backend URL
  // static const String baseUrl = 'http://10.254.69.62:3201'; // LAN API — same Wi‑Fi as devices
  // static const String baseUrl = 'http://10.0.2.2:3101'; // For Android emulator
  static const String baseUrl = 'https://sakro-nestjs-apis-8ln1.onrender.com'; // Production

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

  /// Replaces any old host (local IP, old domain, etc.) in a media URL
  /// with the current [baseUrl]. Safe to call on null or already-correct URLs.
  static String fixMediaUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    // Already correct
    if (url.startsWith(baseUrl)) return url;
    // Replace any old origin (http://... or https://...) up to the path
    final uri = Uri.tryParse(url);
    if (uri != null && uri.hasAuthority) {
      return baseUrl + uri.path + (uri.query.isNotEmpty ? '?${uri.query}' : '');
    }
    // Relative path — just prepend baseUrl
    return '$baseUrl/$url'.replaceAll(RegExp(r'(?<!:)//'), '/');
  }
}
