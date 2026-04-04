import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Models/Order/order_model.dart';
import 'package:cloth_shop_flutter/Models/Review/review_models.dart';
import 'package:cloth_shop_flutter/Services/Api/review_api_service.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
/// Shown on delivered orders: rate each product once (syncs shop + product ratings on API).
class OrderRatingWidget extends StatefulWidget {
  final OrderModel order;

  const OrderRatingWidget({super.key, required this.order});

  @override
  State<OrderRatingWidget> createState() => _OrderRatingWidgetState();
}

class _OrderRatingWidgetState extends State<OrderRatingWidget> {
  final ReviewApiService _api = ReviewApiService();
  ReviewableOrderResponse? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.order.id;
    if (id == null) {
      setState(() => _loading = false);
      return;
    }
    final res = await _api.fetchReviewable(id);
    if (!mounted) return;
    setState(() {
      _data = res;
      _loading = false;
    });
  }

  Future<void> _openRateDialog(ReviewableItem item) async {
    final oid = widget.order.id;
    if (oid == null) return;

    int stars = 5;
    final commentCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Rate ${item.productName}',
            style: const TextStyle(fontFamily: 'Nunito Sans', fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatefulBuilder(
                builder: (context, setLocal) => Row(
                  children: List.generate(5, (i) {
                    final n = i + 1;
                    return IconButton(
                      onPressed: () => setLocal(() => stars = n),
                      icon: Icon(
                        n <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: n <= stars ? Colors.amber.shade700 : grey2.value,
                        size: 32,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Optional comment',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: primaryColor.value),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (submitted != true) return;

    final ok = await _api.submitReview(
      orderId: oid,
      productId: item.productId,
      rating: stars,
      comment: commentCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: 'Thanks for your review!');
      await _load();
    } else {
      Fluttertoast.showToast(msg: 'Could not submit review', backgroundColor: Colors.red.shade700);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.order.status != OrderStatus.delivered) return const SizedBox.shrink();
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(primaryColor.value))),
      );
    }
    final d = _data;
    if (d == null || !d.canReview || d.items.isEmpty) return const SizedBox.shrink();

    final pending = d.items.where((e) => !e.alreadyReviewed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Rate your purchase',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Nunito Sans', color: darkGrey.value),
        ),
        const SizedBox(height: 4),
        Text(
          pending > 0 ? 'Help others — rate products from this order.' : 'All items reviewed. Thank you!',
          style: TextStyle(fontSize: 12, fontFamily: 'Nunito Sans', color: grey3.value),
        ),
        const SizedBox(height: 10),
        ...d.items.map((item) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: lightGrey.value,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.productName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Nunito Sans', color: darkGrey.value),
                  ),
                ),
                if (item.alreadyReviewed)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: greenCardColor.value.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Rated', style: TextStyle(fontSize: 12, color: greenCardColor.value, fontWeight: FontWeight.w600)),
                  )
                else
                  TextButton(
                    onPressed: () => _openRateDialog(item),
                    child: Text('Rate', style: TextStyle(color: primaryColor.value, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
