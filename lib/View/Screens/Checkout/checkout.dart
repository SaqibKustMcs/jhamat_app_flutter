import 'dart:io' show Platform;

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Address/delivery_address_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Cart/cart_controller.dart';
import 'package:cloth_shop_flutter/Controllers/Order/order_controller.dart';
import 'package:cloth_shop_flutter/Models/Order/order_model.dart';
import 'package:cloth_shop_flutter/Services/stripe_payment_service.dart';
import 'package:cloth_shop_flutter/View/Screens/OrderSuccess/order_success_screen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart' hide PaymentMethod;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class Checkout extends StatefulWidget {
  const Checkout({super.key});

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  final CartController _cartController = Get.find<CartController>();
  final AuthController _authController = Get.find<AuthController>();
  final OrderController _orderController = Get.find<OrderController>();
  final DeliveryAddressController _addrCtrl = Get.find<DeliveryAddressController>();

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();
  final _countryCtrl = RxString('Pakistan');

  // 0 = Shipping, 1 = Review
  final _step = 0.obs;
  final _pageCtrl = PageController();
  final _paymentMethod = PaymentMethod.cashOnDelivery.obs;
  final _cardComplete = false.obs;
  final _cardError = ''.obs;
  final _stripeReady = false.obs;
  final _applePaySupported = false.obs;
  final _googlePaySupported = false.obs;
  final _stripeLoading = false.obs;
  final _paymentError = ''.obs;

  /// Order created for an online payment that has not been paid yet. Reused so
  /// retrying the payment does not create a second order.
  OrderModel? _pendingOnlineOrder;

  // ── Totals ────────────────────────────────────────────────────────────────
  static const double _deliveryFee = 10.0;

  double get _subtotal =>
      _cartController.cartItems.fold(0.0, (s, i) => s + i.totalPrice);
  double get _discount => _subtotal * 0.10;
  double get _total => _subtotal + _deliveryFee - _discount;
  String get _currency =>
      _cartController.cartItems.isNotEmpty
          ? (_cartController.cartItems.first.product.currency ?? 'PKR')
          : 'PKR';

  @override
  void initState() {
    super.initState();
    final user = _authController.currentUser.value;
    _nameCtrl.text = user?.fullName ?? user?.displayName ?? '';
    _phoneCtrl.text = user?.phoneNumber ?? '';
    _addressCtrl.text = _addrCtrl.deliveryAddress.value != 'Set delivery address'
        ? _addrCtrl.deliveryAddress.value
        : '';
    _initStripe();
  }

  Future<void> _initStripe({bool force = false}) async {
    if (_stripeLoading.value) return;
    _stripeLoading.value = true;
    try {
      final ok = await StripePaymentService().ensureInitialized(force: force);
      _stripeReady.value = ok;
      if (ok) {
        if (Platform.isIOS) {
          _applePaySupported.value = await StripePaymentService().isApplePaySupported();
        }
        if (Platform.isAndroid) {
          _googlePaySupported.value = await StripePaymentService().isGooglePaySupported();
        }
      }
    } finally {
      _stripeLoading.value = false;
    }
  }

  ShippingAddress _buildShippingAddress() {
    return ShippingAddress(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: '',
      zipCode: _zipCtrl.text.trim(),
      country: _countryCtrl.value,
    );
  }

  BillingDetails _buildBillingDetails(ShippingAddress shippingAddress) {
    return BillingDetails(
      name: shippingAddress.fullName,
      phone: shippingAddress.phone,
      address: Address(
        city: shippingAddress.city,
        country: shippingAddress.country,
        line1: shippingAddress.address,
        line2: '',
        postalCode: shippingAddress.zipCode,
        state: shippingAddress.state,
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _zipCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  // ── Navigation ────────────────────────────────────────────────────────────

  bool _validateShippingFields({bool showToast = false}) {
    final checks = <String? Function(String?)>[
      _CheckoutValidators.name,
      _CheckoutValidators.phone,
      _CheckoutValidators.address,
      _CheckoutValidators.city,
      _CheckoutValidators.zip,
    ];
    final values = [
      _nameCtrl.text,
      _phoneCtrl.text,
      _addressCtrl.text,
      _cityCtrl.text,
      _zipCtrl.text,
    ];
    for (var i = 0; i < checks.length; i++) {
      final error = checks[i](values[i]);
      if (error != null) {
        if (showToast) {
          Fluttertoast.showToast(
            msg: error,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.orange.shade700,
            textColor: Colors.white,
          );
        }
        return false;
      }
    }
    return true;
  }

  /// Validates shipping. Uses Form on step 1; on review step the Form may be
  /// off-screen so we validate controller values directly.
  bool _validateShippingForm({bool showToast = false}) {
    final formState = _formKey.currentState;
    if (formState != null) {
      final ok = formState.validate();
      if (!ok && showToast) {
        Fluttertoast.showToast(
          msg: 'Please complete all shipping fields.',
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          textColor: Colors.white,
        );
      }
      return ok;
    }
    return _validateShippingFields(showToast: showToast);
  }

  void _goToReview() {
    if (!_validateShippingForm(showToast: true)) return;
    _step.value = 1;
    _pageCtrl.animateToPage(1, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    if (!_stripeReady.value) {
      _initStripe();
    }
  }

  bool _validatePaymentSelection() {
    if (!_validateShippingForm(showToast: true)) {
      _step.value = 0;
      _pageCtrl.jumpToPage(0);
      return false;
    }

    if (_paymentMethod.value == PaymentMethod.stripe) {
      if (!_stripeReady.value) {
        Fluttertoast.showToast(
          msg: 'Card payments are still loading. Tap Retry or wait a moment.',
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          textColor: Colors.white,
        );
        return false;
      }
      if (!_cardComplete.value) {
        _cardError.value = 'Enter a valid card number, expiry date, and CVC.';
        Fluttertoast.showToast(
          msg: 'Please enter complete card details.',
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          textColor: Colors.white,
        );
        return false;
      }
      _cardError.value = '';
    }

    if (_paymentMethod.value == PaymentMethod.applePay && !_applePaySupported.value) {
      Fluttertoast.showToast(
        msg: 'Apple Pay is not available on this device.',
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        textColor: Colors.white,
      );
      return false;
    }

    if (_paymentMethod.value == PaymentMethod.googlePay && !_googlePaySupported.value) {
      Fluttertoast.showToast(
        msg: 'Google Pay is not available on this device.',
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        textColor: Colors.white,
      );
      return false;
    }

    return true;
  }

  void _goBack() {
    if (_step.value == 1) {
      _step.value = 0;
      _pageCtrl.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      Get.back();
    }
  }

  // ── Place order ───────────────────────────────────────────────────────────

  Future<void> _placeOrder() async {
    if (!_validatePaymentSelection()) return;

    final shippingAddress = _buildShippingAddress();

    if (_paymentMethod.value == PaymentMethod.stripe ||
        _paymentMethod.value == PaymentMethod.applePay ||
        _paymentMethod.value == PaymentMethod.googlePay) {
      await _placeOnlinePayment(shippingAddress, _paymentMethod.value);
      return;
    }

    final order = await _orderController.createOrder(
      shippingAddress: shippingAddress,
      paymentMethod: PaymentMethod.cashOnDelivery,
    );

    if (order != null) {
      Get.off(
        () => OrderSuccessScreen(
          orderNumber: order.orderNumber ?? 'N/A',
          totalAmount: order.total ?? _total,
          currency: order.currency ?? _currency,
          paymentMethodLabel: _paymentMethodLabel(PaymentMethod.cashOnDelivery),
        ),
        transition: Transition.fadeIn,
      );
    } else {
      Fluttertoast.showToast(
        msg: 'Failed to place order. Please try again.',
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red.shade600,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _placeOnlinePayment(ShippingAddress shippingAddress, PaymentMethod method) async {
    if (!_validatePaymentSelection()) return;
    _paymentError.value = '';

    final shopIds = _cartController.cartItems.map((i) => i.product.shopId).whereType<String>().toSet();
    if (shopIds.length > 1) {
      Fluttertoast.showToast(
        msg: 'Online payment supports one shop at a time. Remove items from other shops.',
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        textColor: Colors.white,
      );
      return;
    }

    // Reuse the order from a previous failed attempt so retrying does not
    // create a duplicate order.
    var pending = _pendingOnlineOrder;
    if (pending == null || pending.id == null) {
      pending = await _orderController.createOrder(
        shippingAddress: shippingAddress,
        paymentMethod: method,
        clearCart: false,
      );

      if (pending == null || pending.id == null) {
        Fluttertoast.showToast(
          msg: 'Failed to create order. Please try again.',
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red.shade600,
          textColor: Colors.white,
        );
        return;
      }
      _pendingOnlineOrder = pending;
    }

    final OrderModel order = pending;

    final stripeCurrency =
        StripePaymentService().config?.currencyUpper ?? (order.currency ?? _currency).toUpperCase();

    bool paid = false;
    if (method == PaymentMethod.stripe) {
      paid = await StripePaymentService().payForOrder(
        context: context,
        orderId: order.id!,
        amount: order.total ?? _total,
        currency: stripeCurrency,
        billingDetails: _buildBillingDetails(shippingAddress),
      );
    } else {
      paid = await StripePaymentService().payWithPlatformPay(
        context: context,
        orderId: order.id!,
        amount: order.total ?? _total,
        currency: stripeCurrency,
        useApplePay: method == PaymentMethod.applePay,
      );
    }

    if (!mounted) return;

    if (paid) {
      _pendingOnlineOrder = null;
      _cartController.clearCart();
      Get.off(
        () => OrderSuccessScreen(
          orderNumber: order.orderNumber ?? 'N/A',
          totalAmount: order.total ?? _total,
          currency: order.currency ?? _currency,
          paymentMethodLabel: _paymentMethodLabel(method),
          isPaid: true,
        ),
        transition: Transition.fadeIn,
      );
      return;
    }

    // Stay on checkout so the shopper can see why it failed and retry the same
    // order instead of being dropped back to the cart.
    _paymentError.value =
        'Payment was not completed. Order ${order.orderNumber ?? ''} is saved as pending — '
        'tap Pay again to retry, or pay later from My Orders.';
    Fluttertoast.showToast(
      msg: 'Payment not completed. Your order is saved as pending.',
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.orange.shade700,
      textColor: Colors.white,
    );
  }

  String _paymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case PaymentMethod.stripe:
        return 'Card Payment';
      case PaymentMethod.applePay:
        return 'Apple Pay';
      case PaymentMethod.googlePay:
        return 'Google Pay';
      case PaymentMethod.paypal:
        return 'PayPal';
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // ── App bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  InkWell(
                    onTap: _goBack,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: grey3.value),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Checkout',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Step indicator ──────────────────────────────────────────
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _StepDot(index: 1, label: 'Shipping', active: _step.value >= 0, done: _step.value > 0),
                      Expanded(child: Divider(color: _step.value > 0 ? primaryColor.value : grey2.value.withOpacity(0.3), thickness: 1.5)),
                      _StepDot(index: 2, label: 'Review', active: _step.value >= 1, done: false),
                    ],
                  ),
                )),
            const SizedBox(height: 16),

            // ── Pages ───────────────────────────────────────────────────
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _ShippingPage(
                    formKey: _formKey,
                    nameCtrl: _nameCtrl,
                    phoneCtrl: _phoneCtrl,
                    addressCtrl: _addressCtrl,
                    cityCtrl: _cityCtrl,
                    zipCtrl: _zipCtrl,
                    countryCtrl: _countryCtrl,
                    subtotal: _subtotal,
                    deliveryFee: _deliveryFee,
                    discount: _discount,
                    total: _total,
                    currency: _currency,
                    onContinue: _goToReview,
                  ),
                  _ReviewPage(
                    cartController: _cartController,
                    orderController: _orderController,
                    nameCtrl: _nameCtrl,
                    phoneCtrl: _phoneCtrl,
                    addressCtrl: _addressCtrl,
                    cityCtrl: _cityCtrl,
                    zipCtrl: _zipCtrl,
                    countryCtrl: _countryCtrl,
                    subtotal: _subtotal,
                    deliveryFee: _deliveryFee,
                    discount: _discount,
                    total: _total,
                    currency: _currency,
                    paymentMethod: _paymentMethod,
                    cardComplete: _cardComplete,
                    cardError: _cardError,
                    paymentError: _paymentError,
                    stripeReady: _stripeReady,
                    stripeLoading: _stripeLoading,
                    applePaySupported: _applePaySupported,
                    googlePaySupported: _googlePaySupported,
                    onRetryStripe: () => _initStripe(force: true),
                    buildShippingAddress: _buildShippingAddress,
                    onOnlinePayment: _placeOnlinePayment,
                    onPlaceOrder: _placeOrder,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step indicator dot ────────────────────────────────────────────────────────

class _StepDot extends StatelessWidget {
  final int index;
  final String label;
  final bool active;
  final bool done;

  const _StepDot({required this.index, required this.label, required this.active, required this.done});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? primaryColor.value : lightGrey.value,
          ),
          child: Center(
            child: done
                ? Icon(Icons.check, size: 14, color: Colors.white)
                : Text(
                    '$index',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito Sans',
                      color: active ? Colors.white : grey2.value,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Nunito Sans',
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? primaryColor.value : grey2.value,
          ),
        ),
      ],
    );
  }
}

