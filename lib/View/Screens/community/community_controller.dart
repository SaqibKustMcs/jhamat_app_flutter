import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../../Constants/colors.dart';
import '../../../Services/dataService.dart';
import '../../../Services/uploadMediaService.dart';
import '../../../Services/sharedPrefs.dart';
import '../../../Services/Api/comments_api_service.dart';
import 'models/post_model.dart';
import 'models/comment_model.dart';
import 'models/posts_response_model.dart';

class CommunityController extends GetxController {
  final DataService _dataService = DataService();
  final UploadMediaService _uploadService = UploadMediaService();
  final CommentsApiService _commentsService = CommentsApiService();

  // Observable variables
  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxList<PostModel> savedPosts = <PostModel>[].obs; // Separate list for saved posts
  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isCreatingPost = false.obs;
  final RxBool isAddingComment = false.obs;
  final RxString currentUserId = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMorePosts = true.obs;
  final RxString selectedPostId = ''.obs;

  // Saved posts specific variables
  final RxBool isLoadingSavedPosts = false.obs;
  final RxBool isLoadingMoreSavedPosts = false.obs;
  final RxInt currentSavedPage = 1.obs;
  final RxBool hasMoreSavedPosts = true.obs;

  // Post creation variables
  final Rx<PostType> selectedPostType = PostType.text.obs;
  final RxString postContent = ''.obs;
  final RxList<String> selectedMediaUrls = <String>[].obs;
  final RxList<File> selectedMediaFiles = <File>[].obs; // Store selected files locally
  final RxString pollQuestion = ''.obs;
  final RxList<String> pollOptions = <String>[].obs;

  // Comment variables
  final RxString commentText = ''.obs;
  final RxString replyingToCommentId = ''.obs;

  // Comments storage - maps postId to list of comments
  final Map<String, List<CommentModel>> postComments = {};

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
      print('\n🔄 ========== LOADING POSTS ==========');
      print('📄 Page: ${currentPage.value}');
      print('🔃 Refresh: $refresh');

      if (refresh) {
        currentPage.value = 1;
        hasMorePosts.value = true;
        isLoading.value = true;
      } else if (currentPage.value == 1) {
        isLoading.value = true;
      } else {
        isLoadingMore.value = true;
      }

      // Convert page to offset: page 1 = offset 0, page 2 = offset 10, etc.
      final limit = 10;
      final offset = (currentPage.value - 1) * limit;

      print('📊 Request params: offset=$offset, limit=$limit');

      final result = await _dataService.genericDioGetCall('/posts?offset=$offset&limit=$limit');
      print('✅ Posts API response received');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        List<dynamic> postsData = [];

        try {
          // Try to parse using the proper response model first
          if (result.data is Map<String, dynamic>) {
            final responseModel = PostsResponseModel.fromJson(result.data as Map<String, dynamic>);
            postsData = responseModel.data.posts;
            print('✅ Parsed using PostsResponseModel: ${postsData.length} posts');
          } else if (result.data is List) {
            // Direct list response (fallback)
            postsData = result.data;
            print('✅ Parsed direct list response: ${postsData.length} posts');
          }
        } catch (e) {
          print('⚠️ Failed to parse with response model, fallback to manual parsing: $e');

          // Fallback to manual parsing if the response model fails
          if (result.data is List) {
            postsData = result.data;
          } else if (result.data is Map<String, dynamic>) {
            final responseData = result.data as Map<String, dynamic>;

            if (responseData.containsKey('data') && responseData['data'] is Map<String, dynamic>) {
              final data = responseData['data'] as Map<String, dynamic>;
              postsData = data['posts'] ?? [];
            } else if (responseData.containsKey('posts')) {
              postsData = responseData['posts'] ?? [];
            } else {
              postsData = responseData['posts'] ?? responseData['data'] ?? [];
            }
          }
          print('🔍 Fallback parsed posts data: ${postsData.length} posts');
        }

        final List<PostModel> newPosts = postsData
            .map((json) {
              try {
                final postJson = json as Map<String, dynamic>;
                // Debug logging for commentsCount
                print('📊 Post API response - commentsCount: ${postJson['commentsCount']}, likesCount: ${postJson['likesCount']}, sharesCount: ${postJson['sharesCount']}');
                return PostModel.fromJson(postJson);
              } catch (e) {
                print('❌ Error parsing post: $e, JSON: $json');
                return null;
              }
            })
            .where((post) => post != null && post.id != null)
            .cast<PostModel>()
            .toList();

        if (refresh || currentPage.value == 1) {
          // Replace all posts on refresh or first load
          posts.assignAll(newPosts);
          print('✅ Replaced all posts. Total: ${posts.length}');
        } else {
          // Filter out duplicates before adding new posts
          final existingPostIds = posts.map((p) => p.id).toSet();
          final uniqueNewPosts = newPosts.where((post) => !existingPostIds.contains(post.id)).toList();

          if (uniqueNewPosts.isNotEmpty) {
            posts.addAll(uniqueNewPosts);
            print('✅ Added ${uniqueNewPosts.length} new posts (filtered ${newPosts.length - uniqueNewPosts.length} duplicates). Total: ${posts.length}');
          } else {
            print('⚠️ All ${newPosts.length} posts were duplicates, skipping add');
          }
        }

