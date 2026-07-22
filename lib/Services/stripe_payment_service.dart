import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:cloth_shop_flutter/Services/Api/order_api_service.dart';
import 'package:cloth_shop_flutter/Services/Api/stripe_api_service.dart';

/// Handles Stripe Payment Sheet for buyer checkout.
class StripePaymentService {
  static final StripePaymentService _instance = StripePaymentService._();
  factory StripePaymentService() => _instance;
  StripePaymentService._();

  final _stripeApi = StripeApiService();
  final _orderApi = OrderApiService();
  bool _initialized = false;

  Future<bool> ensureInitialized() async {
    if (_initialized) return true;
    final config = await _stripeApi.getConfig();
    if (config == null || config['enabled'] != true) return false;
    final key = config['publishableKey']?.toString() ?? '';
    if (key.isEmpty) return false;
    Stripe.publishableKey = key;
    await Stripe.instance.applySettings();
    _initialized = true;
    return true;
  }

  /// Pay for an order: create PI → Payment Sheet → confirm on server.
  Future<bool> payForOrder({
    required BuildContext context,
    required String orderId,
    required double amount,
    required String currency,
    String merchantName = 'Mandiqor',
  }) async {
    if (!await ensureInitialized()) {
      _showError(context, 'Card payments are not available right now.');
      return false;
    }

    final intent = await _orderApi.createStripePaymentIntent(
      orderId: orderId,
      amount: amount,
      currency: currency,
    );
    if (intent == null) {
      _showError(context, 'Could not start payment. Is the seller connected to Stripe?');
      return false;
    }

    final clientSecret = intent['clientSecret']?.toString();
    final paymentIntentId = intent['paymentIntentId']?.toString();
    if (clientSecret == null || clientSecret.isEmpty) {
      _showError(context, 'Invalid payment response from server.');
      return false;
    }

    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantName,
          style: ThemeMode.system,
          allowsDelayedPaymentMethods: false,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        _showError(context, e.error.localizedMessage ?? 'Payment failed');
      }
      return false;
    } catch (e) {
      _showError(context, 'Payment failed: $e');
      return false;
    }

    if (paymentIntentId == null) return false;

    return _orderApi.confirmStripePayment(
      orderId: orderId,
      paymentIntentId: paymentIntentId,
    );
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }
}
