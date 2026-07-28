import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:cloth_shop_flutter/Constants/api_constants.dart';
import 'package:cloth_shop_flutter/Services/Api/order_api_service.dart';
import 'package:cloth_shop_flutter/Services/Api/stripe_api_service.dart';

/// Stripe wallet + card payment configuration.
class StripeWalletConfig {
  final String publishableKey;
  final String currency;
  final String merchantCountryCode;
  final String merchantName;
  final String? appleMerchantId;
  final bool googlePayTestEnv;

  const StripeWalletConfig({
    required this.publishableKey,
    required this.currency,
    required this.merchantCountryCode,
    required this.merchantName,
    this.appleMerchantId,
    this.googlePayTestEnv = true,
  });

  factory StripeWalletConfig.fromMap(Map<String, dynamic> map) {
    return StripeWalletConfig(
      publishableKey: map['publishableKey']?.toString() ?? '',
      currency: (map['currency']?.toString() ?? 'usd').toLowerCase(),
      merchantCountryCode: (map['merchantCountryCode']?.toString() ?? 'US').toUpperCase(),
      merchantName: map['merchantName']?.toString() ?? 'JHAMAT',
      appleMerchantId: map['appleMerchantId']?.toString(),
      googlePayTestEnv: map['googlePayTestEnv'] != false,
    );
  }

  factory StripeWalletConfig.fallback() {
    return StripeWalletConfig(
      publishableKey: ApiConstants.stripePublishableKey,
      currency: 'usd',
      merchantCountryCode: 'US',
      merchantName: 'JHAMAT',
      appleMerchantId: ApiConstants.stripeAppleMerchantId,
      googlePayTestEnv: true,
    );
  }

  String get currencyUpper => currency.toUpperCase();
}

/// Handles Stripe card, Apple Pay, and Google Pay checkout.
class StripePaymentService {
  static final StripePaymentService _instance = StripePaymentService._();
  factory StripePaymentService() => _instance;
  StripePaymentService._();

  final _stripeApi = StripeApiService();
  final _orderApi = OrderApiService();
  bool _initialized = false;
  StripeWalletConfig? _config;

  StripeWalletConfig? get config => _config;

  /// Load config from API, falling back to embedded publishable key.
  Future<Map<String, dynamic>> _loadConfigMap() async {
    final fromApi = await _stripeApi.getConfig();
    if (fromApi != null &&
        fromApi['publishableKey']?.toString().isNotEmpty == true &&
        fromApi['enabled'] != false) {
      return fromApi;
    }
    print('⚠️ Using embedded Stripe publishable key fallback');
    return {
      'enabled': true,
      'publishableKey': ApiConstants.stripePublishableKey,
      'currency': 'usd',
      'merchantCountryCode': 'US',
      'merchantName': 'JHAMAT',
      'appleMerchantId': ApiConstants.stripeAppleMerchantId,
      'googlePayTestEnv': true,
    };
  }

  Future<bool> ensureInitialized({bool force = false}) async {
    if (!force && _initialized && _config != null) return true;

    if (force) {
      _initialized = false;
      _config = null;
    }

    try {
      final raw = await _loadConfigMap();
      _config = StripeWalletConfig.fromMap(raw);

      if (_config!.publishableKey.isEmpty) {
        print('❌ Stripe publishable key missing');
        return false;
      }

      Stripe.publishableKey = _config!.publishableKey;

      final merchantId = _config!.appleMerchantId;
      if (Platform.isIOS && merchantId != null && merchantId.isNotEmpty) {
        Stripe.merchantIdentifier = merchantId;
      }

      // Native Android/iOS Stripe SDK must be initialized before CardField is shown.
      await Stripe.instance.applySettings();

      _initialized = true;
      print('✅ Stripe ready (key: ${_config!.publishableKey.substring(0, 12)}...)');
      return true;
    } catch (e) {
      print('❌ Stripe init error: $e');
      _initialized = false;
      _config = null;
      return false;
    }
  }

  Future<bool> isApplePaySupported() async {
    if (!Platform.isIOS) return false;
    if (!await ensureInitialized()) return false;
    try {
      return Stripe.instance.isPlatformPaySupported();
    } catch (e) {
      print('❌ Apple Pay support check: $e');
      return false;
    }
  }

