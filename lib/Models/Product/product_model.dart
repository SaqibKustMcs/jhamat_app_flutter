import 'package:cloth_shop_flutter/Constants/api_constants.dart';

class ProductModel {
  final String? id;
  final String? shopId;
  final String? shopCategoryId;
  final String? productCategoryId;
  final String? subCategoryId;
  final String? name;
  final String? description;
  final List<String>? images;
  final String? video;
  final double? price;
  final double? discountPrice;
  final String? currency;
  final String? sku;
  final int? stock;
  final String? unit;
  final String? status;
  final List<String>? tags;
  final bool? isFeatured;
  final double? weight;
  final ProductDimensions? dimensions;
  final String? warranty;
  final String? brand;
  final String? model;
  final String? color;
  final String? size;
  final String? material;
  final String? condition;
  final String? createdAt;
  final String? updatedAt;

  final double? rating;
  final int? reviewCount;

  ProductModel({
    this.id,
    this.shopId,
    this.shopCategoryId,
    this.productCategoryId,
    this.subCategoryId,
    this.name,
    this.description,
    this.images,
    this.video,
    this.price,
    this.discountPrice,
    this.currency,
    this.sku,
    this.stock,
    this.unit,
    this.status,
    this.tags,
    this.isFeatured,
    this.weight,
    this.dimensions,
    this.warranty,
    this.brand,
    this.model,
    this.color,
    this.size,
    this.material,
    this.condition,
    this.createdAt,
    this.updatedAt,
    this.rating,
    this.reviewCount,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] ?? json['id'],
      shopId: _extractId(json['shopId']),
      shopCategoryId: _extractId(json['shopCategoryId']),
      productCategoryId: _extractId(json['productCategoryId']),
      subCategoryId: _extractId(json['subCategoryId']),
      name: json['name'],
      description: json['description'],
      images: json['images'] != null
          ? List<String>.from(json['images']).map(ApiConstants.fixMediaUrl).toList()
          : null,
      video: json['video'],
      price: json['price']?.toDouble(),
      discountPrice: json['discountPrice']?.toDouble(),
      currency: json['currency'] ?? 'PKR',
      sku: json['sku'],
      stock: json['stock'],
      unit: json['unit'],
      status: json['status'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      isFeatured: json['isFeatured'] ?? false,
      weight: json['weight']?.toDouble(),
      dimensions: json['dimensions'] != null ? ProductDimensions.fromJson(json['dimensions']) : null,
      warranty: json['warranty'],
      brand: json['brand'],
      model: json['model'],
      color: json['color'],
      size: json['size'],
      material: json['material'],
      condition: json['condition'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['reviewCount'] != null ? (json['reviewCount'] as num).toInt() : null,
    );
  }

  /// Helper method to extract ID from either String or Map
  static String? _extractId(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      return value['_id'] ?? value['id'];
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'shopCategoryId': shopCategoryId,
      'productCategoryId': productCategoryId,
      'subCategoryId': subCategoryId,
      'name': name,
      'description': description,
      'images': images,
      'video': video,
      'price': price,
      'discountPrice': discountPrice,
      'currency': currency,
      'sku': sku,
      'stock': stock,
      'unit': unit,
      'status': status,
      'tags': tags,
      'isFeatured': isFeatured,
      'weight': weight,
      'dimensions': dimensions?.toJson(),
      'warranty': warranty,
      'brand': brand,
      'model': model,
      'color': color,
      'size': size,
      'material': material,
      'condition': condition,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  /// Get the primary image
  String? get primaryImage => images?.isNotEmpty == true ? images!.first : null;

  /// Check if product has discount
  bool get hasDiscount => discountPrice != null && discountPrice! < (price ?? 0);

  /// Calculate discount percentage
  double get discountPercentage {
    if (!hasDiscount || price == null || price == 0) return 0;
    return ((price! - discountPrice!) / price!) * 100;
  }

  /// Get effective price (discounted or regular)
  double get effectivePrice => discountPrice ?? price ?? 0;

  /// Check if product is in stock
  bool get inStock => (stock ?? 0) > 0;

  /// Check if product is low on stock (less than 10)
  bool get lowStock => (stock ?? 0) > 0 && (stock ?? 0) < 10;

  /// Check if product is active
  bool get isActive => status?.toUpperCase() == 'ACTIVE';
}

class ProductDimensions {
  final double? length;
  final double? width;
  final double? height;

  ProductDimensions({
    this.length,
    this.width,
    this.height,
  });

  factory ProductDimensions.fromJson(Map<String, dynamic> json) {
    return ProductDimensions(
      length: json['length']?.toDouble(),
      width: json['width']?.toDouble(),
      height: json['height']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'length': length,
      'width': width,
      'height': height,
    };
  }
}

