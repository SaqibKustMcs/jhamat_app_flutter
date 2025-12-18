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
      print("💬 Creating comment for post: $postId");
      
      var data = {
        "postId": postId,
        "text": text,
        if (parentCommentId != null) "parentCommentId": parentCommentId,
      };

      print("📤 Create comment data: $data");

      final response = await DataService().genericDioPostCall('/comment/createComment', data: data);
      
      if (response?.statusCode == 200 || response?.statusCode == 201) {
        print('✅ Comment created successfully');
        
        // Backend returns { success, message, data: {...} }
        // Return the backend response directly
        if (response?.data is Map && response?.data['data'] != null) {
          return response?.data as Map<String, dynamic>;
        } else {
          // Fallback if response structure is different
          return {
            'success': true,
            'message': 'Comment created successfully',
            'data': response?.data,
          };
        }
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
      print("📥 Fetching comments for post: $postId");

      final response = await DataService().genericDioGetCall('/comment/getAllComments?postId=$postId&offset=$offset&limit=$limit');
      
      if (response?.statusCode == 200) {
        print('✅ Comments fetched successfully');
        print('📦 Response data type: ${response?.data.runtimeType}');
        
        // Backend already returns { success, message, data: [...] }
        // So we should return it directly or extract the data array
        if (response?.data is Map && response?.data['data'] is List) {
          // Backend returned nested structure
          return {
            'success': true,
            'message': response?.data['message'] ?? 'Comments fetched successfully',
            'data': response?.data['data'], // Extract the actual comments array
          };
        } else if (response?.data is List) {
          // Backend returned direct array (unlikely but handle it)
          return {
            'success': true,
            'message': 'Comments fetched successfully',
            'data': response?.data,
          };
        } else {
          print('⚠️ Unexpected response structure: ${response?.data}');
          return {
            'success': false,
            'message': 'Unexpected response format',
          };
        }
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
      print("❤️ Toggling like for comment: $commentId");

      final response = await DataService().genericDioPostCall('/comment/$commentId/like');
      
      if (response?.statusCode == 200 || response?.statusCode == 201) {
        print('✅ Comment like toggled successfully');
        
        // Backend returns { success, message, data: {...} }
        // Return the backend response directly
        if (response?.data is Map && response?.data['data'] != null) {
          return response?.data as Map<String, dynamic>;
        } else {
          // Fallback if response structure is different
          return {
            'success': true,
            'message': 'Comment like toggled successfully',
            'data': response?.data,
          };
        }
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

  /// Get replies for a specific comment
  Future<Map<String, dynamic>> getReplies({
    required String commentId,
    int offset = 0,
    int limit = 10,
  }) async {
    try {
      print("📥 Fetching replies for comment: $commentId");

      final response = await DataService().genericDioGetCall(
        '/comment/getReplies/$commentId?offset=$offset&limit=$limit'
      );
      
      if (response?.statusCode == 200) {
        print('✅ Replies fetched successfully');
        print('📦 Response data type: ${response?.data.runtimeType}');
        
        // Backend returns { success, message, data: [...], total: X }
        if (response?.data is Map && response?.data['data'] is List) {
          return {
            'success': true,
            'message': response?.data['message'] ?? 'Replies fetched successfully',
            'data': response?.data['data'],
            'total': response?.data['total'] ?? 0,
          };
        } else {
          print('⚠️ Unexpected response structure: ${response?.data}');
          return {
            'success': false,
            'message': 'Unexpected response format',
          };
        }
      } else {
        print('❌ Failed to fetch replies: ${response?.statusCode}');
        return {
          'success': false,
          'message': response?.data?['message'] ?? 'Failed to fetch replies',
        };
      }
    } catch (e) {
      print('❌ Get replies service error: $e');
      return {
        'success': false,
        'message': 'Network error occurred',
      };
    }
  }

  /// Parse comments from API response
  List<CommentModel> parseCommentsFromResponse(Map<String, dynamic> responseData) {
    try {
      print('🔍 Parsing comments response...');
      print('🔍 Response data: ${responseData.keys}');
      
      if (responseData['success'] == true && responseData['data'] != null) {
        print('🔍 Data type: ${responseData['data'].runtimeType}');
        
        // Ensure data is a List
        if (responseData['data'] is! List) {
          print('❌ Expected List but got ${responseData['data'].runtimeType}');
          print('❌ Data content: ${responseData['data']}');
          return [];
        }
        
        final List<dynamic> commentsData = responseData['data'] as List;
        print('✅ Parsing ${commentsData.length} comments');
        
        return commentsData.map((commentData) {
          try {
            return CommentModel.fromJson(commentData as Map<String, dynamic>);
          } catch (e) {
            print('⚠️ Error parsing single comment: $e');
            print('⚠️ Comment data: $commentData');
            return null;
          }
        }).whereType<CommentModel>().toList(); // Filter out null values
      }
      
      print('⚠️ Invalid response structure or no data');
      return [];
    } catch (e) {
      print('❌ Error parsing comments: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      return [];
    }
  }
}