  Future<bool> isGooglePaySupported() async {
    if (!Platform.isAndroid) return false;
    if (!await ensureInitialized()) return false;
    try {
      return Stripe.instance.isPlatformPaySupported(
        googlePay: IsGooglePaySupportedParams(
          testEnv: _config?.googlePayTestEnv ?? true,
          existingPaymentMethodRequired: false,
        ),
      );
    } catch (e) {
      print('❌ Google Pay support check: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> _fetchPaymentIntent({
    required String orderId,
    required double amount,
    required String currency,
  }) {
    return _orderApi.createStripePaymentIntent(
      orderId: orderId,
      amount: amount,
      currency: currency,
    );
  }

  Future<bool> _confirmOnServer({
    required String orderId,
    required String paymentIntentId,
  }) {
    return _orderApi.confirmStripePayment(
      orderId: orderId,
      paymentIntentId: paymentIntentId,
    );
  }

  Future<bool> payForOrder({
    required BuildContext context,
    required String orderId,
    required double amount,
    required String currency,
    BillingDetails? billingDetails,
  }) async {
    if (!await ensureInitialized()) {
      _showError(context, 'Could not initialize card payments. Tap Retry or check your connection.');
      return false;
    }

    final intent = await _fetchPaymentIntent(orderId: orderId, amount: amount, currency: currency);
    if (intent == null) {
      _showError(context, 'Could not start payment. Seller may need to connect Stripe first.');
      return false;
    }

    final clientSecret = intent['clientSecret']?.toString();
    final paymentIntentId = intent['paymentIntentId']?.toString();
    if (clientSecret == null || clientSecret.isEmpty) {
      _showError(context, 'Invalid payment response from server.');
      return false;
    }

    try {
      final result = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(billingDetails: billingDetails),
        ),
      );

      if (result.status != PaymentIntentsStatus.Succeeded &&
          result.status != PaymentIntentsStatus.Processing) {
        _showError(context, 'Payment was not completed.');
        return false;
      }
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        _showError(context, e.error.localizedMessage ?? e.error.message ?? 'Payment failed');
      }
      return false;
    } catch (e) {
      print('❌ Stripe confirmPayment error: $e');
      _showError(context, 'Payment failed. Please check your card details.');
      return false;
    }

    if (paymentIntentId == null) return false;
    return _confirmOnServer(orderId: orderId, paymentIntentId: paymentIntentId);
  }

  Future<bool> payWithPlatformPay({
    required BuildContext context,
    required String orderId,
    required double amount,
    required String currency,
    required bool useApplePay,
  }) async {
    if (!await ensureInitialized()) {
      _showError(context, 'Wallet payments are not configured.');
      return false;
    }

    final cfg = _config!;
    final intent = await _fetchPaymentIntent(orderId: orderId, amount: amount, currency: currency);
    if (intent == null) {
      _showError(context, 'Could not start payment. Seller may need to connect Stripe first.');
      return false;
    }

    final clientSecret = intent['clientSecret']?.toString();
    final paymentIntentId = intent['paymentIntentId']?.toString();
    if (clientSecret == null || clientSecret.isEmpty) {
      _showError(context, 'Invalid payment response from server.');
      return false;
    }

    final amountLabel = amount.toStringAsFixed(2);
    final payCurrency = cfg.currencyUpper;

    try {
      PaymentIntent result;
      if (useApplePay && Platform.isIOS) {
        result = await Stripe.instance.confirmPlatformPayPaymentIntent(
          clientSecret: clientSecret,
          confirmParams: PlatformPayConfirmParams.applePay(
            applePay: ApplePayParams(
              merchantCountryCode: cfg.merchantCountryCode,
              currencyCode: payCurrency,
              cartItems: [
                ApplePayCartSummaryItem.immediate(
                  label: cfg.merchantName,
                  amount: amountLabel,
                ),
              ],
            ),
          ),
        );
      } else if (!useApplePay && Platform.isAndroid) {
        result = await Stripe.instance.confirmPlatformPayPaymentIntent(
          clientSecret: clientSecret,
          confirmParams: PlatformPayConfirmParams.googlePay(
            googlePay: GooglePayParams(
              testEnv: cfg.googlePayTestEnv,
              merchantCountryCode: cfg.merchantCountryCode,
              currencyCode: payCurrency,
              merchantName: cfg.merchantName,
            ),
          ),
        );
      } else {
        _showError(context, 'This wallet is not available on your device.');
        return false;
      }

      if (result.status != PaymentIntentsStatus.Succeeded &&
          result.status != PaymentIntentsStatus.Processing) {
        _showError(context, 'Wallet payment was not completed.');
        return false;
      }
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        _showError(context, e.error.localizedMessage ?? e.error.message ?? 'Wallet payment failed');
      }
      return false;
    } catch (e) {
      print('❌ Platform pay error: $e');
      _showError(context, 'Wallet payment failed. Please try again.');
      return false;
    }

    if (paymentIntentId == null) return false;
    return _confirmOnServer(orderId: orderId, paymentIntentId: paymentIntentId);
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
