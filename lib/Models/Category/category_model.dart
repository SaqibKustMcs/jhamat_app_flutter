/// Category Model - Represents a category in the shop
class CategoryModel {
  final String? id;
  final String name;
  final String type; // SHOP_CATEGORY, PRODUCT_CATEGORY, SUBCATEGORY
  final String? shopCategoryId;
  final String? productCategoryId;
  final String? parentCategoryId;
  final String status; // ACTIVE, INACTIVE
  final String? description;
  final String? icon;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Populated parent information
  final CategoryInfo? shopCategory;
  final CategoryInfo? productCategory;
  final CategoryInfo? parentCategory;

  CategoryModel({
    this.id,
    required this.name,
    required this.type,
    this.shopCategoryId,
    this.productCategoryId,
    this.parentCategoryId,
    this.status = 'ACTIVE',
    this.description,
    this.icon,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
    this.shopCategory,
    this.productCategory,
    this.parentCategory,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'],
      name: json['name'] ?? '',
      type: json['type'] ?? 'SHOP_CATEGORY',
      shopCategoryId: _extractId(json['shopCategoryId']),
      productCategoryId: _extractId(json['productCategoryId']),
      parentCategoryId: _extractId(json['parentCategoryId']),
      status: json['status'] ?? 'ACTIVE',
      description: json['description'],
      icon: json['icon'],
      sortOrder: json['sortOrder'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      shopCategory: json['shopCategory'] != null && json['shopCategory'] is Map ? CategoryInfo.fromJson(json['shopCategory']) : null,
      productCategory: json['productCategory'] != null && json['productCategory'] is Map ? CategoryInfo.fromJson(json['productCategory']) : null,
      parentCategory: json['parentCategory'] != null && json['parentCategory'] is Map ? CategoryInfo.fromJson(json['parentCategory']) : null,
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
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      if (shopCategoryId != null) 'shopCategoryId': shopCategoryId,
      if (productCategoryId != null) 'productCategoryId': productCategoryId,
      if (parentCategoryId != null) 'parentCategoryId': parentCategoryId,
      'status': status,
      if (description != null && description!.isNotEmpty) 'description': description,
      if (icon != null && icon!.isNotEmpty) 'icon': icon,
      'sortOrder': sortOrder,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? type,
    String? shopCategoryId,
    String? productCategoryId,
    String? parentCategoryId,
    String? status,
    String? description,
    String? icon,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      shopCategoryId: shopCategoryId ?? this.shopCategoryId,
      productCategoryId: productCategoryId ?? this.productCategoryId,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      status: status ?? this.status,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// CategoryInfo - Simplified category info for nested references
class CategoryInfo {
  final String id;
  final String name;
  final String type;

  CategoryInfo({
    required this.id,
    required this.name,
    required this.type,
  });

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
    };
  }
}






