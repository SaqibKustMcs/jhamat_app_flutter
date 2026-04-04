import '../Product/product_model.dart';

class CartItem {
  final String id;
  final ProductModel product;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;
  final DateTime addedAt;

  CartItem({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.selectedSize,
    this.selectedColor,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  /// Create CartItem from ProductModel
  factory CartItem.fromProduct(ProductModel product, {int quantity = 1, String? size, String? color}) {
    return CartItem(
      id: '${product.id}_${size ?? ''}_${color ?? ''}',
      product: product,
      quantity: quantity,
      selectedSize: size ?? product.size,
      selectedColor: color ?? product.color,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'quantity': quantity,
      'price': product.effectivePrice,   // per-unit price — required by backend DTO
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? '',
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      selectedSize: json['selectedSize'],
      selectedColor: json['selectedColor'],
      addedAt: json['addedAt'] != null ? DateTime.parse(json['addedAt']) : DateTime.now(),
    );
  }

  /// Copy with method
  CartItem copyWith({
    String? id,
    ProductModel? product,
    int? quantity,
    String? selectedSize,
    String? selectedColor,
    DateTime? addedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Get total price for this item
  double get totalPrice => (product.effectivePrice * quantity);

  /// Get formatted total price
  String get formattedTotalPrice => '${product.currency ?? 'PKR'} ${totalPrice.toStringAsFixed(2)}';

  /// Check if item is the same (same product, size, and color)
  bool isSameItem(CartItem other) {
    return product.id == other.product.id &&
        selectedSize == other.selectedSize &&
        selectedColor == other.selectedColor;
  }
}

