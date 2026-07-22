import 'package:cloth_shop_flutter/Constants/api_constants.dart';

class UserModel {
  final String? id;
  final String? email;
  final String? name;
  final String? pic;
  final String? color;
  final bool? isEmailVerified;
  final bool? isDeleted;
  final String? fullName;
  final String? phoneNumber;
  final String? village;
  final String? country;
  final String? homeAddress;
  final String? profilePic;
  final String? zipcode;
  final String? userLevel;
  final String? userStatus;
  final String? userRole;
  final int? sellOrders;
  final int? buyOrders;
  final List<dynamic>? wishlist;
  final List<dynamic>? cart;
  final String? twoFactorSecret;
  final bool? isTwoFactorEnabled;
  final bool? isBiometric;
  final String? createdAt;
  final String? updatedAt;

  UserModel({
    this.id,
    this.email,
    this.name,
    this.pic,
    this.color,
    this.isEmailVerified,
    this.isDeleted,
    this.fullName,
    this.phoneNumber,
    this.village,
    this.country,
    this.homeAddress,
    this.profilePic,
    this.zipcode,
    this.userLevel,
    this.userStatus,
    this.userRole,
    this.sellOrders,
    this.buyOrders,
    this.wishlist,
    this.cart,
    this.twoFactorSecret,
    this.isTwoFactorEnabled,
    this.isBiometric,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'],
      email: json['email'],
      name: json['name'],
      pic: json['pic'],
      color: json['color'],
      isEmailVerified: json['isEmailVerified'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      village: json['village'],
      country: json['country'],
      homeAddress: json['homeAddress'],
      profilePic: ApiConstants.fixMediaUrl(json['profilePic']),
      zipcode: json['zipcode'],
      userLevel: json['userLevel'] ?? 'beginner',
      userStatus: json['userStatus'] ?? 'active',
      userRole: json['userRole'] ?? 'normal',
      sellOrders: json['sellOrders'] ?? 0,
      buyOrders: json['buyOrders'] ?? 0,
      wishlist: json['wishlist'] ?? [],
      cart: json['cart'] ?? [],
      twoFactorSecret: json['twoFactorSecret'],
      isTwoFactorEnabled: json['isTwoFactorEnabled'] ?? false,
      isBiometric: json['isBiometric'] ?? false,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'pic': pic,
      'color': color,
      'isEmailVerified': isEmailVerified,
      'isDeleted': isDeleted,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'village': village,
      'country': country,
      'homeAddress': homeAddress,
      'profilePic': profilePic,
      'zipcode': zipcode,
      'userLevel': userLevel,
      'userStatus': userStatus,
      'userRole': userRole,
      'sellOrders': sellOrders,
      'buyOrders': buyOrders,
      'wishlist': wishlist,
      'cart': cart,
      'twoFactorSecret': twoFactorSecret,
      'isTwoFactorEnabled': isTwoFactorEnabled,
      'isBiometric': isBiometric,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Copy with method for easy model updates
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? pic,
    String? color,
    bool? isEmailVerified,
    bool? isDeleted,
    String? fullName,
    String? phoneNumber,
    String? village,
    String? country,
    String? homeAddress,
    String? profilePic,
    String? zipcode,
    String? userLevel,
    String? userStatus,
    String? userRole,
    int? sellOrders,
    int? buyOrders,
    List<dynamic>? wishlist,
    List<dynamic>? cart,
    String? twoFactorSecret,
    bool? isTwoFactorEnabled,
    bool? isBiometric,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      pic: pic ?? this.pic,
      color: color ?? this.color,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isDeleted: isDeleted ?? this.isDeleted,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      village: village ?? this.village,
      country: country ?? this.country,
      homeAddress: homeAddress ?? this.homeAddress,
      profilePic: profilePic ?? this.profilePic,
      zipcode: zipcode ?? this.zipcode,
      userLevel: userLevel ?? this.userLevel,
      userStatus: userStatus ?? this.userStatus,
      userRole: userRole ?? this.userRole,
      sellOrders: sellOrders ?? this.sellOrders,
      buyOrders: buyOrders ?? this.buyOrders,
      wishlist: wishlist ?? this.wishlist,
      cart: cart ?? this.cart,
      twoFactorSecret: twoFactorSecret ?? this.twoFactorSecret,
      isTwoFactorEnabled: isTwoFactorEnabled ?? this.isTwoFactorEnabled,
      isBiometric: isBiometric ?? this.isBiometric,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Getters for commonly used computed values
  String get displayName => fullName?.isNotEmpty == true ? fullName! : (name?.isNotEmpty == true ? name! : email ?? 'User');
  String get displayPicture => profilePic?.isNotEmpty == true ? profilePic! : pic ?? '';
  bool get isVerified => isEmailVerified ?? false;
  bool get has2FAEnabled => isTwoFactorEnabled ?? false;
  int get totalOrders => (sellOrders ?? 0) + (buyOrders ?? 0);
  int get wishlistCount => wishlist?.length ?? 0;
  int get cartCount => cart?.length ?? 0;
  
  /// Check if user has completed their profile
  /// Profile is considered complete if all required fields are filled
  bool get isProfileComplete {
    return fullName != null && fullName!.isNotEmpty &&
           phoneNumber != null && phoneNumber!.isNotEmpty &&
           village != null && village!.isNotEmpty &&
           country != null && country!.isNotEmpty &&
           homeAddress != null && homeAddress!.isNotEmpty &&
           zipcode != null && zipcode!.isNotEmpty;
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, name: $name, isEmailVerified: $isEmailVerified)';
  }
}
