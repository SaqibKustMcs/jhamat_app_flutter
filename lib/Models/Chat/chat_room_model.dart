import '../../Constants/api_constants.dart';

class ChatRoomModel {
  final String? id;
  final String buyerId;
  final String sellerId;
  final String shopId;
  final LastMessage? lastMessage;
  final UnreadCount unreadCount;
  final bool isActive;
  final List<String> participants;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Populated fields
  final UserInfo? buyer;
  final UserInfo? seller;
  final ShopInfo? shop;

  ChatRoomModel({
    this.id,
    required this.buyerId,
    required this.sellerId,
    required this.shopId,
    this.lastMessage,
    required this.unreadCount,
    required this.isActive,
    required this.participants,
    this.createdAt,
    this.updatedAt,
    this.buyer,
    this.seller,
    this.shop,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['_id'] ?? json['id'],
      buyerId: _extractId(json['buyerId']),
      sellerId: _extractId(json['sellerId']),
      shopId: _extractId(json['shopId']),
      lastMessage: json['lastMessage'] != null 
          ? LastMessage.fromJson(json['lastMessage']) 
          : null,
      unreadCount: UnreadCount.fromJson(json['unreadCount'] ?? {}),
      isActive: json['isActive'] ?? true,
      participants: json['participants'] != null 
          ? List<String>.from(json['participants']) 
          : [],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      buyer: json['buyer'] != null 
          ? UserInfo.fromJson(json['buyer']) 
          : null,
      seller: json['seller'] != null 
          ? UserInfo.fromJson(json['seller']) 
          : null,
      shop: json['shop'] != null 
          ? ShopInfo.fromJson(json['shop']) 
          : null,
    );
  }

  /// Helper method to extract ID from either String or populated Map
  static String _extractId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      return value['_id'] ?? value['id'] ?? '';
    }
    return '';
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'buyerId': buyerId,
      'sellerId': sellerId,
      'shopId': shopId,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount.toJson(),
      'isActive': isActive,
      'participants': participants,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'buyer': buyer?.toJson(),
      'seller': seller?.toJson(),
      'shop': shop?.toJson(),
    };
  }

  ChatRoomModel copyWith({
    String? id,
    String? buyerId,
    String? sellerId,
    String? shopId,
    LastMessage? lastMessage,
    UnreadCount? unreadCount,
    bool? isActive,
    List<String>? participants,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserInfo? buyer,
    UserInfo? seller,
    ShopInfo? shop,
  }) {
    return ChatRoomModel(
      id: id ?? this.id,
      buyerId: buyerId ?? this.buyerId,
      sellerId: sellerId ?? this.sellerId,
      shopId: shopId ?? this.shopId,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      isActive: isActive ?? this.isActive,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      buyer: buyer ?? this.buyer,
      seller: seller ?? this.seller,
      shop: shop ?? this.shop,
    );
  }
}

class LastMessage {
  final String content;
  final String messageType;
  final String senderId;
  final DateTime timestamp;

  LastMessage({
    required this.content,
    required this.messageType,
    required this.senderId,
    required this.timestamp,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      content: json['content'] ?? '',
      messageType: json['messageType'] ?? 'text',
      senderId: json['senderId'] ?? '',
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'messageType': messageType,
      'senderId': senderId,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class UnreadCount {
  final int buyer;
  final int seller;

  UnreadCount({
    required this.buyer,
    required this.seller,
  });

  factory UnreadCount.fromJson(Map<String, dynamic> json) {
    return UnreadCount(
      buyer: json['buyer'] ?? 0,
      seller: json['seller'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'buyer': buyer,
      'seller': seller,
    };
  }
}

class UserInfo {
  final String id;
  final String name;
  final String fullName;
  final String profilePic;

  UserInfo({
    required this.id,
    required this.name,
    required this.fullName,
    required this.profilePic,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      fullName: json['fullName'] ?? '',
      profilePic: json['profilePic'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'fullName': fullName,
      'profilePic': profilePic,
    };
  }
}

class ShopInfo {
  final String id;
  final String shopName;
  final String profileImage;

  ShopInfo({
    required this.id,
    required this.shopName,
    required this.profileImage,
  });

  factory ShopInfo.fromJson(Map<String, dynamic> json) {
    return ShopInfo(
      id: json['_id'] ?? json['id'] ?? '',
      shopName: json['shopName'] ?? '',
      profileImage: ApiConstants.fixMediaUrl(json['profileImage']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'shopName': shopName,
      'profileImage': profileImage,
    };
  }
}