        // Check if there are more posts to load
        hasMorePosts.value = newPosts.length >= limit;

        // Increment page only if we got posts
        if (newPosts.isNotEmpty) {
          currentPage.value++;
        } else {
          // No more posts, stop pagination
          hasMorePosts.value = false;
        }

        print('✅ Loaded ${newPosts.length} posts. Total: ${posts.length}, Has more: ${hasMorePosts.value}');
      } else {
        print('⚠️ Failed to load posts: ${result?.statusCode}');
        Get.snackbar('Error', 'Failed to load posts', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      }
    } catch (e) {
      print('❌ Error loading posts: $e');
      Get.snackbar('Error', 'Failed to load posts', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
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
    List<String>? mediaUrls, // Keep for backward compatibility
    String? question,
    List<String>? pollOptionsList,
    BuildContext? context, // Add context for uploads
  }) async {
    try {
      isCreatingPost.value = true;

      // Get user data to extract villageId
      final userData = await SharedPrefs.getUserData();
      String? villageId;

      if (userData != null) {
        // Try to get villageId from different possible field names
        villageId = userData['villageId'] as String? ?? userData['village'] as String?;
        print('📍 Retrieved villageId from user data: $villageId');
        print('📍 Full user data for debugging: $userData');
      }

      if (villageId == null || villageId.isEmpty) {
        Get.snackbar(
          'Error',
          'Village information is missing. Please update your profile.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
        );
        return false;
      }

      // Upload media files if we have locally stored files (new approach)
      String? uploadedMediaUrl;
      if ((type == PostType.image || type == PostType.video) && selectedMediaFiles.isNotEmpty) {
        if (context != null) {
          print('📤 Uploading media file for post...');
          try {
            final file = selectedMediaFiles.first;
            uploadedMediaUrl = await UploadMediaService().callUploadMedia(
              context,
              'images', // folder name - using same as shop controller
              file,
            );
            print('✅ Media uploaded successfully: $uploadedMediaUrl');
          } catch (e) {
            print('❌ Error uploading media: $e');
            Get.snackbar(
              'Error',
              'Failed to upload media. Please try again.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: errorTxtColor.value,
              colorText: btnTxtColor.value,
            );
            return false;
          }
        } else {
          print('❌ Context is null, cannot upload media');
          Get.snackbar('Error', 'Cannot upload media without context', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
          return false;
        }
      }

      final Map<String, dynamic> postData = {
        'text': content, // Changed from 'content' to 'text' to match backend DTO
        'type': type.value,
        'villageId': villageId,
        // authorId is not needed - backend gets user ID from JWT token
      };

      // Add media fields if we have uploaded media (prefer new approach, fallback to old)
      String? finalMediaUrl = uploadedMediaUrl ?? (mediaUrls?.isNotEmpty == true ? mediaUrls!.first : null);

      if ((type == PostType.image || type == PostType.video) && finalMediaUrl != null) {
        postData['mediaUrl'] = finalMediaUrl; // Backend expects single mediaUrl

        // Set mediaType based on file extension
        final urlLower = finalMediaUrl.toLowerCase();
        if (urlLower.contains('.jpg') || urlLower.contains('.jpeg') || urlLower.contains('.png') || urlLower.contains('.gif')) {
          postData['mediaType'] = 'image';
        } else if (urlLower.contains('.mp4') || urlLower.contains('.mov') || urlLower.contains('.avi')) {
          postData['mediaType'] = 'video';
        }
      }

      // Ensure we don't send mediaType for text posts
      if (type == PostType.text) {
        // Explicitly avoid sending mediaType for text posts
        // The backend schema has issues with null enum values
      }

      if (type == PostType.poll && question != null && pollOptionsList != null) {
        postData['question'] = question;
        postData['options'] = pollOptionsList.map((option) => {'text': option}).toList();
      }

      print('📝 Sending post data: $postData');
      final result = await _dataService.genericDioPostCall('/posts', data: postData);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        final newPost = PostModel.fromJson(result.data);
        posts.insert(0, newPost);

        // Reset form
        _resetPostForm();

        // Show success snackbar after a small delay to not interfere with navigation
        Future.delayed(Duration(milliseconds: 500), () {
          Get.snackbar(
            'Success',
            'Post created successfully!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: greenCardColor.value,
            colorText: btnTxtColor.value,
            duration: Duration(seconds: 2),
          );
        });

        return true;
      } else {
        Get.snackbar('Error', 'Failed to create post', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return false;
      }
    } catch (e) {
      print('❌ Error creating post: $e');
      Get.snackbar('Error', 'Failed to create post', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      return false;
    } finally {
      isCreatingPost.value = false;
    }
  }

  /// Like/Unlike a post
  Future<void> toggleLike(String postId) async {
    try {
      print('❤️ Toggling like for post: $postId');

      final postIndex = posts.indexWhere((post) => post.id == postId);
      if (postIndex == -1) {
        print('⚠️ Post not found in local list');
        return;
      }

      final post = posts[postIndex];
      final isCurrentlyLiked = post.isLiked;
      final newLikesCount = isCurrentlyLiked ? post.likesCount - 1 : post.likesCount + 1;

      print('❤️ Current state: isLiked=$isCurrentlyLiked, likesCount=${post.likesCount}');
      print('❤️ New state: isLiked=${!isCurrentlyLiked}, likesCount=$newLikesCount');

      // Optimistic update for instant UI feedback
      posts[postIndex] = post.copyWith(isLiked: !isCurrentlyLiked, likesCount: newLikesCount);

      final result = await _dataService.genericDioPostCall('/posts/$postId/like', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Like toggled successfully on server');

        // Update with actual data from server response
        if (result.data != null) {
          try {
            // Check if response has nested data structure
            final responseData = result.data is Map && result.data['data'] != null ? result.data['data'] : result.data;

            final updatedPost = PostModel.fromJson(responseData);
            posts[postIndex] = updatedPost;
            print('✅ Post updated with server data: isLiked=${updatedPost.isLiked}, likesCount=${updatedPost.likesCount}');
          } catch (e) {
            print('⚠️ Error parsing server response: $e');
            // Keep optimistic update
          }
        }
      } else {
        print('❌ Failed to toggle like on server: ${result?.statusCode}');
        // Revert optimistic update
        posts[postIndex] = post;
        Get.snackbar(
          'Error',
          'Failed to update like. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );
      }
    } catch (e) {
      print('❌ Error toggling like: $e');
      // Try to revert if possible
      final postIndex = posts.indexWhere((post) => post.id == postId);
      if (postIndex != -1) {
        // Reload this specific post or just show error
        Get.snackbar(
          'Error',
          'Network error. Please check your connection.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );
      }
    }
  }

  /// Vote on a poll
  Future<void> voteOnPoll(String postId, String optionId) async {
    try {
      print('🗳️ Voting on poll: postId=$postId, optionId=$optionId');

      final result = await _dataService.genericDioPostCall('/posts/$postId/vote', data: {'optionId': optionId});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Vote recorded successfully');
        print('📦 Backend response: ${result.data}');

        // Parse the response - backend returns { success, message, data: PostResponseDTO }
        final responseData = result.data is Map && result.data['data'] != null ? result.data['data'] : result.data;

        final updatedPost = PostModel.fromJson(responseData);

        print('🔍 Updated post hasVoted: ${updatedPost.hasVoted}');
        print('🔍 Updated post pollOptions: ${updatedPost.pollOptions?.length}');

        final postIndex = posts.indexWhere((post) => post.id == postId);
        if (postIndex != -1) {
          posts[postIndex] = updatedPost;
          print('✅ Post updated in list at index $postIndex');
        }

        Get.snackbar(
          'Success',
          'Vote recorded successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );
      } else {
        Get.snackbar('Error', 'Failed to vote', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      }
    } catch (e) {
      print('❌ Error voting on poll: $e');
      Get.snackbar('Error', 'Failed to vote. Please try again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    }
  }

  // Comments pagination state
  final RxInt commentsOffset = 0.obs;
  final RxBool isLoadingComments = false.obs;
  final RxBool isLoadingMoreComments = false.obs;
  final RxBool hasMoreComments = true.obs;

  /// Load comments for a post with pagination
  Future<void> loadComments(String postId, {bool refresh = false, bool loadMore = false}) async {
    try {
      // 🔄 Check if switching to a different post
      final bool isSwitchingPost = selectedPostId.value.isNotEmpty && selectedPostId.value != postId;

      if (isSwitchingPost) {
        print('🔄 Switching from post ${selectedPostId.value} to $postId - clearing old comments');
        comments.clear();
        commentsOffset.value = 0;
        hasMoreComments.value = true;
        refresh = true; // Force refresh when switching posts
      }

      selectedPostId.value = postId;

      if (refresh) {
        print('🔄 Refreshing comments - clearing list');
        comments.clear(); // ✅ Clear immediately
        commentsOffset.value = 0;
        hasMoreComments.value = true;
        isLoadingComments.value = true;
      } else if (loadMore) {
        if (!hasMoreComments.value || isLoadingMoreComments.value) return;
        isLoadingMoreComments.value = true;
      } else {
        // First time loading or explicit load
        if (commentsOffset.value == 0) {
          print('🔄 Offset is 0 - clearing list');
          comments.clear(); // ✅ Clear when offset is 0
        }
        isLoadingComments.value = true;
      }

      print('📥 Loading comments for post $postId: offset=${commentsOffset.value}, limit=10');

      final response = await _commentsService.getComments(postId: postId, offset: commentsOffset.value, limit: 10);

      if (response['success'] == true && response['data'] != null) {
        final List<CommentModel> parentComments = _commentsService.parseCommentsFromResponse(response);

        if (refresh || commentsOffset.value == 0) {
          comments.assignAll(parentComments.where((comment) => comment.id != null).toList());
        } else {
          comments.addAll(parentComments.where((comment) => comment.id != null).toList());
        }

        // Update pagination state
        hasMoreComments.value = parentComments.length >= 10;
        if (parentComments.isNotEmpty) {
          commentsOffset.value += parentComments.length;
        }

        print('✅ Loaded ${parentComments.length} parent comments. Total: ${comments.length}');
      } else {
        print('⚠️ No comments found or API returned empty data');
        if (commentsOffset.value == 0) {
          comments.clear(); // ✅ Clear if no data on first load
        }
      }
    } catch (e) {
      print('❌ Error loading comments: $e');
      if (commentsOffset.value == 0) {
        comments.clear(); // ✅ Clear on error if first load
      }
    } finally {
      isLoadingComments.value = false;
      isLoadingMoreComments.value = false;
    }
  }

  /// Load more comments
  Future<void> loadMoreComments() async {
    if (selectedPostId.value.isEmpty) return;
    await loadComments(selectedPostId.value, loadMore: true);
  }

  /// Load replies for a specific comment
  Future<List<CommentModel>> loadReplies(String commentId, {int offset = 0, int limit = 10}) async {
    try {
      print('📥 Loading replies for comment $commentId: offset=$offset, limit=$limit');

      final response = await _commentsService.getReplies(commentId: commentId, offset: offset, limit: limit);

      if (response['success'] == true && response['data'] != null) {
        final List<CommentModel> replies = _commentsService.parseCommentsFromResponse(response);

        print('✅ Loaded ${replies.length} replies for comment $commentId');
        return replies;
      }

      return [];
    } catch (e) {
      print('❌ Error loading replies: $e');
      return [];
    }
  }

  /// Add a comment to a post
  Future<void> addComment(String postId, String content, {String? parentCommentId}) async {
    try {
      isAddingComment.value = true;

      final Map<String, dynamic> commentData = {'content': content, 'postId': postId, 'authorId': currentUserId.value};

      if (parentCommentId != null && parentCommentId.isNotEmpty) {
        commentData['parentCommentId'] = parentCommentId;
      }

      final response = await _commentsService.createComment(postId: postId, text: content, parentCommentId: parentCommentId);

      if (response['success'] == true) {
        // Refresh comments for this post (refresh to ensure fresh data)
        await loadComments(postId, refresh: true);

        // Update post comment count
        final postIndex = posts.indexWhere((post) => post.id == postId);
        if (postIndex != -1) {
          posts[postIndex] = posts[postIndex].copyWith(commentsCount: posts[postIndex].commentsCount + 1);
        }

        commentText.value = '';
        replyingToCommentId.value = '';
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to add comment',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
        );
      }
    } catch (e) {
      print('❌ Error adding comment: $e');
      Get.snackbar('Error', 'Failed to add comment', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    } finally {
      isAddingComment.value = false;
    }
  }

  /// Upload media files
  Future<List<String>> uploadMediaFiles(List<XFile> files) async {
    final List<String> uploadedUrls = [];

    // Check if context is available
    final context = Get.context;
    if (context == null) {
      print('❌ Error: Context is null, cannot upload files');
      return uploadedUrls;
    }

    for (final file in files) {
      try {
        final url = await UploadMediaService().callUploadMedia(
          context,
          'images', // folder name - using same as shop controller
          File(file.path),
        );
        if (url.isNotEmpty) {
          uploadedUrls.add(url);
          print('✅ Successfully uploaded: ${file.path} -> $url');
        } else {
          print('❌ Empty URL returned for file: ${file.path}');
        }
      } catch (e) {
        print('❌ Error uploading file ${file.path}: $e');
        // For now, we continue with other files even if one fails
        // You might want to show a user-friendly error message here
      }
    }

    return uploadedUrls;
  }

  /// Reset post creation form
  void _resetPostForm() {
    postContent.value = '';
    selectedMediaUrls.clear();
    selectedMediaFiles.clear();
    pollQuestion.value = '';
    pollOptions.clear();
    selectedPostType.value = PostType.text;
  }

  /// Set selected media file (similar to ShopController pattern)
  void setSelectedMediaFile(File file) {
    selectedMediaFiles.clear(); // Clear previous selections for single image posts
    selectedMediaFiles.add(file);
    print('✅ Media file selected: ${file.path}');
  }

  /// Clear selected media files
  void clearSelectedMediaFiles() {
    selectedMediaFiles.clear();
    selectedMediaUrls.clear();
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

  /// Create a new comment
  // Future<void> createComment(String postId, String content, {String? parentCommentId}) async {
  //   try {
  //     final user = await SharedPrefs.getUser();
  //     if (user == null) {
  //       Get.snackbar('Error', 'Please login to comment');
  //       return;
  //     }
  //
  //     final response = await DataService.createComment({
  //       'postId': postId,
  //       'text': content,
  //       if (parentCommentId != null) 'parentCommentId': parentCommentId,
  //     });
  //
  //     if (response['success'] == true) {
  //       // Refresh comments for this post
  //       await getComments(postId);
  //
  //       Get.snackbar(
  //         'Success',
  //         'Comment posted successfully',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );
  //     } else {
  //       Get.snackbar(
  //         'Error',
  //         response['message'] ?? 'Failed to post comment',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     print('Error creating comment: $e');
  //     Get.snackbar(
  //       'Error',
  //       'Failed to post comment',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }

  /// Get comments for a post
  // Future<void> getComments(String postId) async {
  //   try {
  //     final response = await CommentsApiService().getComments(postId);
  //
  //     if (response['success'] == true) {
  //       final commentsData = response['data'] as List;
  //       final comments = commentsData.map((comment) => CommentModel.fromJson(comment)).toList();
  //
  //       // Update comments for this post
  //       final postIndex = posts.indexWhere((p) => p.id == postId);
  //       if (postIndex != -1) {
  //         // Store comments in a separate map for now
  //         postComments[postId] = comments;
  //         update();
  //       }
  //     }
  //   } catch (e) {
  //     print('Error fetching comments: $e');
  //   }
  // }

  /// Update comment in local state
  void updateCommentInState(Map<String, dynamic> updatedComment) {
    final commentId = updatedComment['id'];

    // Find and update the comment in postComments
    postComments.forEach((postId, comments) {
      final commentIndex = comments.indexWhere((c) => c.id == commentId);
      if (commentIndex != -1) {
        comments[commentIndex] = CommentModel.fromJson(updatedComment);
        update();
      }
    });
  }

  /// Get comments for a specific post
  List<CommentModel> getCommentsForPost(String postId) {
    return postComments[postId] ?? [];
  }

  /// Share a post
  Future<void> sharePost(PostModel post) async {
    try {
      print('🔍 Share button tapped for post: ${post.id}');

      // Call backend to increment share count
      final result = await _dataService.genericDioPostCall('/posts/${post.id}/share', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Share count updated on server');

        // Update local post data with new share count
        if (result.data != null) {
          try {
            final responseData = result.data is Map && result.data['data'] != null ? result.data['data'] : result.data;

            final updatedPost = PostModel.fromJson(responseData);
            final postIndex = posts.indexWhere((p) => p.id == post.id);
            if (postIndex != -1) {
              posts[postIndex] = updatedPost;
              print('✅ Local post updated with new share count: ${updatedPost.sharesCount}');
            }
          } catch (e) {
            print('⚠️ Error parsing updated post: $e');
          }
        }
      }

      // Build share text
      String shareText = '';

      // Build share text based on post type
      if (post.content != null && post.content!.isNotEmpty) {
        shareText += post.content!;
      }

      if (post.question != null && post.question!.isNotEmpty) {
        shareText += '\n\n${post.question!}';
      }

      // Add author information
      shareText += '\n\n- Shared from ${post.displayAuthorName}';

      // Add app information
      shareText += '\n\nShared via Community App';

      print('🔍 Share text: $shareText');

      // Share the post using Flutter's share functionality (no snackbar)
      await Share.share(shareText, subject: 'Check out this post from ${post.displayAuthorName}');

      print('✅ Share dialog opened successfully');
    } catch (e) {
      print('❌ Error sharing post: $e');
      // Only show error snackbar if there's an actual error
      Get.snackbar('Error', 'Failed to share post', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    }
  }

  /// Delete a post (only owner can delete)
  Future<bool> deletePost(String postId) async {
    try {
      print('🗑️ Deleting post: $postId');

      final result = await _dataService.genericDioDeleteCall('/posts/$postId');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Post deleted successfully');

        // Remove post from local list
        posts.removeWhere((post) => post.id == postId);

        Get.snackbar(
          'Success',
          'Post deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );

        return true;
      } else {
        final errorMessage = result?.data?['message'] ?? 'Failed to delete post';
        Get.snackbar('Error', errorMessage, snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return false;
      }
    } catch (e) {
      print('❌ Error deleting post: $e');
      Get.snackbar('Error', 'Failed to delete post. Please try again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      return false;
    }
  }

  /// Check if current user is the owner of a post
  bool isPostOwner(PostModel post) {
    return post.authorId == currentUserId.value;
  }

  /// Toggle save/unsave a post
  Future<bool> toggleSavePost(String postId) async {
    try {
      print('💾 Toggling save for post: $postId');

      final postIndex = posts.indexWhere((post) => post.id == postId);
      if (postIndex == -1) {
        print('⚠️ Post not found in local list');
        return false;
      }

      final post = posts[postIndex];
      final isCurrentlySaved = post.isSaved;

      // Optimistic update
      posts[postIndex] = post.copyWith(isSaved: !isCurrentlySaved);

      final result = await _dataService.genericDioPostCall('/posts/$postId/save', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Save toggled successfully on server');

        // Update with actual data from server response
        if (result.data != null) {
          try {
            final responseData = result.data is Map && result.data['data'] != null ? result.data['data'] : result.data;
            final updatedPost = PostModel.fromJson(responseData);
            posts[postIndex] = updatedPost;
            print('✅ Post updated with server data: isSaved=${updatedPost.isSaved}');
          } catch (e) {
            print('⚠️ Error parsing server response: $e');
            // Keep optimistic update
          }
        }

        Get.snackbar(
          'Success',
          isCurrentlySaved ? 'Post unsaved' : 'Post saved',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );

        return true;
      } else {
        print('❌ Failed to toggle save on server: ${result?.statusCode}');
        // Revert optimistic update
        posts[postIndex] = post;
        Get.snackbar(
          'Error',
          'Failed to save post. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );
        return false;
      }
    } catch (e) {
      print('❌ Error toggling save: $e');
      // Try to revert if possible
      final postIndex = posts.indexWhere((post) => post.id == postId);
      if (postIndex != -1) {
        final post = posts[postIndex];
        posts[postIndex] = post.copyWith(isSaved: !post.isSaved); // Revert
      }
      Get.snackbar(
        'Error',
        'Network error. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: errorTxtColor.value,
        colorText: btnTxtColor.value,
        duration: Duration(seconds: 2),
      );
      return false;
    }
  }

  /// Load saved posts
  Future<void> loadSavedPosts({bool refresh = false}) async {
    try {
      print('\n🔄 ========== LOADING SAVED POSTS ==========');

      if (refresh) {
        currentSavedPage.value = 1;
        hasMoreSavedPosts.value = true;
        isLoadingSavedPosts.value = true;
      } else {
        isLoadingMoreSavedPosts.value = true;
      }

      final limit = 10;
      final offset = (currentSavedPage.value - 1) * limit;

      print('📊 Saved posts request params: offset=$offset, limit=$limit');

      final result = await _dataService.genericDioGetCall('/posts/saved?offset=$offset&limit=$limit');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        List<dynamic> postsData = [];

        if (result.data is Map<String, dynamic>) {
          final responseModel = PostsResponseModel.fromJson(result.data as Map<String, dynamic>);
          postsData = responseModel.data.posts;
        } else if (result.data is Map<String, dynamic>) {
          final responseData = result.data as Map<String, dynamic>;
          if (responseData.containsKey('data') && responseData['data'] is Map<String, dynamic>) {
            final data = responseData['data'] as Map<String, dynamic>;
            postsData = data['posts'] ?? [];
          } else if (responseData.containsKey('posts')) {
            postsData = responseData['posts'] ?? [];
          }
        }

        final List<PostModel> newPosts = postsData
            .map((json) {
              try {
                return PostModel.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                print('❌ Error parsing saved post: $e');
                return null;
              }
            })
            .where((post) => post != null && post.id != null)
            .cast<PostModel>()
            .toList();

        if (refresh || currentSavedPage.value == 1) {
          savedPosts.assignAll(newPosts);
          print('✅ Replaced all saved posts. Total: ${savedPosts.length}');
        } else {
          final existingPostIds = savedPosts.map((p) => p.id).toSet();
          final uniqueNewPosts = newPosts.where((post) => !existingPostIds.contains(post.id)).toList();
          if (uniqueNewPosts.isNotEmpty) {
            savedPosts.addAll(uniqueNewPosts);
            print('✅ Added ${uniqueNewPosts.length} new saved posts (filtered ${newPosts.length - uniqueNewPosts.length} duplicates). Total: ${savedPosts.length}');
          } else {
            print('⚠️ All ${newPosts.length} saved posts were duplicates, skipping add');
          }
        }

        hasMoreSavedPosts.value = newPosts.length >= limit;
        if (newPosts.isNotEmpty) {
          currentSavedPage.value++;
        } else {
          hasMoreSavedPosts.value = false;
        }

        print('✅ Loaded ${newPosts.length} saved posts. Total: ${savedPosts.length}');
      } else {
        print('⚠️ Failed to load saved posts: ${result?.statusCode}');
        Get.snackbar('Error', 'Failed to load saved posts', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      }
    } catch (e) {
      print('❌ Error loading saved posts: $e');
      Get.snackbar('Error', 'Failed to load saved posts', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    } finally {
      isLoadingSavedPosts.value = false;
      isLoadingMoreSavedPosts.value = false;
    }
  }

  /// Report a post
  Future<bool> reportPost(String postId, String reason, {String? description}) async {
    try {
      print('🚨 Reporting post: $postId, reason: $reason');

      final reportData = {'reason': reason, if (description != null && description.isNotEmpty) 'description': description};

      final result = await _dataService.genericDioPostCall('/posts/$postId/report', data: reportData);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Post reported successfully');
        Get.snackbar(
          'Report Submitted',
          'Thank you for your report. Our team will review it shortly.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 3),
        );
        return true;
      } else {
        print('❌ Failed to report post: ${result?.statusCode}');
        String errorMessage = 'Failed to report post. Please try again.';
        if (result?.data != null && result?.data is Map) {
          final errorData = result?.data as Map<String, dynamic>;
          errorMessage = errorData['message'] ?? errorMessage;
        }
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: errorTxtColor.value,
          colorText: btnTxtColor.value,
          duration: Duration(seconds: 2),
        );
        return false;
      }
    } catch (e) {
      print('❌ Error reporting post: $e');
      Get.snackbar(
        'Error',
        'Network error. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: errorTxtColor.value,
        colorText: btnTxtColor.value,
        duration: Duration(seconds: 2),
      );
      return false;
    }
  }

  /// Update a post (only owner can update)
  Future<bool> updatePost({
    required String postId,
    required String content,
    required PostType type,
    List<String>? mediaUrls,
    String? question,
    List<String>? pollOptionsList,
    BuildContext? context,
  }) async {
    try {
      isCreatingPost.value = true;

      // Upload new media files if we have locally stored files
      String? uploadedMediaUrl;
      if ((type == PostType.image || type == PostType.video) && selectedMediaFiles.isNotEmpty) {
        if (context != null) {
          print('📤 Uploading new media file for post update...');
          try {
            final file = selectedMediaFiles.first;
            uploadedMediaUrl = await UploadMediaService().callUploadMedia(context, 'images', file);
            print('✅ New media uploaded successfully: $uploadedMediaUrl');
          } catch (e) {
            print('❌ Error uploading new media: $e');
            Get.snackbar(
              'Error',
              'Failed to upload new media. Please try again.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: errorTxtColor.value,
              colorText: btnTxtColor.value,
            );
            return false;
          }
        }
      }

      // Ensure postId is valid
      if (postId.isEmpty) {
        Get.snackbar('Error', 'Post ID is missing', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return false;
      }

      final Map<String, dynamic> updateData = {
        'id': postId, // Backend DTO requires id in request body (even though it's also in URL)
      };

      print('📝 Post ID being sent: $postId');

      // Add text/content
      if (content.isNotEmpty) {
        updateData['text'] = content;
      }

      // Add media fields if we have new uploaded media or existing media URLs
      // Priority: new uploaded media > passed mediaUrls > existing post media
      String? finalMediaUrl = uploadedMediaUrl;

      if (finalMediaUrl == null && mediaUrls != null && mediaUrls.isNotEmpty) {
        finalMediaUrl = mediaUrls.first;
      }

      // Only include mediaUrl in update if we have a value (keeps existing if not provided)
      if ((type == PostType.image || type == PostType.video) && finalMediaUrl != null) {
        updateData['mediaUrl'] = finalMediaUrl;

        // Set mediaType based on file extension or existing type
        final urlLower = finalMediaUrl.toLowerCase();
        if (urlLower.contains('.jpg') || urlLower.contains('.jpeg') || urlLower.contains('.png') || urlLower.contains('.gif') || urlLower.contains('image')) {
          updateData['mediaType'] = 'image';
        } else if (urlLower.contains('.mp4') || urlLower.contains('.mov') || urlLower.contains('.avi') || urlLower.contains('video')) {
          updateData['mediaType'] = 'video';
        }
      }

      // Update poll/question data
      if (type == PostType.poll) {
        if (question != null && question.isNotEmpty) {
          updateData['question'] = question;
        }
        if (pollOptionsList != null && pollOptionsList.isNotEmpty) {
          // Ensure at least 2 options
          if (pollOptionsList.length < 2) {
            Get.snackbar('Error', 'Poll must have at least 2 options', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
            return false;
          }
          updateData['options'] = pollOptionsList.map((option) => {'text': option.toString()}).toList();
        }
      }

      print('📝 Sending update data: $updateData');
      print('📝 Post ID: $postId');

      // Ensure postId is not empty
      if (postId.isEmpty) {
        Get.snackbar('Error', 'Post ID is missing', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return false;
      }

      final result = await _dataService.genericDioPutCall('/posts/$postId', data: updateData);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        try {
          // Parse updated post from response
          dynamic responseData;
          if (result.data is Map<String, dynamic>) {
            if (result.data['data'] != null) {
              responseData = result.data['data'];
            } else {
              responseData = result.data;
            }
          } else {
            responseData = result.data;
          }

          print('📦 Response data type: ${responseData.runtimeType}');
          print('📦 Response data: $responseData');

          if (responseData is Map<String, dynamic>) {
            final updatedPost = PostModel.fromJson(responseData);

            // Update post in local list
            final postIndex = posts.indexWhere((post) => post.id == postId);
            if (postIndex != -1) {
              posts[postIndex] = updatedPost;
              print('✅ Post updated in local list');
            }

            // Reset form
            _resetPostForm();

            // Show success snackbar
            // Get.snackbar(
            //   'Success',
            //   'Post updated successfully!',
            //   snackPosition: SnackPosition.BOTTOM,
            //   backgroundColor: greenCardColor.value,
            //   colorText: btnTxtColor.value,
            //   duration: Duration(seconds: 2),
            // );

            // Navigate back after successful update
            Get.back();

            return true;
          } else {
            print('❌ Invalid response data format: ${responseData.runtimeType}');
            Get.snackbar('Error', 'Invalid response format', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
            return false;
          }
        } catch (parseError) {
          print('❌ Error parsing response: $parseError');
          print('❌ Response data: ${result.data}');
          Get.snackbar('Error', 'Failed to parse updated post', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
          return false;
        }
      } else {
        // Handle error response
        String errorMessage = 'Failed to update post';
        if (result?.data != null) {
          if (result!.data is Map) {
            final message = result.data['message'];
            if (message is String) {
              errorMessage = message;
            } else if (message is List) {
              errorMessage = message.join(', ');
            }
          } else if (result.data is String) {
            errorMessage = result.data;
          }
        }

        print('❌ Update failed: ${result?.statusCode}, Message: $errorMessage');
        Get.snackbar('Error', errorMessage, snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return false;
      }
    } catch (e) {
      print('❌ Error updating post: $e');
      print('❌ Error type: ${e.runtimeType}');
      Get.snackbar('Error', 'Failed to update post: ${e.toString()}', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      return false;
    } finally {
      isCreatingPost.value = false;
    }
  }

  // /// Create a new comment
  // Future<void> createComment(String postId, String content, {String? parentCommentId}) async {
  //   try {
  //     final user = await SharedPrefs.getUser();
  //     if (user == null) {
  //       Get.snackbar('Error', 'Please login to comment');
  //       return;
  //     }
  //
  //     final response = await _commentsService.createComment(
  //       postId: postId,
  //       text: content,
  //       parentCommentId: parentCommentId,
  //     );
  //
  //     if (response['success'] == true) {
  //       // Refresh comments for this post
  //       await getComments(postId);
  //
  //       Get.snackbar(
  //         'Success',
  //         'Comment posted successfully',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );
  //     } else {
  //       Get.snackbar(
  //         'Error',
  //         response['message'] ?? 'Failed to post comment',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     print('Error creating comment: $e');
  //     Get.snackbar(
  //       'Error',
  //       'Failed to post comment',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }
  //
  // /// Get comments for a specific post
  // Future<void> getComments(String postId) async {
  //   try {
  //     final response = await _commentsService.getComments(postId: postId);
  //
  //     if (response['success'] == true && response['data'] != null) {
  //       final List<CommentModel> commentsList = _commentsService.parseCommentsFromResponse(response);
  //
  //       // Store comments for this post
  //       postComments[postId] = commentsList;
  //
  //       print('✅ Loaded ${commentsList.length} comments for post $postId');
  //     } else {
  //       print('⚠️ No comments found for post $postId');
  //       postComments[postId] = [];
  //     }
  //   } catch (e) {
  //     print('Error fetching comments: $e');
  //     postComments[postId] = [];
  //   }
  // }
  //
  // /// Toggle like on a comment
  // Future<void> toggleCommentLike(String commentId) async {
  //   try {
  //     final response = await _commentsService.toggleCommentLike(commentId: commentId);
  //
  //     if (response['success'] == true) {
  //       // Update the comment in the local state
  //       await updateCommentInState(response['data']);
  //
  //       Get.snackbar(
  //         'Success',
  //         response['message'] ?? 'Comment liked successfully',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );
  //     } else {
  //       Get.snackbar(
  //         'Error',
  //         response['message'] ?? 'Failed to like comment',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     print('Error toggling comment like: $e');
  //     Get.snackbar(
  //       'Error',
  //       'Failed to like comment',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }
  //
  // /// Update comment in local state after like/unlike
  // void updateCommentInState(Map<String, dynamic> updatedComment) {
  //   final commentId = updatedComment['id'];
  //
  //   // Find and update the comment in postComments
  //   for (String postId in postComments.keys) {
  //     final comments = postComments[postId]!;
  //     final commentIndex = comments.indexWhere((c) => c.id == commentId);
  //
  //     if (commentIndex != -1) {
  //       comments[commentIndex] = CommentModel.fromJson(updatedComment);
  //       break;
  //     }
  //   }
  // }
  //
  // /// Get comments for a specific post (for external use)
  // List<CommentModel> getCommentsForPost(String postId) {
  //   return postComments[postId] ?? [];
  // }
}
