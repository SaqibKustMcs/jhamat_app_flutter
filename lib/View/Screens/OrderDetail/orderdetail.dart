import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Order/order_controller.dart';
import 'package:cloth_shop_flutter/Models/Order/order_model.dart';
import 'package:cloth_shop_flutter/View/Screens/OrderDetail/order_rating_widget.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OrderDetail extends StatelessWidget {
  final OrderModel order;
  const OrderDetail({super.key, required this.order});

  // ── Status helpers ──────────────────────────────────────────────────────────

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:      return Colors.orange.shade600;
      case OrderStatus.confirmed:    return Colors.blue.shade600;
      case OrderStatus.processing:   return Colors.indigo.shade500;
      case OrderStatus.shipped:      return Colors.purple.shade500;
      case OrderStatus.delivered:    return Colors.green.shade600;
      case OrderStatus.cancelled:    return Colors.red.shade500;
      case OrderStatus.refunded:     return Colors.grey.shade500;
    }
  }

  IconData _statusIcon(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:      return Icons.hourglass_top_rounded;
      case OrderStatus.confirmed:    return Icons.check_circle_outline_rounded;
      case OrderStatus.processing:   return Icons.settings_outlined;
      case OrderStatus.shipped:      return Icons.local_shipping_outlined;
      case OrderStatus.delivered:    return Icons.done_all_rounded;
      case OrderStatus.cancelled:    return Icons.cancel_outlined;
      case OrderStatus.refunded:     return Icons.replay_rounded;
    }
  }

  // ── Progress steps ──────────────────────────────────────────────────────────

  static const _steps = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.processing,
    OrderStatus.shipped,
    OrderStatus.delivered,
  ];

  int get _currentStep {
    final idx = _steps.indexOf(order.status);
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final orderController = Get.find<OrderController>();
    final color = _statusColor(order.status);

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
                    onTap: Get.back,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      height: 40, width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: grey3.value),
                    ),
                  ),
                  const Spacer(),
                  Text('Order Detail',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Status banner ───────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: color.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                            child: Icon(_statusIcon(order.status), color: color, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(order.statusDisplayName,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: color)),
                                if (order.createdAt != null)
                                  Text('Placed on ${DateFormat('MMM d, yyyy').format(order.createdAt!)}',
                                      style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey3.value)),
                              ],
                            ),
                          ),
                          // Order number copy
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: order.orderNumber ?? ''));
                              Fluttertoast.showToast(msg: 'Copied!', gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.black87, textColor: Colors.white);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(order.orderNumber ?? 'N/A',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                                Row(children: [
                                  Icon(Icons.copy_rounded, size: 11, color: grey2.value),
                                  const SizedBox(width: 2),
                                  Text('Copy', style: TextStyle(fontSize: 10, fontFamily: 'Nunito Sans', color: grey2.value)),
                                ]),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Progress tracker (only for non-cancelled orders) ─
                    if (![OrderStatus.cancelled, OrderStatus.refunded].contains(order.status))
                      _ProgressTracker(currentStep: _currentStep, steps: _steps),

                    const SizedBox(height: 16),

                    // ── Items ───────────────────────────────────────────
                    _SectionTitle('Items (${order.itemCount})'),
                    const SizedBox(height: 10),
                    ...order.items.map((item) {
                      final img = item.product.primaryImage ?? '';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 60, height: 60, color: cardColor.value,
                                child: img.isNotEmpty
                                    ? CachedNetworkImage(imageUrl: img, fit: BoxFit.cover,
                                        placeholder: (_, __) => Container(color: lightGrey.value),
                                        errorWidget: (_, __, ___) => Icon(Icons.image_outlined, color: grey2.value))
                                    : Icon(Icons.shopping_bag_outlined, color: grey2.value),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name ?? 'Product',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value),
                                      maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Qty: ${item.quantity}',
                                          style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey3.value)),
                                      Text('${order.currency} ${item.product.effectivePrice.toStringAsFixed(0)} × ${item.quantity}',
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    if (order.status == OrderStatus.delivered)
                      OrderRatingWidget(order: order),

                    const SizedBox(height: 16),

                    // ── Pricing breakdown ───────────────────────────────
                    _SectionTitle('Order Summary'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: [
                          _PriceRow('Subtotal', '${order.currency} ${order.subtotal.toStringAsFixed(0)}'),
                          const SizedBox(height: 10),
                          _PriceRow('Delivery Fee', '${order.currency} ${order.deliveryFee.toStringAsFixed(0)}'),
                          const SizedBox(height: 10),
                          _PriceRow('Discount', '- ${order.currency} ${order.discount.toStringAsFixed(0)}', color: primaryColor.value),
                          const SizedBox(height: 10),
                          DottedLine(dashColor: grey2.value.withOpacity(0.4)),
                          const SizedBox(height: 10),
                          _PriceRow('Total', '${order.currency} ${order.total.toStringAsFixed(0)}', bold: true),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Payment ─────────────────────────────────────────
                    _SectionTitle('Payment'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.payments_outlined, color: greenCardColor.value, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(order.paymentMethodDisplayName,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: order.paymentStatus == PaymentStatus.paid
                                  ? greenCardColor.value.withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              order.paymentStatus == PaymentStatus.paid ? 'Paid' : 'Pending',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                                color: order.paymentStatus == PaymentStatus.paid ? greenCardColor.value : Colors.orange.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Shipping address ────────────────────────────────
                    if (order.shippingAddress != null) ...[
                      _SectionTitle('Shipping Address'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.person_outline_rounded, color: grey2.value, size: 16),
                              const SizedBox(width: 6),
                              Text(order.shippingAddress!.fullName,
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value)),
                            ]),
                            const SizedBox(height: 6),
                            Row(children: [
                              Icon(Icons.phone_outlined, color: grey2.value, size: 16),
                              const SizedBox(width: 6),
                              Text(order.shippingAddress!.phone,
                                  style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey3.value)),
                            ]),
                            const SizedBox(height: 6),
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Icon(Icons.location_on_outlined, color: grey2.value, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(order.shippingAddress!.fullAddress,
                                    style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey3.value)),
                              ),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ── Cancel button ───────────────────────────────────
                    if (order.canCancel)
                      Obx(() => SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton(
                              onPressed: orderController.isLoading.value
                                  ? null
                                  : () async {
                                      final confirmed = await _showCancelDialog(context);
                                      if (confirmed == true && order.id != null) {
                                        await orderController.cancelOrder(order.id!);
                                        Get.back();
                                      }
                                    },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: primaryColor.value),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: orderController.isLoading.value
                                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(primaryColor.value)))
                                  : Text('Cancel Order',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: primaryColor.value)),
                            ),
                          )),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showCancelDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: background.value,
        title: Text('Cancel Order?', style: TextStyle(fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700, color: darkGrey.value)),
        content: Text('Are you sure you want to cancel this order? This action cannot be undone.',
            style: TextStyle(fontFamily: 'Nunito Sans', fontSize: 14, color: grey3.value)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No, keep it', style: TextStyle(color: grey2.value, fontFamily: 'Nunito Sans')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor.value, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Yes, cancel', style: TextStyle(color: Colors.white, fontFamily: 'Nunito Sans')),
          ),
        ],
      ),
    );
  }
}

