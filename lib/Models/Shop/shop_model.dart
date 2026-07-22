import '../Auth/user_model.dart';
import '../../Constants/api_constants.dart';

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
  UserModel? owner; // Populated owner user object
  bool? isVerified;
  List<String>? badges;
  String? status;
  List<String>? followers;
  bool? isFollowing;
  DateTime? createdAt;
  DateTime? updatedAt;

  /// Average rating from all product reviews in this shop (API).
  double? rating;
  /// Total product reviews across the shop (API).
  int? reviewCount;

  /// Stripe Connect — seller payout account.
  bool? stripeOnboardingComplete;
  bool? stripePayoutsEnabled;

  ShopModel({
    this.id,
    this.shopName,
    this.villageId,
    this.categoryId,
    this.profileImage,
    this.coverImage,
    this.description,
    this.ownerId,
    this.owner,
    this.isVerified,
    this.badges,
    this.status,
    this.followers,
    this.isFollowing,
    this.createdAt,
    this.updatedAt,
    this.rating,
    this.reviewCount,
    this.stripeOnboardingComplete,
    this.stripePayoutsEnabled,
  });

  /// Convert JSON to ShopModel
  factory ShopModel.fromJson(Map<String, dynamic> json) {
    // Handle followers - can be array of strings (IDs) or array of objects (populated users)
    List<String>? followersList;
    if (json['followers'] != null && json['followers'] is List) {
      final followers = json['followers'] as List;
      followersList = followers.map((follower) {
        if (follower is String) {
          // Already an ID string
          return follower;
        } else if (follower is Map<String, dynamic>) {
          // Populated user object - extract the ID
          return follower['_id'] ?? follower['id'] ?? '';
        }
        return '';
      }).where((id) => id.isNotEmpty).cast<String>().toList();
    }

    // Handle owner/user - can be string ID or populated user object
    UserModel? ownerUser;
    String? extractedOwnerId;
    
    if (json['user'] != null && json['user'] is Map<String, dynamic>) {
      // Populated user object
      ownerUser = UserModel.fromJson(json['user']);
      extractedOwnerId = ownerUser.id;
    } else if (json['ownerId'] != null) {
      // Just the owner ID
      extractedOwnerId = json['ownerId'] is String ? json['ownerId'] : _extractId(json['ownerId']);
    }

    return ShopModel(
      id: json['_id'] ?? json['id'],
      shopName: json['shopName'],
      // Handle villageId - can be string or object
      villageId: _extractId(json['villageId']),
      // Handle categoryId - can be string or object
      categoryId: _extractId(json['categoryId']),
      profileImage: ApiConstants.fixMediaUrl(json['profileImage']),
      coverImage: ApiConstants.fixMediaUrl(json['coverImage']),
      description: json['description'],
      ownerId: extractedOwnerId,
      owner: ownerUser,
      isVerified: json['isVerified'],
      badges: json['badges'] != null
          ? List<String>.from((json['badges'] as List).whereType<String>())
          : null,
      status: json['status'],
      followers: followersList?.isNotEmpty == true ? followersList : null,
      isFollowing: json['isFollowing'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['reviewCount'] != null ? (json['reviewCount'] as num).toInt() : null,
      stripeOnboardingComplete: json['stripeOnboardingComplete'] as bool?,
      stripePayoutsEnabled: json['stripePayoutsEnabled'] as bool?,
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
      'badges': badges,
      'status': status,
      'followers': followers,
      'isFollowing': isFollowing,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'ShopModel(id: $id, shopName: $shopName, villageId: $villageId, categoryId: $categoryId)';
  }
}






