import '../../Models/Order/order_model.dart';
import '../dataService.dart';

/// OrderApiService - Handles all order-related API calls
class OrderApiService {
  /// Create a new order
  Future<OrderModel?> createOrder({
    required String buyerId,
    required String sellerId,
    required String shopId,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double deliveryFee,
    required double discount,
    required double total,
    required String currency,
    required String paymentMethod,
    required ShippingAddress shippingAddress,
    String? notes,
  }) async {
    try {
      print('📦 Creating order...');
      print('   Buyer: $buyerId, Shop: $shopId');
      print('   Total: $currency $total');

      final body = {
        'buyerId': buyerId,
        'sellerId': sellerId,
        'shopId': shopId,
        'items': items,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'discount': discount,
        'total': total,
        'currency': currency,
        'paymentMethod': paymentMethod,
        'shippingAddress': shippingAddress.toJson(),
        'status': 'pending',
        'paymentStatus': paymentMethod == 'cashOnDelivery' ? 'pending' : 'pending',
        if (notes != null) 'notes': notes,
      };

      print('📦 Request body: $body');

      final result = await DataService().genericDioPostCall('/orders', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Order created successfully');
        print('📦 Response data: ${result.data}');

        var orderData = result.data;
        if (result.data is Map && result.data['data'] != null) {
          orderData = result.data['data'];
        }

        if (orderData != null) {
          try {
            final order = OrderModel.fromJson(orderData);
            print('✅ Order parsed: ${order.orderNumber} (ID: ${order.id})');
            return order;
          } catch (e) {
            print('❌ Error parsing order: $e');
            return null;
          }
        }
        return null;
      } else {
        print('⚠️ Order creation failed with status: ${result?.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Create Order Exception: $e');
      return null;
    }
  }

  /// Get all orders for a user (buyer or seller)
  Future<List<OrderModel>> getUserOrders({String? userId, String? shopId, String? status, int limit = 20, int offset = 0}) async {
    List<OrderModel> orders = [];

    try {
      print('📦 Fetching user orders...');
      print('   User ID: $userId, Shop ID: $shopId, Status: $status');

      String queryParams = 'limit=$limit&offset=$offset';
      if (userId != null) queryParams += '&userId=$userId';
      if (shopId != null) queryParams += '&shopId=$shopId';
      if (status != null) queryParams += '&status=$status';

      await DataService()
          .genericDioGetCall('/orders?$queryParams')
          .then((value) {
            if (value != null && value.statusCode != null) {
              if (value.statusCode! <= 201) {
                print('✅ Orders fetched successfully');
                print('📦 Response data: ${value.data}');

                var ordersData = value.data;
                if (value.data is Map && value.data['data'] != null) {
                  ordersData = value.data['data'];
                }

                if (ordersData is List) {
                  try {
                    orders = ordersData
                        .map((item) {
                          try {
                            return OrderModel.fromJson(item);
                          } catch (e) {
                            print('❌ Error parsing order item: $e');
                            return null;
                          }
                        })
                        .whereType<OrderModel>()
                        .toList();
                    print('✅ Parsed ${orders.length} orders');
                  } catch (e) {
                    print('❌ Error parsing orders list: $e');
                    orders = [];
                  }
                } else {
                  print('ℹ️ No orders found or empty list');
                  orders = [];
                }
              } else {
                print('⚠️ Orders fetch failed with status: ${value.statusCode}');
              }
            }
          })
          .catchError((err) {
            print('❌ Get User Orders Service Error: $err');
            orders = [];
          });
    } catch (e) {
      print('❌ Get User Orders Exception: $e');
      orders = [];
    }

    return orders;
  }

  /// Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    OrderModel? order;

    try {
      print('📦 Fetching order: $orderId');

      await DataService()
          .genericDioGetCall('/orders/$orderId')
          .then((value) {
            if (value != null && value.statusCode != null) {
              if (value.statusCode! <= 201) {
                print('✅ Order fetched successfully');
                print('📦 Response data: ${value.data}');

                var orderData = value.data;
                if (value.data is Map && value.data['data'] != null) {
                  orderData = value.data['data'];
                }

                if (orderData != null) {
                  try {
                    order = OrderModel.fromJson(orderData);
                    print('✅ Order parsed: ${order?.orderNumber} (ID: ${order?.id})');
                  } catch (e) {
                    print('❌ Error parsing order: $e');
                    order = null;
                  }
                }
              } else {
                print('⚠️ Order fetch failed with status: ${value.statusCode}');
              }
            }
          })
          .catchError((err) {
            print('❌ Get Order Service Error: $err');
            order = null;
          });
    } catch (e) {
      print('❌ Get Order Exception: $e');
      order = null;
    }

    return order;
  }

  /// Update order status
  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      print('📦 Updating order status: $orderId -> $status');

      final body = {'status': status};

      final result = await DataService().genericDioPutCall('/orders/$orderId/status', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Order status updated successfully');
        return true;
      } else {
        print('⚠️ Order status update failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Update Order Status Exception: $e');
      return false;
    }
  }

  /// Cancel order
  Future<bool> cancelOrder(String orderId) async {
    try {
      print('📦 Cancelling order: $orderId');

      final result = await DataService().genericDioPutCall('/orders/$orderId/cancel', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Order cancelled successfully');
        return true;
      } else {
        print('⚠️ Order cancellation failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Cancel Order Exception: $e');
      return false;
    }
  }

  /// Create Stripe payment intent
  Future<Map<String, dynamic>?> createStripePaymentIntent({required String orderId, required double amount, required String currency}) async {
    try {
      print('💳 Creating Stripe payment intent...');
      print('   Order ID: $orderId, Amount: $currency $amount');

      final body = {'orderId': orderId, 'amount': amount, 'currency': currency.toLowerCase()};

      final result = await DataService().genericDioPostCall('/orders/stripe/create-payment-intent', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Payment intent created successfully');
        var data = result.data;
        if (result.data is Map && result.data['data'] != null) {
          data = result.data['data'];
        }
        return data is Map ? Map<String, dynamic>.from(data) : null;
      } else {
        print('⚠️ Payment intent creation failed with status: ${result?.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Create Payment Intent Exception: $e');
      return null;
    }
  }

  /// Confirm Stripe payment
  Future<bool> confirmStripePayment({required String orderId, required String paymentIntentId}) async {
    try {
      print('💳 Confirming Stripe payment...');
      print('   Order ID: $orderId, Payment Intent: $paymentIntentId');

      final body = {'orderId': orderId, 'paymentIntentId': paymentIntentId};

      final result = await DataService().genericDioPostCall('/orders/stripe/confirm-payment', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Payment confirmed successfully');
        return true;
      } else {
        print('⚠️ Payment confirmation failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Confirm Payment Exception: $e');
      return false;
    }
  }
}
