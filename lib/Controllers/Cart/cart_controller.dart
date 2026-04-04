import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Models/Cart/cart_item_model.dart';
import '../../Models/Product/product_model.dart';
import '../../Constants/colors.dart';

/// CartController - Manages shopping cart state and operations
class CartController extends GetxController {
  // Observable list of cart items
  final RxList<CartItem> cartItems = <CartItem>[].obs;

  // Observable for cart total
  final RxDouble cartTotal = 0.0.obs;

  // Observable for cart item count
  final RxInt cartItemCount = 0.obs;

  // Observable for loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _updateCartTotals();
  }

  /// Add product to cart
  Future<bool> addToCart(ProductModel product, {int quantity = 1, String? size, String? color}) async {
    try {
      print('🛒 Adding to cart: ${product.name} (ID: ${product.id})');
      print('   Quantity: $quantity, Stock: ${product.stock}');
      isLoading.value = true;

      // Check if product is in stock (only if stock is explicitly set)
      if (product.stock != null && product.stock! <= 0) {
        print('❌ Product out of stock');
        controllerToast(
          'Out of Stock',
          'This product is currently out of stock',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        isLoading.value = false;
        return false;
      }

      // Check if item already exists in cart
      final existingItemIndex = cartItems.indexWhere((item) {
        return item.product.id == product.id && item.selectedSize == (size ?? product.size) && item.selectedColor == (color ?? product.color);
      });

      if (existingItemIndex != -1) {
        // Update quantity if item exists
        final existingItem = cartItems[existingItemIndex];
        final newQuantity = existingItem.quantity + quantity;

        // Check stock availability
        if (product.stock != null && newQuantity > product.stock!) {
          controllerToast(
            'Stock Limit',
            'Only ${product.stock} items available in stock',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: redCardColor.value,
            colorText: btnTxtColor.value,
            margin: const EdgeInsets.all(10),
            duration: const Duration(seconds: 2),
          );
          return false;
        }

        cartItems[existingItemIndex] = existingItem.copyWith(quantity: newQuantity);
        print('✅ Updated existing cart item quantity to $newQuantity');
      } else {
        // Add new item to cart
        final cartItem = CartItem.fromProduct(product, quantity: quantity, size: size, color: color);
        cartItems.add(cartItem);
        print('✅ Added new item to cart. Total items: ${cartItems.length}');
      }

      _updateCartTotals();
      print('🛒 Cart total: ${cartTotal.value}, Item count: ${cartItemCount.value}');
      isLoading.value = false;
      return true;
    } catch (e) {
      print('❌ Error adding to cart: $e');
      isLoading.value = false;
      return false;
    }
  }

  /// Remove item from cart
  void removeFromCart(String cartItemId) {
    cartItems.removeWhere((item) => item.id == cartItemId);
    _updateCartTotals();
  }

  /// Update item quantity
  void updateQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(cartItemId);
      return;
    }

    final itemIndex = cartItems.indexWhere((item) => item.id == cartItemId);
    if (itemIndex != -1) {
      final item = cartItems[itemIndex];

      // Check stock availability
      if (item.product.stock != null && newQuantity > item.product.stock!) {
        controllerToast(
          'Stock Limit',
          'Only ${item.product.stock} items available in stock',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return;
      }

      cartItems[itemIndex] = item.copyWith(quantity: newQuantity);
      _updateCartTotals();
    }
  }

  /// Increase quantity by 1
  void increaseQuantity(String cartItemId) {
    final itemIndex = cartItems.indexWhere((item) => item.id == cartItemId);
    if (itemIndex != -1) {
      final item = cartItems[itemIndex];
      updateQuantity(cartItemId, item.quantity + 1);
    }
  }

  /// Decrease quantity by 1
  void decreaseQuantity(String cartItemId) {
    final itemIndex = cartItems.indexWhere((item) => item.id == cartItemId);
    if (itemIndex != -1) {
      final item = cartItems[itemIndex];
      if (item.quantity > 1) {
        updateQuantity(cartItemId, item.quantity - 1);
      } else {
        removeFromCart(cartItemId);
      }
    }
  }

  /// Clear entire cart
  void clearCart() {
    cartItems.clear();
    _updateCartTotals();
  }

  /// Check if product is in cart
  bool isInCart(ProductModel product, {String? size, String? color}) {
    return cartItems.any((item) {
      return item.product.id == product.id && item.selectedSize == (size ?? product.size) && item.selectedColor == (color ?? product.color);
    });
  }

  /// Get quantity of product in cart
  int getProductQuantity(ProductModel product, {String? size, String? color}) {
    final item = cartItems.firstWhereOrNull((item) {
      return item.product.id == product.id && item.selectedSize == (size ?? product.size) && item.selectedColor == (color ?? product.color);
    });
    return item?.quantity ?? 0;
  }

  /// Update cart totals
  void _updateCartTotals() {
    cartTotal.value = cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    cartItemCount.value = cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Get cart items count (total quantity)
  int get totalItems => cartItemCount.value;

  /// Get cart total price
  double get totalPrice => cartTotal.value;

  /// Get formatted cart total
  String get formattedTotalPrice {
    if (cartItems.isEmpty) return 'PKR 0.00';
    final currency = cartItems.first.product.currency ?? 'PKR';
    return '$currency ${cartTotal.value.toStringAsFixed(2)}';
  }

  /// Check if cart is empty
  bool get isEmpty => cartItems.isEmpty;
}
