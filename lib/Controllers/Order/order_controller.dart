import 'package:cloth_shop_flutter/Models/Cart/cart_item_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Models/Order/order_model.dart';
import '../../Services/Api/order_api_service.dart';
import '../../Controllers/Cart/cart_controller.dart';
import '../../Controllers/Auth/auth_controller.dart';
import '../../Controllers/Shop/shop_controller.dart';
import '../../Constants/colors.dart';

/// OrderController - Manages order state and operations
class OrderController extends GetxController {
  final OrderApiService _orderApiService = OrderApiService();
  final CartController _cartController = Get.find<CartController>();
  final AuthController _authController = Get.find<AuthController>();

  // Observable list of orders
  final RxList<OrderModel> buyerOrders = <OrderModel>[].obs;
  final RxList<OrderModel> sellerOrders = <OrderModel>[].obs;

  // Observable for loading state
  final RxBool isLoading = false.obs;
  final RxBool isCreatingOrder = false.obs;

  // Selected order for details
  final Rx<OrderModel?> selectedOrder = Rx<OrderModel?>(null);

  @override
  void onInit() {
    super.onInit();
    // Fetch orders when controller initializes
    fetchBuyerOrders();
  }

  /// Create order from cart
  Future<OrderModel?> createOrder({
    required ShippingAddress shippingAddress,
    required PaymentMethod paymentMethod,
    String? notes,
    bool clearCart = true,
  }) async {
    try {
      isCreatingOrder.value = true;

      final currentUser = _authController.currentUser.value;
      if (currentUser == null || currentUser.id == null) {
        controllerToast(
          'Error',
          'Please login to create an order',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return null;
      }

      if (_cartController.cartItems.isEmpty) {
        controllerToast(
          'Empty Cart',
          'Your cart is empty',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return null;
      }

      // Group items by shop
      final Map<String, List<CartItem>> itemsByShop = {};
      for (var item in _cartController.cartItems) {
        final shopId = item.product.shopId ?? 'unknown';
        if (!itemsByShop.containsKey(shopId)) {
          itemsByShop[shopId] = [];
        }
        itemsByShop[shopId]!.add(item);
      }

      // Create orders for each shop
      List<OrderModel> createdOrders = [];

      for (var entry in itemsByShop.entries) {
        final shopId = entry.key;
        final items = entry.value;

        if (items.isEmpty) continue;

        // Resolve actual seller (shop owner) ID
        final shopController = Get.isRegistered<ShopController>() ? Get.find<ShopController>() : null;
        final shop = shopController?.allShops.firstWhereOrNull((s) => s.id == shopId);
        final sellerId = shop?.ownerId ?? shopId;

        // Calculate totals
        final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
        final deliveryFee = 10.0; // Fixed delivery fee
        final discount = subtotal * 0.1; // 10% discount
        final total = subtotal + deliveryFee - discount;
        final currency = items.first.product.currency ?? 'PKR';

        // Convert items to JSON
        final itemsJson = items.map((item) => item.toJson()).toList();

        // Create order
        final order = await _orderApiService.createOrder(
          buyerId: currentUser.id!,
          sellerId: sellerId,
          shopId: shopId,
          items: itemsJson,
          subtotal: subtotal,
          deliveryFee: deliveryFee,
          discount: discount,
          total: total,
          currency: currency,
          paymentMethod: paymentMethod.name,
          shippingAddress: shippingAddress,
          notes: notes,
        );

        if (order != null) {
          createdOrders.add(order);
        }
      }

      if (createdOrders.isEmpty) {
        controllerToast(
          'Error',
          'Failed to create order',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        isCreatingOrder.value = false;
        return null;
      }

      if (clearCart) {
        _cartController.clearCart();
      }

      // Refresh orders. A refresh failure must never make a created order look
      // like a failed one.
      try {
        await fetchBuyerOrders();
      } catch (e) {
        print('⚠️ Order refresh after create failed: $e');
      }

      isCreatingOrder.value = false;

      if (clearCart) {
        // Show success message
        controllerToast(
          'Order Created',
          'Your order has been placed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
          icon: Icon(Icons.check_circle, color: btnTxtColor.value),
        );
      }

      return createdOrders.first; // Return first order (or handle multiple orders)
    } catch (e) {
      print('❌ Error creating order: $e');
      isCreatingOrder.value = false;
      controllerToast(
        'Error',
        'An error occurred while creating order',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: redCardColor.value,
        colorText: btnTxtColor.value,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return null;
    }
  }

  /// Fetch buyer orders
  Future<void> fetchBuyerOrders({String? status}) async {
    try {
      isLoading.value = true;

      final currentUser = _authController.currentUser.value;
      if (currentUser == null || currentUser.id == null) {
        buyerOrders.clear();
        isLoading.value = false;
        return;
      }

      final orders = await _orderApiService.getUserOrders(userId: currentUser.id, status: status);

      buyerOrders.value = orders;
    } catch (e) {
      print('❌ Error fetching buyer orders: $e');
      buyerOrders.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch seller orders
  Future<void> fetchSellerOrders({String? shopId, String? status}) async {
    try {
      isLoading.value = true;

      final orders = await _orderApiService.getUserOrders(shopId: shopId, status: status);

      sellerOrders.value = orders;
    } catch (e) {
      print('❌ Error fetching seller orders: $e');
      sellerOrders.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      isLoading.value = true;
      final order = await _orderApiService.getOrderById(orderId);
      if (order != null) {
        selectedOrder.value = order;
      }
      return order;
    } catch (e) {
      print('❌ Error fetching order: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Update order status (for seller)
  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      isLoading.value = true;

      final success = await _orderApiService.updateOrderStatus(orderId, status.name);

      if (success) {
        // Refresh orders
        await fetchBuyerOrders();
        await fetchSellerOrders();

        controllerToast(
          'Success',
          'Order status updated',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
      }

      return success;
    } catch (e) {
      print('❌ Error updating order status: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Cancel order (for buyer)
  Future<bool> cancelOrder(String orderId) async {
    try {
      isLoading.value = true;

      final success = await _orderApiService.cancelOrder(orderId);

      if (success) {
        // Refresh orders
        await fetchBuyerOrders();

        controllerToast(
          'Success',
          'Order cancelled',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
      }

      return success;
    } catch (e) {
      print('❌ Error cancelling order: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Get orders by status
  List<OrderModel> getOrdersByStatus(OrderStatus status) {
    return buyerOrders.where((order) => order.status == status).toList();
  }

  /// Get pending orders count
  int get pendingOrdersCount => buyerOrders.where((order) => order.status == OrderStatus.pending).length;

  /// Get processing orders count
  int get processingOrdersCount => buyerOrders.where((order) => order.status == OrderStatus.processing || order.status == OrderStatus.confirmed).length;
}