// ── Page 1: Shipping form ─────────────────────────────────────────────────────

class _ShippingPage extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, phoneCtrl, addressCtrl, cityCtrl, zipCtrl;
  final RxString countryCtrl;
  final double subtotal, deliveryFee, discount, total;
  final String currency;
  final VoidCallback onContinue;

  const _ShippingPage({
    required this.formKey,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.cityCtrl,
    required this.zipCtrl,
    required this.countryCtrl,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.currency,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Shipping Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
            const SizedBox(height: 20),

            _Field(ctrl: nameCtrl, hint: 'Full Name', icon: Icons.person_outline_rounded,
                validator: _CheckoutValidators.name),
            const SizedBox(height: 14),
            _Field(ctrl: phoneCtrl, hint: 'Phone Number', icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: _CheckoutValidators.phone),
            const SizedBox(height: 14),
            _Field(ctrl: addressCtrl, hint: 'Street Address', icon: Icons.location_on_outlined,
                validator: _CheckoutValidators.address),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _Field(ctrl: cityCtrl, hint: 'City', icon: Icons.location_city_outlined,
                      validator: _CheckoutValidators.city),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Field(ctrl: zipCtrl, hint: 'Zip Code', icon: Icons.pin_drop_outlined,
                      keyboardType: TextInputType.text,
                      validator: _CheckoutValidators.zip),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Country picker
            Obx(() => InkWell(
                  onTap: () => showCountryPicker(
                    context: context,
                    showPhoneCode: false,
                    onSelect: (c) => countryCtrl.value = c.displayName,
                    countryListTheme: CountryListThemeData(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      backgroundColor: background.value,
                      bottomSheetHeight: MediaQuery.of(context).size.height * 0.7,
                      inputDecoration: InputDecoration(
                        hintText: 'Search',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: lightGrey.value,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: grey2.value.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.flag_outlined, color: grey2.value, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(countryCtrl.value,
                              style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, color: grey2.value),
                      ],
                    ),
                  ),
                )),

            const SizedBox(height: 28),

            // ── Order summary (compact) ──────────────────────────────────
            _SummaryCard(subtotal: subtotal, deliveryFee: deliveryFee, discount: discount, total: total, currency: currency),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor.value,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Continue to Review',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: Colors.white)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Page 2: Review & Place Order ──────────────────────────────────────────────

class _ReviewPage extends StatelessWidget {
  final CartController cartController;
  final OrderController orderController;
  final TextEditingController nameCtrl, phoneCtrl, addressCtrl, cityCtrl, zipCtrl;
  final RxString countryCtrl;
  final double subtotal, deliveryFee, discount, total;
  final String currency;
  final Rx<PaymentMethod> paymentMethod;
  final RxBool cardComplete;
  final RxString cardError;
  final RxString paymentError;
  final RxBool stripeReady;
  final RxBool stripeLoading;
  final RxBool applePaySupported;
  final RxBool googlePaySupported;
  final VoidCallback onRetryStripe;
  final ShippingAddress Function() buildShippingAddress;
  final Future<void> Function(ShippingAddress, PaymentMethod) onOnlinePayment;
  final VoidCallback onPlaceOrder;

  const _ReviewPage({
    required this.cartController,
    required this.orderController,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.cityCtrl,
    required this.zipCtrl,
    required this.countryCtrl,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.currency,
    required this.paymentMethod,
    required this.cardComplete,
    required this.cardError,
    required this.paymentError,
    required this.stripeReady,
    required this.stripeLoading,
    required this.applePaySupported,
    required this.googlePaySupported,
    required this.onRetryStripe,
    required this.buildShippingAddress,
    required this.onOnlinePayment,
    required this.onPlaceOrder,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Review Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
          const SizedBox(height: 20),

          // ── Cart items ─────────────────────────────────────────────────
          Text('Items (${cartController.cartItems.length})',
              style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
          const SizedBox(height: 10),
          ...cartController.cartItems.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                      child: item.product.primaryImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(item.product.primaryImage!, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(Icons.image, color: grey2.value)))
                          : Icon(Icons.image, color: grey2.value),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.product.name ?? 'Product',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                          Text('Qty: ${item.quantity}',
                              style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value)),
                        ],
                      ),
                    ),
                    Text(item.formattedTotalPrice,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                  ],
                ),
              )),

          const SizedBox(height: 16),

          // ── Shipping address card ──────────────────────────────────────
          _ReviewCard(
            title: 'Shipping Address',
            icon: Icons.location_on_rounded,
            children: [
              _ReviewRow('Name', nameCtrl.text),
              _ReviewRow('Phone', phoneCtrl.text),
              _ReviewRow('Address', addressCtrl.text),
              if (cityCtrl.text.isNotEmpty) _ReviewRow('City', cityCtrl.text),
              Obx(() => _ReviewRow('Country', countryCtrl.value)),
            ],
          ),
          const SizedBox(height: 14),

          // ── Payment method selection ─────────────────────────────────
          Text('Payment Method', style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
          const SizedBox(height: 10),
          Obx(() => Column(
                children: [
                  _PaymentOptionTile(
                    title: 'Cash on Delivery',
                    subtitle: 'Pay when your order arrives',
                    icon: Icons.payments_outlined,
                    selected: paymentMethod.value == PaymentMethod.cashOnDelivery,
                    onTap: () => paymentMethod.value = PaymentMethod.cashOnDelivery,
                  ),
                  const SizedBox(height: 10),
                  _PaymentOptionTile(
                    title: 'Credit / Debit Card',
                    subtitle: 'Enter card details below',
                    icon: Icons.credit_card_rounded,
                    selected: paymentMethod.value == PaymentMethod.stripe,
                    onTap: () async {
                      paymentMethod.value = PaymentMethod.stripe;
                      if (!stripeReady.value && !stripeLoading.value) {
                        onRetryStripe();
                      }
                    },
                  ),
                  if (Platform.isIOS) ...[
                    const SizedBox(height: 10),
                    Obx(() => _PaymentOptionTile(
                      title: 'Apple Pay',
                      subtitle: applePaySupported.value
                          ? 'Pay with Apple Wallet'
                          : 'Not set up on this device',
                      icon: Icons.apple,
                      selected: paymentMethod.value == PaymentMethod.applePay,
                      enabled: applePaySupported.value,
                      onTap: () => paymentMethod.value = PaymentMethod.applePay,
                    )),
                  ],
                  if (Platform.isAndroid) ...[
                    const SizedBox(height: 10),
                    Obx(() => _PaymentOptionTile(
                      title: 'Google Pay',
                      subtitle: googlePaySupported.value
                          ? 'Pay with Google Wallet'
                          : 'Not set up on this device',
                      icon: Icons.account_balance_wallet_outlined,
                      selected: paymentMethod.value == PaymentMethod.googlePay,
                      enabled: googlePaySupported.value,
                      onTap: () => paymentMethod.value = PaymentMethod.googlePay,
                    )),
                  ],
                ],
              )),
          Obx(() {
            if (paymentMethod.value != PaymentMethod.stripe) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                Text('Card details', style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
                const SizedBox(height: 8),
                if (stripeLoading.value)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: lightGrey.value,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor.value),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Setting up secure payment…',
                          style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
                        ),
                      ],
                    ),
                  )
                else if (!stripeReady.value)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Could not connect to payment service. Check internet and tap Retry.',
                          style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: Colors.orange.shade900),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: onRetryStripe,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else
                  _StripeCardInput(
                    onCompleteChanged: (complete) {
                      cardComplete.value = complete;
                      if (complete) cardError.value = '';
                    },
                  ),
                const SizedBox(height: 6),
                Obx(() {
                  if (cardError.value.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      cardError.value,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Nunito Sans',
                        color: Colors.red.shade700,
                      ),
                    ),
                  );
                }),
                Text(
                  'Test card: 4242 4242 4242 4242 · any future date · any CVC',
                  style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value),
                ),
              ],
            );
          }),
          const SizedBox(height: 14),

          // ── Order summary ──────────────────────────────────────────────
          _SummaryCard(subtotal: subtotal, deliveryFee: deliveryFee, discount: discount, total: total, currency: currency),
          const SizedBox(height: 16),

          Obx(() {
            if (paymentError.value.isEmpty) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.orange.shade900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      paymentError.value,
                      style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: Colors.orange.shade900),
                    ),
                  ),
                ],
              ),
            );
          }),

          // ── Pay button: Google/Apple Pay at bottom, or Place Order for COD/card ──
          Obx(() {
            final isApple = paymentMethod.value == PaymentMethod.applePay;
            final isGoogle = paymentMethod.value == PaymentMethod.googlePay;
            final isWallet = isApple || isGoogle;

            if (isWallet) {
              final walletReady = isApple ? applePaySupported.value : googlePaySupported.value;
              if (!walletReady) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    isApple
                        ? 'Apple Pay requires a supported iPhone with a card in Wallet.'
                        : 'Google Pay requires a supported Android device with Google Pay set up.',
                    style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: Colors.orange.shade800),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: PlatformPayButton(
                  type: PlatformButtonType.pay,
                  borderRadius: 12,
                  onPressed: orderController.isCreatingOrder.value
                      ? () {}
                      : () => onOnlinePayment(
                            buildShippingAddress(),
                            isApple ? PaymentMethod.applePay : PaymentMethod.googlePay,
                          ),
                ),
              );
            }

            return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: orderController.isCreatingOrder.value ? null : onPlaceOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor.value,
                    disabledBackgroundColor: primaryColor.value.withOpacity(0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: orderController.isCreatingOrder.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(Colors.white)),
                        )
                      : Text(
                          paymentMethod.value == PaymentMethod.stripe ? 'Pay & Place Order' : 'Place Order',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: Colors.white),
                        ),
                ),
              );
          }),

          const SizedBox(height: 8),
          Center(
            child: Text(
              'By placing order you agree to Terms & Conditions',
              style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Shared: Summary card ──────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final double subtotal, deliveryFee, discount, total;
  final String currency;

  const _SummaryCard({required this.subtotal, required this.deliveryFee, required this.discount, required this.total, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grey2.value.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          _SummaryRow('Amount', '$currency ${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _SummaryRow('Delivery Fee', '$currency ${deliveryFee.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _SummaryRow('Discount (10%)', '- $currency ${discount.toStringAsFixed(0)}', valueColor: primaryColor.value),
          const SizedBox(height: 12),
          DottedLine(dashColor: grey2.value.withOpacity(0.4)),
          const SizedBox(height: 12),
          _SummaryRow('Total', '$currency ${total.toStringAsFixed(0)}', bold: true),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value, {this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: grey3.value)),
        Text(value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontFamily: 'Nunito Sans',
              color: valueColor ?? darkGrey.value,
            )),
      ],
    );
  }
}

