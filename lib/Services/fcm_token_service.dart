import 'package:firebase_messaging/firebase_messaging.dart';

/// Resolves the current FCM registration token for this app install (may be null if unavailable).
class FcmTokenService {
  FcmTokenService._();
  static final FcmTokenService instance = FcmTokenService._();

  Future<String?> getToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      print('FcmTokenService.getToken: $e');
      return null;
    }
  }
}
