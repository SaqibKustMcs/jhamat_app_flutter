import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Order/order_controller.dart';
import 'package:cloth_shop_flutter/Models/Order/order_model.dart';
import 'package:cloth_shop_flutter/View/Screens/OrderDetail/orderdetail.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MyOrders extends StatefulWidget {
  final bool backIcon;
  const MyOrders({this.backIcon = false, super.key});

  @override
  State<MyOrders> createState() => _MyOrdersState();
}

class _MyOrdersState extends State<MyOrders> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final OrderController _orderController = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _orderController.fetchBuyerOrders();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<OrderModel> get _activeOrders => _orderController.buyerOrders
      .where(
        (o) => [
          OrderStatus.pending,
          OrderStatus.confirmed,
          OrderStatus.processing,
          OrderStatus.shipped,
        ].contains(o.status),
      )
      .toList();

  List<OrderModel> get _completedOrders =>
      _orderController.buyerOrders.where((o) => o.status == OrderStatus.delivered).toList();

  List<OrderModel> get _cancelledOrders => _orderController.buyerOrders
      .where((o) => [OrderStatus.cancelled, OrderStatus.refunded].contains(o.status))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // ── App bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  widget.backIcon
                      ? InkWell(
                          onTap: Get.back,
                          child: Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: lightGrey.value,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_back, color: grey3.value),
                          ),
                        )
                      : SizedBox(width: 40, height: 40),
                  const Spacer(),
                  Text(
                    'My Orders',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Nunito Sans',
                      color: darkGrey.value,
                    ),
                  ),
                  const Spacer(),
                  // Refresh button
                  Obx(
                    () => InkWell(
                      onTap: _orderController.isLoading.value
                          ? null
                          : _orderController.fetchBuyerOrders,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                        child: _orderController.isLoading.value
                            ? Padding(
                                padding: const EdgeInsets.all(10),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(primaryColor.value),
                                ),
                              )
                            : Icon(Icons.refresh_rounded, color: grey3.value, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Tab bar ─────────────────────────────────────────────────
            Obx(() {
              final active = _activeOrders.length;
              final completed = _completedOrders.length;
              final cancelled = _cancelledOrders.length;
              return TabBar(
                controller: _tabController,
                indicatorColor: primaryColor.value,
                labelColor: darkGrey.value,
                unselectedLabelColor: grey2.value,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                labelPadding: EdgeInsets.zero,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w400,
                ),
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(width: 2, color: primaryColor.value),
                ),
                tabs: [
                  _CountTab(label: 'Active', count: active),
                  _CountTab(label: 'Completed', count: completed),
                  _CountTab(label: 'Cancelled', count: cancelled),
                ],
              );
            }),
            const SizedBox(height: 8),

            // ── Tab content ─────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (_orderController.isLoading.value) {
                  return _buildSkeleton();
                }
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _OrderList(orders: _activeOrders, emptyMessage: 'No active orders'),
                    _OrderList(
                      orders: _completedOrders,
                      emptyMessage: 'No completed orders',
                      showReorder: true,
                    ),
                    _OrderList(orders: _cancelledOrders, emptyMessage: 'No cancelled orders'),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      itemCount: 4,
      itemBuilder: (_, __) => Skeletonizer(
        enabled: true,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 104,
          decoration: BoxDecoration(
            color: lightGrey.value,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

// ── Count tab widget ──────────────────────────────────────────────────────────

class _CountTab extends StatelessWidget {
  final String label;
  final int count;
  const _CountTab({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, overflow: TextOverflow.ellipsis),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: primaryColor.value,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Order list tab ────────────────────────────────────────────────────────────

class _OrderList extends StatelessWidget {
  final List<OrderModel> orders;
  final String emptyMessage;
  final bool showReorder;

  const _OrderList({required this.orders, required this.emptyMessage, this.showReorder = false});

  @override
  Widget build(BuildContext context) {
    final orderController = Get.find<OrderController>();

    if (orders.isEmpty) {
      return _EmptyState(message: emptyMessage);
    }

    return RefreshIndicator(
      color: primaryColor.value,
      onRefresh: orderController.fetchBuyerOrders,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        itemCount: orders.length,
        itemBuilder: (_, i) => RepaintBoundary(
          child: _OrderCard(order: orders[i], showReorder: showReorder),
        ),
      ),
    );
  }
}

// ── Order card ────────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool showReorder;

  const _OrderCard({required this.order, this.showReorder = false});

  Color get _statusColor {
    switch (order.status) {
      case OrderStatus.pending:
        return Colors.orange.shade600;
      case OrderStatus.confirmed:
        return Colors.blue.shade600;
      case OrderStatus.processing:
        return Colors.indigo.shade500;
      case OrderStatus.shipped:
        return Colors.purple.shade500;
      case OrderStatus.delivered:
        return Colors.green.shade600;
      case OrderStatus.cancelled:
        return Colors.red.shade500;
      case OrderStatus.refunded:
        return Colors.grey.shade500;
    }
  }

  String get _firstImage {
    if (order.items.isEmpty) return '';
    return order.items.first.product.primaryImage ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          Get.to(() => OrderDetail(order: order), transition: Transition.rightToLeftWithFade),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            // ── Product image ───────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 68,
                height: 68,
                color: cardColor.value,
                child: _firstImage.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: _firstImage,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: lightGrey.value),
                        errorWidget: (_, __, ___) => Icon(Icons.image_outlined, color: grey2.value),
                      )
                    : Icon(Icons.shopping_bag_outlined, color: grey2.value, size: 28),
              ),
            ),
            const SizedBox(width: 12),

            // ── Info ────────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber ?? order.id ?? 'Order',
                    style: TextStyle(fontSize: 11, fontFamily: 'Nunito Sans', color: grey2.value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.items.isNotEmpty
                              ? (order.items.first.product.name ?? 'Product')
                              : 'Order',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Nunito Sans',
                            color: darkGrey.value,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${order.currency} ${order.total.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Nunito Sans',
                          color: darkGrey.value,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'}',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Nunito Sans',
                          color: grey3.value,
                        ),
                      ),
                      if (showReorder)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: primaryColor.value,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Re-order',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                              color: btnTxtColor.value,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            order.statusDisplayName,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                              color: _statusColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: grey2.value, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
            child: Icon(Icons.receipt_long_outlined, size: 52, color: grey2.value),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Nunito Sans',
              color: darkGrey.value,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your orders will appear here',
            style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value),
          ),
        ],
      ),
    );
  }
}
