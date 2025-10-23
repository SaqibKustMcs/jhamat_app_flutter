import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../lib/Constants/colors.dart';
import '../../lib/Services/dataService.dart';
import '../../lib/Services/uploadMediaService.dart';
import '../../lib/Services/sharedPrefs.dart';
import 'models/post_model.dart';
import 'models/comment_model.dart';

class CommunityController extends GetxController {
  final DataService _dataService = DataService();
  final UploadMediaService _uploadService = UploadMediaService();

  // Observable variables
  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isCreatingPost = false.obs;
  final RxBool isAddingComment = false.obs;
  final RxString currentUserId = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMorePosts = true.obs;
  final RxString selectedPostId = ''.obs;

  // Post creation variables
  final Rx<PostType> selectedPostType = PostType.text.obs;
  final RxString postContent = ''.obs;
  final RxList<String> selectedMediaUrls = <String>[].obs;
  final RxString pollQuestion = ''.obs;
  final RxList<String> pollOptions = <String>[].obs;

  // Comment variables
  final RxString commentText = ''.obs;
  final RxString replyingToCommentId = ''.obs;

  StreamSubscription? _postUpdatesSubscription;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  @override
  void onClose() {
    _postUpdatesSubscription?.cancel();
    super.onClose();
  }

  Future<void> _initializeController() async {
    try {
      final userId = await SharedPrefs.getUserId();
      if (userId != null && userId.isNotEmpty) {
        currentUserId.value = userId;
        await loadPosts();
      }
    } catch (e) {
      print('❌ Error initializing CommunityController: $e');
    }
  }