// ── Progress tracker ──────────────────────────────────────────────────────────

class _ProgressTracker extends StatelessWidget {
  final int currentStep;
  final List<OrderStatus> steps;

  const _ProgressTracker({required this.currentStep, required this.steps});

  static const _labels = ['Placed', 'Confirmed', 'Processing', 'Shipped', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            final stepIdx = i ~/ 2;
            final done = currentStep > stepIdx;
            return Expanded(
              child: Container(
                height: 2,
                color: done ? primaryColor.value : grey2.value.withOpacity(0.3),
              ),
            );
          }
          final stepIdx = i ~/ 2;
          final done = currentStep >= stepIdx;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? primaryColor.value : lightGrey.value,
                  border: Border.all(color: done ? primaryColor.value : grey2.value.withOpacity(0.4), width: 1.5),
                ),
                child: done
                    ? const Icon(Icons.check, size: 12, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                _labels[stepIdx],
                style: TextStyle(
                  fontSize: 9,
                  fontFamily: 'Nunito Sans',
                  fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                  color: done ? primaryColor.value : grey2.value,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value));
  }
}

class _PriceRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? color;

  const _PriceRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey3.value)),
        Text(value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontFamily: 'Nunito Sans',
              color: color ?? darkGrey.value,
            )),
      ],
    );
  }
}
