class PostsResponseModel {
  final bool success;
  final String message;
  final PostsDataModel data;

  PostsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PostsResponseModel.fromJson(Map<String, dynamic> json) {
    return PostsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: PostsDataModel.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }
}

class PostsDataModel {
  final List<dynamic> posts;
  final int total;
  final String offset;
  final String limit;

  PostsDataModel({
    required this.posts,
    required this.total,
    required this.offset,
    required this.limit,
  });

  factory PostsDataModel.fromJson(Map<String, dynamic> json) {
    return PostsDataModel(
      posts: json['posts'] ?? [],
      total: json['total'] ?? 0,
      offset: json['offset']?.toString() ?? '0',
      limit: json['limit']?.toString() ?? '10',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'posts': posts,
      'total': total,
      'offset': offset,
      'limit': limit,
    };
  }
}

