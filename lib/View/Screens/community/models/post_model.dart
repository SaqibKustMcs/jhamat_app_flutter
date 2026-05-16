import 'package:get/get.dart';
import 'poll_option_model.dart';
import '../../../../../Constants/api_constants.dart';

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
        return 'question';  // Backend expects 'question', not 'poll'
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
      case 'question':  // Handle both 'poll' and 'question' from backend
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
  final bool hasVoted; // For poll posts
  final bool isSaved; // Whether the current user has saved this post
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
    this.hasVoted = false,
    this.isSaved = false,
    this.createdAt,
    this.updatedAt,
    this.likedBy,
    this.pollId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    // Handle backend response structure where userId is an object with user details
    dynamic userIdData = json['userId'];
    String? authorId;
    String? authorName;
    String? authorProfilePic;
    
    if (userIdData is Map<String, dynamic>) {
      authorId = userIdData['_id'] ?? userIdData['id'];
      authorName = userIdData['fullName'] ?? userIdData['name'];
      authorProfilePic = userIdData['profilePic'] ?? userIdData['profileImage'];
    } else {
      // Fallback for other structures
      authorId = json['authorId'] ?? json['author']?['_id'];
      authorName = json['authorName'] ?? json['author']?['name'] ?? json['author']?['fullName'];
      authorProfilePic = json['authorProfilePic'] ?? json['author']?['profilePic'];
    }

    // Handle mediaUrls - backend returns single mediaUrl, frontend expects array
    List<String>? mediaUrls;
    if (json['mediaUrls'] != null && json['mediaUrls'] is List) {
      mediaUrls = (json['mediaUrls'] as List).map((e) => ApiConstants.fixMediaUrl(e.toString())).toList();
    } else if (json['mediaUrl'] != null) {
      final mediaUrlValue = json['mediaUrl'];
      if (mediaUrlValue is String && mediaUrlValue.isNotEmpty) {
        mediaUrls = [ApiConstants.fixMediaUrl(mediaUrlValue)];
      } else if (mediaUrlValue is List && mediaUrlValue.isNotEmpty) {
        mediaUrls = mediaUrlValue.map((e) => ApiConstants.fixMediaUrl(e.toString())).toList();
      }
    }

    // Handle poll options - backend uses 'options', frontend expects 'pollOptions'
    List<PollOptionModel>? pollOptions;
    if (json['pollOptions'] != null && json['pollOptions'] is List) {
      pollOptions = (json['pollOptions'] as List)
          .map((option) => PollOptionModel.fromJson(option))
          .toList();
      print('🔍 Parsed pollOptions from pollOptions field: ${pollOptions.length} options');
    } else if (json['options'] != null && json['options'] is List) {
      pollOptions = (json['options'] as List)
          .map((option) => PollOptionModel.fromJson(option))
          .toList();
      print('🔍 Parsed pollOptions from options field: ${pollOptions.length} options');
    } else {
      print('🔍 No poll options found in JSON: pollOptions=${json['pollOptions']}, options=${json['options']}');
    }

    final postModel = PostModel(
      id: json['_id'] ?? json['id'],
      authorId: authorId,
      authorName: authorName,
      authorProfilePic: authorProfilePic,
      content: json['text'] is String ? json['text'] : (json['content'] is String ? json['content'] : ''), // Backend uses 'text', support both
      type: PostTypeExtension.fromString(json['type'] ?? 'text'),
      mediaUrls: mediaUrls,
      pollOptions: pollOptions,
      question: json['question'] is String ? json['question'] : null,
      likesCount: json['likesCount'] ?? json['totalVotes'] ?? 0, // Backend might use totalVotes
      commentsCount: json['commentsCount'] ?? 0, // ✅ Total comments including replies
      sharesCount: json['sharesCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isShared: json['isShared'] ?? false,
      hasVoted: json['hasVoted'] ?? false, // ✅ Track if user has voted on poll
      isSaved: json['isSaved'] ?? false, // ✅ Track if user has saved this post
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      likedBy: json['likedBy'] != null 
          ? List<String>.from(json['likedBy']) 
          : null,
      pollId: json['pollId'] ?? json['id'], // Use post ID as poll ID if no separate pollId
    );

    // Debug logging for poll posts
    if (postModel.type == PostType.poll || postModel.hasPoll || (json['question'] != null && json['question'].toString().isNotEmpty)) {
      print('\n🔍 ========== POLL POST PARSED ==========');
      print('📝 Post ID: ${postModel.id}');
      print('❓ Question: ${postModel.question}');
      print('🎯 hasVoted (frontend): ${postModel.hasVoted}');
      print('🎯 hasVoted (backend raw): ${json['hasVoted']}');
      print('📋 Options: ${postModel.pollOptions?.length ?? 0}');
      
      if (postModel.pollOptions != null) {
        for (var i = 0; i < postModel.pollOptions!.length; i++) {
          final opt = postModel.pollOptions![i];
          print('   ${i + 1}. "${opt.text}"');
          print('      votes: ${opt.votes}, percentage: ${opt.percentage}%, hasUserVoted: ${opt.hasUserVoted}');
        }
      }
      print('=======================================\n');
      print('  - ID: ${postModel.id}');
      print('  - Type: ${postModel.type}');
      print('  - Is poll: ${postModel.isPoll}');
      print('  - Has poll: ${postModel.hasPoll}');
      print('  - Question: ${postModel.question}');
      print('  - Poll options count: ${postModel.pollOptions?.length ?? 0}');
      print('  - Original JSON type: ${json['type']}');
    }

    return postModel;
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
      'hasVoted': hasVoted,
      'isSaved': isSaved,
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
    bool? hasVoted,
    bool? isSaved,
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
      hasVoted: hasVoted ?? this.hasVoted,
      isSaved: isSaved ?? this.isSaved,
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

