import 'package:get/get.dart';
import 'poll_option_model.dart';

enum PostType {
  text,
  image,
  video,
  poll,
}

extension PostTypeExtension on PostType {
  String get value {
    switch (this) {
      case PostType.text:
        return 'text';
      case PostType.image:
        return 'image';
      case PostType.video:
        return 'video';
      case PostType.poll:
        return 'poll';
    }
  }

  static PostType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'text':
        return PostType.text;
      case 'image':
        return PostType.image;
      case 'video':
        return PostType.video;
      case 'poll':
        return PostType.poll;
      default:
        return PostType.text;
    }
  }
}

class PostModel {
  final String? id;
  final String? authorId;
  final String? authorName;
  final String? authorProfilePic;
  final String? content;
  final PostType type;
  final List<String>? mediaUrls;
  final List<PollOptionModel>? pollOptions;
  final String? question;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  final bool isShared;
  final String? createdAt;
  final String? updatedAt;
  final List<String>? likedBy;
  final String? pollId;

  PostModel({
    this.id,
    this.authorId,
    this.authorName,
    this.authorProfilePic,
    this.content,
    required this.type,
    this.mediaUrls,
    this.pollOptions,
    this.question,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isShared = false,
    this.createdAt,
    this.updatedAt,
    this.likedBy,
    this.pollId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['_id'] ?? json['id'],
      authorId: json['authorId'] ?? json['author']['_id'],
      authorName: json['authorName'] ?? json['author']?['name'] ?? json['author']?['fullName'],
      authorProfilePic: json['authorProfilePic'] ?? json['author']?['profilePic'],
      content: json['content'],
      type: PostTypeExtension.fromString(json['type'] ?? 'text'),
      mediaUrls: json['mediaUrls'] != null 
          ? List<String>.from(json['mediaUrls']) 
          : null,
      pollOptions: json['pollOptions'] != null
          ? (json['pollOptions'] as List)
              .map((option) => PollOptionModel.fromJson(option))
              .toList()
          : null,
      question: json['question'],
      likesCount: json['likesCount'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      sharesCount: json['sharesCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isShared: json['isShared'] ?? false,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      likedBy: json['likedBy'] != null 
          ? List<String>.from(json['likedBy']) 
          : null,
      pollId: json['pollId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'authorProfilePic': authorProfilePic,
      'content': content,
      'type': type.value,
      'mediaUrls': mediaUrls,
      'pollOptions': pollOptions?.map((option) => option.toJson()).toList(),
      'question': question,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'sharesCount': sharesCount,
      'isLiked': isLiked,
      'isShared': isShared,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'likedBy': likedBy,
      'pollId': pollId,
    };
  }

  PostModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorProfilePic,
    String? content,
    PostType? type,
    List<String>? mediaUrls,
    List<PollOptionModel>? pollOptions,
    String? question,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    bool? isLiked,
    bool? isShared,
    String? createdAt,
    String? updatedAt,
    List<String>? likedBy,
    String? pollId,
  }) {
    return PostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorProfilePic: authorProfilePic ?? this.authorProfilePic,
      content: content ?? this.content,
      type: type ?? this.type,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      pollOptions: pollOptions ?? this.pollOptions,
      question: question ?? this.question,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isLiked: isLiked ?? this.isLiked,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likedBy: likedBy ?? this.likedBy,
      pollId: pollId ?? this.pollId,
    );
  }

  // Helper getters
  bool get hasMedia => mediaUrls != null && mediaUrls!.isNotEmpty;
  bool get hasPoll => type == PostType.poll && pollOptions != null && pollOptions!.isNotEmpty;
  bool get isText => type == PostType.text;
  bool get isImage => type == PostType.image;
  bool get isVideo => type == PostType.video;
  bool get isPoll => type == PostType.poll;
  
  String get displayAuthorName => authorName?.isNotEmpty == true ? authorName! : 'Anonymous';
  String get displayAuthorPicture => authorProfilePic?.isNotEmpty == true ? authorProfilePic! : '';
  
  String get formattedTime {
    if (createdAt == null) return '';
    
    final now = DateTime.now();
    final postTime = DateTime.tryParse(createdAt!) ?? now;
    final difference = now.difference(postTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }

  @override
  String toString() {
    return 'PostModel(id: $id, author: $displayAuthorName, type: $type, content: ${content?.length} chars)';
  }
}