// ── Shared: Review info card ──────────────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ReviewCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grey2.value.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: primaryColor.value, size: 16),
            const SizedBox(width: 6),
            Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label, value;

  const _ReviewRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value)),
          ),
        ],
      ),
    );
  }
}

// ── Shared: styled text field ─────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _Field({required this.ctrl, required this.hint, required this.icon, this.keyboardType, this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: darkGrey.value),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: grey2.value, fontFamily: 'Nunito Sans', fontSize: 14),
        prefixIcon: Icon(icon, color: grey2.value, size: 18),
        filled: true,
        fillColor: lightGrey.value,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: grey2.value.withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: grey2.value.withOpacity(0.2))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryColor.value)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
      ),
    );
  }
}

class _StripeCardInput extends StatefulWidget {
  final ValueChanged<bool> onCompleteChanged;

  const _StripeCardInput({required this.onCompleteChanged});

  @override
  State<_StripeCardInput> createState() => _StripeCardInputState();
}

class _StripeCardInputState extends State<_StripeCardInput> {
  static const _cardTextColor = Color(0xFF2D2E4A);
  static const _hintColor = Color(0xFFA7A6B4);

  bool _nativeReady = false;
  bool _initFailed = false;

  @override
  void initState() {
    super.initState();
    _ensureNativeStripe();
  }

