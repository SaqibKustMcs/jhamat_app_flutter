import 'package:dio/dio.dart';
import '../dataService.dart';
import '../../View/Screens/community/models/comment_model.dart';

/// CommentsApiService - Handles all comment API calls and business logic
/// Pattern: Controller -> CommentsApiService -> DataService
class CommentsApiService {
  /// Create a new comment
  Future<Map<String, dynamic>> createComment({
    required String postId,
    required String text,
    String? parentCommentId,
  }) async {
    try {
      print("Creating comment for post: $postId");
      
      var data = {
        "postId": postId,
        "text": text,
        if (parentCommentId != null) "parentCommentId": parentCommentId,
      };

      print("Create comment data: $data");

      final response = await DataService().genericDioPostCall('/comment/createComment', data: data);
      
      if (response?.statusCode == 200 || response?.statusCode == 201) {
        print('✅ Comment created successfully');
        return {
          'success': true,
          'message': 'Comment created successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to create comment: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to create comment',
        };
      }
    } catch (e) {
      print('❌ Create comment service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Get all comments for a post
  Future<Map<String, dynamic>> getComments({
    required String postId,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      print("Fetching comments for post: $postId");

      final response = await DataService().genericDioGetCall('/comment/getAllComments?postId=$postId&offset=$offset&limit=$limit');
      
      if (response?.statusCode == 200) {
        print('✅ Comments fetched successfully');
        return {
          'success': true,
          'message': 'Comments fetched successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to fetch comments: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to fetch comments',
        };
      }
    } catch (e) {
      print('❌ Get comments service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Toggle like on a comment
  Future<Map<String, dynamic>> toggleCommentLike({
    required String commentId,
  }) async {
    try {
      print("Toggling like for comment: $commentId");

      final response = await DataService().genericDioPostCall('/comment/$commentId/like');
      
      if (response?.statusCode == 200) {
        print('✅ Comment like toggled successfully');
        return {
          'success': true,
          'message': 'Comment like toggled successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to toggle comment like: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to toggle like',
        };
      }
    } catch (e) {
      print('❌ Toggle comment like service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Get comment by ID
  Future<Map<String, dynamic>> getCommentById({
    required String commentId,
  }) async {
    try {
      print("Fetching comment: $commentId");

      final response = await DataService().genericDioGetCall('/comment/getCommentById?commentId=$commentId');
      
      if (response?.statusCode == 200) {
        print('✅ Comment fetched successfully');
        return {
          'success': true,
          'message': 'Comment fetched successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to fetch comment: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to fetch comment',
        };
      }
    } catch (e) {
      print('❌ Get comment service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Update comment by ID
  Future<Map<String, dynamic>> updateComment({
    required String commentId,
    required String text,
  }) async {
    try {
      print("Updating comment: $commentId");

      var data = {
        "commentId": commentId,
        "text": text,
      };

      print("Update comment data: $data");

      final response = await DataService().genericDioPostCall('/comment/updateCommentById', data: data);
      
      if (response?.statusCode == 200) {
        print('✅ Comment updated successfully');
        return {
          'success': true,
          'message': 'Comment updated successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to update comment: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to update comment',
        };
      }
    } catch (e) {
      print('❌ Update comment service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Delete comment by ID
  Future<Map<String, dynamic>> deleteComment({
    required String commentId,
  }) async {
    try {
      print("Deleting comment: $commentId");

      var data = {
        "commentId": commentId,
      };

      print("Delete comment data: $data");

      final response = await DataService().genericDioPostCall('/comment/deleteCommentById', data: data);
      
      if (response?.statusCode == 200) {
        print('✅ Comment deleted successfully');
        return {
          'success': true,
          'message': 'Comment deleted successfully',
          'data': response?.data,
        };
      } else {
        print('❌ Failed to delete comment: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to delete comment',
        };
      }
    } catch (e) {
      print('❌ Delete comment service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Parse comments from API response
  List<CommentModel> parseCommentsFromResponse(Map<String, dynamic> responseData) {
    try {
      if (responseData['success'] == true && responseData['data'] != null) {
        final List<dynamic> commentsData = responseData['data'];
        return commentsData.map((commentData) => CommentModel.fromJson(commentData)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error parsing comments: $e');
      return [];
    }
  }
}
