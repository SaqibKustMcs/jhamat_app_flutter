import 'package:cloth_shop_flutter/Models/Review/review_models.dart';
import 'package:cloth_shop_flutter/Services/dataService.dart';
import 'package:dio/dio.dart';

/// Product reviews: POST /product-reviews, GET reviewable line items.
class ReviewApiService {
  final DataService _ds = DataService();

  Future<ReviewableOrderResponse?> fetchReviewable(String orderId) async {
    try {
      final res = await _ds.genericDioGetCall('/orders/$orderId/reviewable');
      if (res != null &&
          res.statusCode != null &&
          res.statusCode! <= 201 &&
          res.data is Map) {
        final body = res.data as Map<String, dynamic>;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return ReviewableOrderResponse.fromJson(data);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> submitReview({
    required String orderId,
    required String productId,
    required int rating,
    String? comment,
  }) async {
    try {
      final res = await _ds.genericDioPostCall(
        '/product-reviews',
        data: {
          'orderId': orderId,
          'productId': productId,
          'rating': rating,
          if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
        },
      );
      return res != null && res.statusCode != null && res.statusCode! <= 201;
    } on DioException catch (_) {
      return false;
    }
  }

  /// GET /products/:productId/reviews — public list for product detail.
  Future<ProductReviewsPage?> fetchProductReviews(
    String productId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await _ds.genericDioGetCall(
        '/products/$productId/reviews',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      if (res != null &&
          res.statusCode != null &&
          res.statusCode! <= 201 &&
          res.data is Map) {
        final body = res.data as Map<String, dynamic>;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return ProductReviewsPage.fromJson(data);
        }
      }
    } catch (_) {}
    return null;
  }
}