  /// Load posts from API
  Future<void> loadPosts({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        hasMorePosts.value = true;
        isLoading.value = true;
      } else if (currentPage.value == 1) {
        isLoading.value = true;
      } else {
        isLoadingMore.value = true;
      }

      final result = await _dataService.genericDioGetCall('/posts?page=${currentPage.value}&limit=10');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final List<dynamic> postsData = result.data is List ? result.data : (result.data['posts'] ?? result.data['data'] ?? []);
        
        final List<PostModel> newPosts = postsData
            .map((json) => PostModel.fromJson(json))
            .where((post) => post.id != null)
            .toList();

        if (refresh || currentPage.value == 1) {
          posts.assignAll(newPosts);
        } else {
          posts.addAll(newPosts);
        }

        hasMorePosts.value = newPosts.length >= 10;
        if (newPosts.isNotEmpty) {
          currentPage.value++;
        }

        print('✅ Loaded ${newPosts.length} posts. Total: ${posts.length}');
      } else {
        print('⚠️ Failed to load posts: ${result?.statusCode}');
        Get.snackbar(
          'Error',
          'Failed to load posts',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Error loading posts: $e');
      Get.snackbar(
        'Error',
        'Failed to load posts',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Load more posts for pagination
  Future<void> loadMorePosts() async {
    if (!hasMorePosts.value || isLoadingMore.value) return;
    await loadPosts();
  }

  /// Refresh posts
  Future<void> refreshPosts() async {
    await loadPosts(refresh: true);
  }

  /// Create a new post
  Future<bool> createPost({
    required String content,
    required PostType type,
    List<String>? mediaUrls,
    String? question,
    List<String>? pollOptionsList,
  }) async {
    try {
      isCreatingPost.value = true;

      final Map<String, dynamic> postData = {
        'content': content,
        'type': type.value,
        'authorId': currentUserId.value,
      };

      if (mediaUrls != null && mediaUrls.isNotEmpty) {
        postData['mediaUrls'] = mediaUrls;
      }

      if (type == PostType.poll && question != null && pollOptionsList != null) {
        postData['question'] = question;
        postData['pollOptions'] = pollOptionsList.map((option) => {'text': option}).toList();
      }

      final result = await _dataService.genericDioPostCall('/posts', data: postData);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final newPost = PostModel.fromJson(result.data);
        posts.insert(0, newPost);
        
        // Reset form
        _resetPostForm();
        
        Get.snackbar(
          'Success',
          'Post created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
        );
        
        return true;
      } else {
        Get.snackbar(
          'Error',
          'Failed to create post',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      print('❌ Error creating post: $e');
      Get.snackbar(
        'Error',
        'Failed to create post',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isCreatingPost.value = false;
    }
  }

  /// Like/Unlike a post
  Future<void> toggleLike(String postId) async {
    try {
      final postIndex = posts.indexWhere((post) => post.id == postId);
      if (postIndex == -1) return;

      final post = posts[postIndex];
      final isCurrentlyLiked = post.isLiked;
      final newLikesCount = isCurrentlyLiked ? post.likesCount - 1 : post.likesCount + 1;

      // Optimistic update
      posts[postIndex] = post.copyWith(
        isLiked: !isCurrentlyLiked,
        likesCount: newLikesCount,
      );

      final result = await _dataService.genericDioPostCall('/posts/$postId/like', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        // Update with actual data from server
        final updatedPost = PostModel.fromJson(result.data);
        posts[postIndex] = updatedPost;
      } else {
        // Revert optimistic update
        posts[postIndex] = post;
        Get.snackbar(
          'Error',
          'Failed to update like',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Error toggling like: $e');
    }
  }

  /// Vote on a poll
  Future<void> voteOnPoll(String postId, String optionId) async {
    try {
      final result = await _dataService.genericDioPostCall('/posts/$postId/vote', data: {
        'optionId': optionId,
      });

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final updatedPost = PostModel.fromJson(result.data);
        final postIndex = posts.indexWhere((post) => post.id == postId);
        if (postIndex != -1) {
          posts[postIndex] = updatedPost;
        }
      } else {
        Get.snackbar(
          'Error',
          'Failed to vote',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Error voting on poll: $e');
    }
  }

  /// Load comments for a post
  Future<void> loadComments(String postId) async {
    try {
      selectedPostId.value = postId;
      
      final result = await _dataService.genericDioGetCall('/posts/$postId/comments');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final List<dynamic> commentsData = result.data is List ? result.data : (result.data['comments'] ?? result.data['data'] ?? []);
        
        comments.assignAll(commentsData
            .map((json) => CommentModel.fromJson(json))
            .where((comment) => comment.id != null)
            .toList());
      }
    } catch (e) {
      print('❌ Error loading comments: $e');
    }
  }

  /// Add a comment to a post
  Future<void> addComment(String postId, String content, {String? parentCommentId}) async {
    try {
      isAddingComment.value = true;

      final Map<String, dynamic> commentData = {
        'content': content,
        'postId': postId,
        'authorId': currentUserId.value,
      };

      if (parentCommentId != null && parentCommentId.isNotEmpty) {
        commentData['parentCommentId'] = parentCommentId;
      }

      final result = await _dataService.genericDioPostCall('/posts/$postId/comments', data: commentData);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final newComment = CommentModel.fromJson(result.data);
        comments.insert(0, newComment);

        // Update post comment count
        final postIndex = posts.indexWhere((post) => post.id == postId);
        if (postIndex != -1) {
          posts[postIndex] = posts[postIndex].copyWith(
            commentsCount: posts[postIndex].commentsCount + 1,
          );
        }

        commentText.value = '';
        replyingToCommentId.value = '';
      } else {
        Get.snackbar(
          'Error',
          'Failed to add comment',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Error adding comment: $e');
      Get.snackbar(
        'Error',
        'Failed to add comment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      isAddingComment.value = false;
    }
  }

  /// Upload media files
  Future<List<String>> uploadMediaFiles(List<XFile> files) async {
    final List<String> uploadedUrls = [];

    for (final file in files) {
      try {
        final url = await _uploadService.callUploadMedia(
          Get.context!,
          'community',
          File(file.path),
        );
        if (url != null && url.isNotEmpty) {
          uploadedUrls.add(url);
        }
      } catch (e) {
        print('❌ Error uploading file: $e');
      }
    }

    return uploadedUrls;
  }

  /// Reset post creation form
  void _resetPostForm() {
    postContent.value = '';
    selectedMediaUrls.clear();
    pollQuestion.value = '';
    pollOptions.clear();
    selectedPostType.value = PostType.text;
  }

  /// Set post type
  void setPostType(PostType type) {
    selectedPostType.value = type;
    if (type != PostType.poll) {
      pollQuestion.value = '';
      pollOptions.clear();
    }
  }

  /// Add poll option
  void addPollOption(String option) {
    if (pollOptions.length < 5 && option.trim().isNotEmpty) {
      pollOptions.add(option.trim());
    }
  }

  /// Remove poll option
  void removePollOption(int index) {
    if (index >= 0 && index < pollOptions.length) {
      pollOptions.removeAt(index);
    }
  }

  /// Set reply to comment
  void setReplyingTo(String commentId) {
    replyingToCommentId.value = commentId;
  }

  /// Clear reply
  void clearReply() {
    replyingToCommentId.value = '';
  }

  /// Get reply text for display
  String getReplyText() {
    if (replyingToCommentId.value.isEmpty) return '';
    final comment = comments.firstWhereOrNull((c) => c.id == replyingToCommentId.value);
    return comment != null ? 'Replying to ${comment.displayAuthorName}' : '';
  }
}
