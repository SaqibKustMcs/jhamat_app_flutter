import '../../Constants/api_constants.dart';

/// Backend: GET /orders/:id/reviewable
class ReviewableItem {
  final String productId;
  final String productName;
  final String image;
  final bool alreadyReviewed;

  ReviewableItem({
    required this.productId,
    required this.productName,
    required this.image,
    required this.alreadyReviewed,
  });

  factory ReviewableItem.fromJson(Map<String, dynamic> json) {
    return ReviewableItem(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Product',
      image: ApiConstants.fixMediaUrl(json['image']?.toString()),
      alreadyReviewed: json['alreadyReviewed'] == true,
    );
  }
}

class ReviewableOrderResponse {
  final bool canReview;
  final String? reason;
  final List<ReviewableItem> items;

  ReviewableOrderResponse({
    required this.canReview,
    this.reason,
    required this.items,
  });

  factory ReviewableOrderResponse.fromJson(Map<String, dynamic> json) {
    final list = json['items'];
    final items = list is List
        ? list
            .map((e) => ReviewableItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <ReviewableItem>[];
    return ReviewableOrderResponse(
      canReview: json['canReview'] == true,
      reason: json['reason']?.toString(),
      items: items,
    );
  }
}

/// Single review from GET /products/:id/reviews
class ProductReviewEntry {
  final String id;
  final int rating;
  final String comment;
  final String buyerId;
  final String? createdAt;

  ProductReviewEntry({
    required this.id,
    required this.rating,
    required this.comment,
    required this.buyerId,
    this.createdAt,
  });

  factory ProductReviewEntry.fromJson(Map<String, dynamic> json) {
    return ProductReviewEntry(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      rating: () {
        final raw = json['rating'];
        if (raw is! num) return 0;
        return raw.round().clamp(0, 5);
      }(),
      comment: json['comment']?.toString() ?? '',
      buyerId: json['buyerId']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class ProductReviewsPage {
  final List<ProductReviewEntry> reviews;
  final int total;

  ProductReviewsPage({required this.reviews, required this.total});

  factory ProductReviewsPage.fromJson(Map<String, dynamic> json) {
    final raw = json['reviews'];
    final list = raw is List
        ? raw
            .map((e) => ProductReviewEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <ProductReviewEntry>[];
    final total = json['total'];
    return ProductReviewsPage(
      reviews: list,
      total: total is int ? total : int.tryParse(total?.toString() ?? '') ?? list.length,
    );
  }
}
