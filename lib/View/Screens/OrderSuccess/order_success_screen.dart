import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderSuccessScreen extends StatefulWidget {
  final String orderNumber;
  final double totalAmount;
  final String currency;
  final String paymentMethodLabel;
  final bool isPaid;

  const OrderSuccessScreen({
    super.key,
    required this.orderNumber,
    required this.totalAmount,
    required this.currency,
    this.paymentMethodLabel = 'Cash on Delivery',
    this.isPaid = false,
  });

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // ── Animated success icon ─────────────────────────────────
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: greenCardColor.value.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_circle_rounded, size: 72, color: greenCardColor.value),
                ),
              ),
              const SizedBox(height: 28),

              // ── Title ─────────────────────────────────────────────────
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      'Order Placed!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Nunito Sans',
                        color: darkGrey.value,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your order has been placed successfully.\nWe\'ll get it to you soon.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Nunito Sans',
                        color: grey3.value,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Order info card ───────────────────────────────────────
              FadeTransition(
                opacity: _fadeAnim,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: lightGrey.value,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: grey2.value.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(label: 'Order Number', value: widget.orderNumber),
                      Divider(color: grey2.value.withOpacity(0.2), height: 24),
                      _InfoRow(label: 'Total Amount', value: '${widget.currency} ${widget.totalAmount.toStringAsFixed(0)}'),
                      Divider(color: grey2.value.withOpacity(0.2), height: 24),
                      _InfoRow(label: 'Payment Method', value: widget.paymentMethodLabel),
                      Divider(color: grey2.value.withOpacity(0.2), height: 24),
                      _InfoRow(
                        label: 'Status',
                        value: widget.isPaid ? 'Paid' : 'Pending',
                        valueColor: widget.isPaid ? greenCardColor.value : Colors.orange.shade600,
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // ── CTA button ────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Get.until((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor.value,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue Shopping',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito Sans',
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, fontFamily: 'Nunito Sans', color: grey2.value)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFamily: 'Nunito Sans',
            color: valueColor ?? darkGrey.value,
          ),
        ),
      ],
    );
  }
}
