import '../../Constants/api_constants.dart';

enum MessageType {
  text,
  image,
  video,
  file,
  voice;

  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.video:
        return 'video';
      case MessageType.file:
        return 'file';
      case MessageType.voice:
        return 'voice';
    }
  }

  static MessageType fromString(String value) {
    switch (value) {
      case 'text':
        return MessageType.text;
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'file':
        return MessageType.file;
      case 'voice':
        return MessageType.voice;
      default:
        return MessageType.text;
    }
  }
}

class MessageModel {
  final String? id;
  final String chatRoomId;
  final String senderId;
  final String receiverId;
  final MessageType messageType;
  final String messageContent;
  final String? mediaUrl;
  final bool isRead;
  final DateTime? readAt;
  final bool isDeleted;
  final DateTime? deletedAt;
  final String? replyTo;
  final MessageMetadata? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Populated fields
  final UserInfo? sender;
  final UserInfo? receiver;

  MessageModel({
    this.id,
    required this.chatRoomId,
    required this.senderId,
    required this.receiverId,
    required this.messageType,
    required this.messageContent,
    this.mediaUrl,
    required this.isRead,
    this.readAt,
    required this.isDeleted,
    this.deletedAt,
    this.replyTo,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.sender,
    this.receiver,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? json['id'],
      chatRoomId: json['chatRoomId'] ?? '',
      senderId: _extractId(json['senderId']),
      receiverId: _extractId(json['receiverId']),
      messageType: MessageType.fromString(json['messageType'] ?? 'text'),
      messageContent: json['messageContent'] ?? '',
      mediaUrl: ApiConstants.fixMediaUrl(json['mediaUrl']),
      isRead: json['isRead'] ?? false,
      readAt: json['readAt'] != null 
          ? DateTime.parse(json['readAt']) 
          : null,
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null 
          ? DateTime.parse(json['deletedAt']) 
          : null,
      replyTo: json['replyTo'],
      metadata: json['metadata'] != null 
          ? MessageMetadata.fromJson(json['metadata']) 
          : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      sender: json['sender'] != null 
          ? UserInfo.fromJson(json['sender']) 
          : null,
      receiver: json['receiver'] != null 
          ? UserInfo.fromJson(json['receiver']) 
          : null,
    );
  }

  /// Helper method to extract ID from either String or Map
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
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageType': messageType.value,
      'messageContent': messageContent,
      'mediaUrl': mediaUrl,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
      'replyTo': replyTo,
      'metadata': metadata?.toJson(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'sender': sender?.toJson(),
      'receiver': receiver?.toJson(),
    };
  }

  MessageModel copyWith({
    String? id,
    String? chatRoomId,
    String? senderId,
    String? receiverId,
    MessageType? messageType,
    String? messageContent,
    String? mediaUrl,
    bool? isRead,
    DateTime? readAt,
    bool? isDeleted,
    DateTime? deletedAt,
    String? replyTo,
    MessageMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserInfo? sender,
    UserInfo? receiver,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageType: messageType ?? this.messageType,
      messageContent: messageContent ?? this.messageContent,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      replyTo: replyTo ?? this.replyTo,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sender: sender ?? this.sender,
      receiver: receiver ?? this.receiver,
    );
  }

  // Helper getters
  bool get isTextMessage => messageType == MessageType.text;
  bool get isImageMessage => messageType == MessageType.image;
  bool get isVideoMessage => messageType == MessageType.video;
  bool get isFileMessage => messageType == MessageType.file;
  bool get isVoiceMessage => messageType == MessageType.voice;
  
  String get displayName => sender?.fullName ?? sender?.name ?? 'Unknown';
  String get displayContent {
    if (isDeleted) return 'This message was deleted';
    if (isTextMessage) return messageContent;
    if (isImageMessage) return '📷 Image';
    if (isVideoMessage) return '🎥 Video';
    if (isFileMessage) return '📄 File';
    if (isVoiceMessage) return '🎤 Voice message';
    return messageContent;
  }
}

class MessageMetadata {
  final String? fileName;
  final int? fileSize;
  final int? duration;
  final String? thumbnail;

  MessageMetadata({
    this.fileName,
    this.fileSize,
    this.duration,
    this.thumbnail,
  });

  factory MessageMetadata.fromJson(Map<String, dynamic> json) {
    return MessageMetadata(
      fileName: json['fileName'],
      fileSize: json['fileSize'],
      duration: json['duration'],
      thumbnail: ApiConstants.fixMediaUrl(json['thumbnail']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileSize': fileSize,
      'duration': duration,
      'thumbnail': thumbnail,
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
