class CommentModel {
  final String? id;
  final String? postId;
  final String? authorId;
  final String? authorName;
  final String? authorProfilePic;
  final String? content;
  final String? parentCommentId; // For replies
  final int likesCount;
  final bool isLiked;
  final String? createdAt;
  final String? updatedAt;
  final List<String>? likedBy;
  final List<CommentModel>? replies;

  CommentModel({
    this.id,
    this.postId,
    this.authorId,
    this.authorName,
    this.authorProfilePic,
    this.content,
    this.parentCommentId,
    this.likesCount = 0,
    this.isLiked = false,
    this.createdAt,
    this.updatedAt,
    this.likedBy,
    this.replies,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    // Backend sends userId as nested object: { id, fullName, profilePic, email }
    // Backend sends 'text' instead of 'content'
    
    String? extractAuthorId() {
      if (json['authorId'] != null) return json['authorId'];
      if (json['userId'] is String) return json['userId'];
      if (json['userId'] is Map) return json['userId']['id'];
      if (json['author'] is Map) return json['author']['_id'] ?? json['author']['id'];
      return null;
    }
    
    String? extractAuthorName() {
      if (json['authorName'] != null) return json['authorName'];
      if (json['userId'] is Map) return json['userId']['fullName'] ?? json['userId']['name'];
      if (json['author'] is Map) return json['author']['fullName'] ?? json['author']['name'];
      return null;
    }
    
    String? extractAuthorProfilePic() {
      if (json['authorProfilePic'] != null) return json['authorProfilePic'];
      if (json['userId'] is Map) return json['userId']['profilePic'];
      if (json['author'] is Map) return json['author']['profilePic'];
      return null;
    }
    
    return CommentModel(
      id: json['_id'] ?? json['id'],
      postId: json['postId'] ?? json['post'],
      authorId: extractAuthorId(),
      authorName: extractAuthorName(),
      authorProfilePic: extractAuthorProfilePic(),
      content: json['content'] ?? json['text'], // Backend sends 'text'
      parentCommentId: json['parentCommentId'] ?? json['parentComment'],
      likesCount: json['likesCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      likedBy: json['likedBy'] != null 
          ? List<String>.from(json['likedBy']) 
          : null,
      replies: json['replies'] != null
          ? (json['replies'] as List)
              .map((reply) => CommentModel.fromJson(reply))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorProfilePic': authorProfilePic,
      'content': content,
      'parentCommentId': parentCommentId,
      'likesCount': likesCount,
      'isLiked': isLiked,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'likedBy': likedBy,
      'replies': replies?.map((reply) => reply.toJson()).toList(),
    };
  }

  CommentModel copyWith({
    String? id,
    String? postId,
    String? authorId,
    String? authorName,
    String? authorProfilePic,
    String? content,
    String? parentCommentId,
    int? likesCount,
    bool? isLiked,
    String? createdAt,
    String? updatedAt,
    List<String>? likedBy,
    List<CommentModel>? replies,
  }) {
    return CommentModel(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorProfilePic: authorProfilePic ?? this.authorProfilePic,
      content: content ?? this.content,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likedBy: likedBy ?? this.likedBy,
      replies: replies ?? this.replies,
    );
  }

  // Helper getters
  bool get isReply => parentCommentId != null && parentCommentId!.isNotEmpty;
  bool get hasReplies => replies != null && replies!.isNotEmpty;
  
  String get displayAuthorName => authorName?.isNotEmpty == true ? authorName! : 'Anonymous';
  String get displayAuthorPicture => authorProfilePic?.isNotEmpty == true ? authorProfilePic! : '';
  
  String get formattedTime {
    if (createdAt == null) return '';
    
    final now = DateTime.now();
    final commentTime = DateTime.tryParse(createdAt!) ?? now;
    final difference = now.difference(commentTime);
    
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
    return 'CommentModel(id: $id, author: $displayAuthorName, content: ${content?.length} chars)';
  }
}