  Future<void> _ensureNativeStripe() async {
    final ok = await StripePaymentService().ensureInitialized();
    if (!mounted) return;
    setState(() {
      _nativeReady = ok;
      _initFailed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_nativeReady) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: _initFailed
            ? Text(
                'Could not load card input. Rebuild the app after updating.',
                style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: Colors.orange.shade900),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor.value),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Loading card input…',
                    style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
                  ),
                ],
              ),
      );
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: CardField(
        enablePostalCode: false,
        autofocus: false,
        cursorColor: const Color(0xffe82643),
        numberHintText: 'Card number',
        expirationHintText: 'MM/YY',
        cvcHintText: 'CVC',
        androidPlatformViewRenderType: Platform.isAndroid
            ? AndroidPlatformViewRenderType.androidView
            : AndroidPlatformViewRenderType.expensiveAndroidView,
        style: const TextStyle(
          color: _cardTextColor,
          fontSize: 16,
          fontFamily: 'Nunito Sans',
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          hintStyle: TextStyle(color: _hintColor, fontSize: 16),
        ),
        onCardChanged: (card) => widget.onCompleteChanged(card?.complete ?? false),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: lightGrey.value,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primaryColor.value : grey2.value.withOpacity(0.12),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (selected ? primaryColor : greenCardColor).value.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: selected ? primaryColor.value : greenCardColor.value, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                  Text(subtitle, style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey2.value)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? primaryColor.value : grey2.value,
              size: 22,
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _CheckoutValidators {
  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    if (v.length < 2) return 'Enter at least 2 characters';
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? address(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Street address is required';
    if (v.length < 5) return 'Enter a complete address';
    return null;
  }

  static String? city(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'City is required';
    return null;
  }

  static String? zip(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length < 3) return 'Enter a valid zip/postal code';
    return null;
  }
}
