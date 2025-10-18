/// Shop Model - Represents a shop from the API
class ShopModel {
  String? id;
  String? shopName;
  String? villageId;
  String? categoryId;
  String? profileImage;
  String? coverImage;
  String? description;
  String? ownerId;
  bool? isVerified;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  ShopModel({
    this.id,
    this.shopName,
    this.villageId,
    this.categoryId,
    this.profileImage,
    this.coverImage,
    this.description,
    this.ownerId,
    this.isVerified,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert JSON to ShopModel
  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      id: json['_id'] ?? json['id'],
      shopName: json['shopName'],
      // Handle villageId - can be string or object
      villageId: _extractId(json['villageId']),
      // Handle categoryId - can be string or object
      categoryId: _extractId(json['categoryId']),
      profileImage: json['profileImage'],
      coverImage: json['coverImage'],
      description: json['description'],
      ownerId: json['ownerId'],
      isVerified: json['isVerified'],
      status: json['status'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  /// Helper method to extract ID from either string or object
  static String? _extractId(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      return value['_id'] ?? value['id'];
    }
    return null;
  }

  /// Convert ShopModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopName': shopName,
      'villageId': villageId,
      'categoryId': categoryId,
      'profileImage': profileImage,
      'coverImage': coverImage,
      'description': description,
      'ownerId': ownerId,
      'isVerified': isVerified,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'ShopModel(id: $id, shopName: $shopName, villageId: $villageId, categoryId: $categoryId)';
  }
}






