import 'dart:math';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'community_controller.dart';
import 'models/post_model.dart';
import 'models/comment_model.dart';
import 'widgets/poll_post_widget.dart';

class PostDetailScreen extends StatefulWidget {
  final PostModel post;

  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final CommunityController controller = Get.find<CommunityController>();
  final TextEditingController commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Observable counts that update in real-time
  late final RxInt commentsCount;
  late final RxInt sharesCount;

  @override
  void initState() {
    super.initState();

    // Initialize counts as observable
    commentsCount = widget.post.commentsCount.obs;
    sharesCount = widget.post.sharesCount.obs;

    // ✅ Load comments with refresh flag to clear any stale data
    controller.loadComments(widget.post.id!, refresh: true);

    // Scroll to bottom when comments are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && controller.comments.isNotEmpty) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        leading: IconButton(
          onPressed: _handleBackPressed,
          icon: Icon(Icons.arrow_back, color: darkGrey.value),
        ),
        title: Text(
          'Post',
          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _sharePost(),
            icon: Icon(Icons.share, color: darkGrey.value),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 0),
              controller: _scrollController,
              child: Column(
                children: [
                  _buildPostContent(),
                  const SizedBox(height: 16),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildCommentsSection()),
                ],
              ),
            ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildPostContent() {
    final post = widget.post;

    return Container(
      // margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(12),
        // boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: lightGrey.value,
                  backgroundImage: post.displayAuthorPicture.isNotEmpty ? NetworkImage(post.displayAuthorPicture) : null,
                  child: post.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 20) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.displayAuthorName,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      Text(
                        post.formattedTime,
                        style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: grey2.value),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Content
          if (post.content != null && post.content!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                post.content!,
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Poll section
          if (post.isPoll) _buildPollSection(),

          // Media section
          if (post.hasMedia) _buildMediaSection(),

          const SizedBox(height: 16),

          // Action buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildPollSection() {
    if (widget.post.pollOptions == null || widget.post.pollOptions!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.post.question != null && widget.post.question!.isNotEmpty) ...[
          Text(
            widget.post.question!,
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
          const SizedBox(height: 12),
        ],
        PollPostWidget(pollOptions: widget.post.pollOptions!, showResults: true, onVote: (optionId) => controller.voteOnPoll(widget.post.id!, optionId)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMediaSection() {
    if (!widget.post.hasMedia) return const SizedBox.shrink();

    return Column(
      children: widget.post.mediaUrls!.map((url) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          width: Get.width,
          // height: 250,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
          child: ClipRRect(
            // borderRadius: BorderRadius.circular(8),
            child: widget.post.isImage
                ? Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: lightGrey.value,
                        child: Icon(Icons.image_not_supported, color: grey2.value, size: 50),
                      );
                    },
                  )
                : Container(
                    color: darkGrey.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.play_circle_outline, color: btnTxtColor.value, size: 60),
                        // Video player would be implemented here
                      ],
                    ),
                  ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildActionButton(
          icon: widget.post.isLiked ? Icons.favorite : Icons.favorite_border,
          label: widget.post.likesCount.toString(),
          isActive: widget.post.isLiked,
          onTap: () => controller.toggleLike(widget.post.id!),
          isLikeButton: true, // ✅ Flag to ensure liked heart is always primary color
        ),
        const SizedBox(width: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.transparent),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(Icons.chat_bubble_outline, key: ValueKey('${Icons.chat_bubble_outline}'), size: 20, color: grey2.value),
              ),
              const SizedBox(width: 6),
              Text(
                commentsCount.value.toString(),
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey2.value),
              ),
            ],
          ),
        ),
        // ✅ Use Obx to reactively update comments count
        // Obx(() => _buildActionButton(icon: Icons.chat_bubble_outline, label: commentsCount.value.toString())),
        const SizedBox(width: 24),
        // ✅ Use Obx to reactively update shares count
        Obx(() => _buildActionButton(icon: Icons.share_outlined, label: sharesCount.value.toString(), onTap: _sharePost)),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, bool isActive = false, VoidCallback? onTap, bool isLikeButton = false}) {
    // For like button, explicitly ensure filled heart is always primary color
    final Color iconColor = isLikeButton ? (icon == Icons.favorite ? primaryColor.value : grey2.value) : (isActive ? primaryColor.value : grey2.value);

    final Color textColor = isActive ? primaryColor.value : grey2.value;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: isActive ? primaryColor.value.withOpacity(0.1) : Colors.transparent),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(icon, key: ValueKey('${icon.hashCode}_$isActive'), size: 20, color: iconColor),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: textColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Container(
      // margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {
        // Loading state - show shimmer
        if (controller.isLoadingComments.value && controller.comments.isEmpty) {
          return _buildCommentsLoadingShimmer();
        }

        // Empty state
        if (controller.comments.isEmpty && !controller.isLoadingComments.value) {
          return Container(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(Icons.chat_bubble_outline, size: 60, color: grey2.value.withOpacity(0.5)),
                const SizedBox(height: 16),
                Text(
                  'No comments yet',
                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: grey2.value),
                ),
                const SizedBox(height: 8),
                Text(
                  'Be the first to comment!',
                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
                ),
              ],
            ),
          );
        }

        // Loaded comments
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Comments (${controller.comments.length})',
                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
              ),
            ),
            ...controller.comments.map((comment) => _buildCommentItem(comment)),

            // Load More Comments Button
            if (controller.hasMoreComments.value)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Obx(
                    () => controller.isLoadingMoreComments.value
                        ? CircularProgressIndicator(color: primaryColor.value, strokeWidth: 2)
                        : TextButton.icon(
                            onPressed: () => controller.loadMoreComments(),
                            icon: Icon(Icons.expand_more, color: primaryColor.value),
                            label: Text(
                              'Load More Comments',
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                            ),
                          ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildCommentsLoadingShimmer() {
    return Skeletonizer(
      enabled: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Comments (0)',
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
            ),
          ),
          ...List.generate(3, (index) => _buildCommentShimmerItem()),
        ],
      ),
    );
  }

  Widget _buildCommentShimmerItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lightGrey.value.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 18, backgroundColor: lightGrey.value),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 10,
                      width: 80,
                      decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.7), borderRadius: BorderRadius.circular(4)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 6),
          Container(
            height: 12,
            width: 200,
            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                height: 10,
                width: 60,
                decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.7), borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: 16),
              Container(
                height: 10,
                width: 60,
                decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.7), borderRadius: BorderRadius.circular(4)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: lightGrey.value,
                backgroundImage: comment.displayAuthorPicture.isNotEmpty ? NetworkImage(comment.displayAuthorPicture) : null,
                child: comment.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 16) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.displayAuthorName,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    Text(
                      comment.formattedTime,
                      style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", color: grey2.value),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _showRepliesBottomSheet(comment),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.reply, color: grey2.value, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            'Reply',
                            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: grey2.value),
                          ),
                          if (comment.hasReplies) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(${comment.repliesLength})',
                              style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", color: grey2.value),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // const SizedBox(width: 8),
                  // InkWell(
                  //   onTap: () => _likeComment(comment),
                  //   borderRadius: BorderRadius.circular(16),
                  //   child: Container(
                  //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  //     child: Row(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Icon(comment.isLiked ? Icons.favorite : Icons.favorite_border, color: comment.isLiked ? primaryColor.value : grey2.value, size: 16),
                  //         if (comment.likesCount > 0) ...[
                  //           const SizedBox(width: 4),
                  //           Text(
                  //             comment.likesCount.toString(),
                  //             style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: comment.isLiked ? primaryColor.value : grey2.value),
                  //           ),
                  //         ],
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment.content!,
            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
          ),

          // Show reply count if has replies
          if (comment.hasReplies) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _showRepliesBottomSheet(comment),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.subdirectory_arrow_right, size: 14, color: primaryColor.value),
                    const SizedBox(width: 6),
                    Text(
                      'View ${comment.repliesLength} ${comment.repliesLength == 1 ? "reply" : "replies"}',
                      style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReplyItem(CommentModel reply) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: lightGrey.value,
          backgroundImage: reply.displayAuthorPicture.isNotEmpty ? NetworkImage(reply.displayAuthorPicture) : null,
          child: reply.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 12) : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    reply.displayAuthorName,
                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    reply.formattedTime,
                    style: TextStyle(fontSize: 10, fontFamily: "Nunito Sans", color: grey2.value),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                reply.content!,
                style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentInput() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor.value,
          border: Border(top: BorderSide(color: lightGrey.value)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.replyingToCommentId.value.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.getReplyText(),
                        style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: primaryColor.value),
                      ),
                    ),
                    IconButton(
                      onPressed: controller.clearReply,
                      icon: Icon(Icons.close, color: primaryColor.value, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentController,
                    decoration: InputDecoration(
                      hintText: 'Write a comment...',
                      hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: lightGrey.value),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: lightGrey.value),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: primaryColor.value),
                      ),
                      filled: true,
                      fillColor: lightGrey.value,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    maxLines: null,
                  ),
                ),
                const SizedBox(width: 12),
                Obx(
                  () => InkWell(
                    onTap: controller.isAddingComment.value ? null : _addComment,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                      child: controller.isAddingComment.value
                          ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value)))
                          : Icon(Icons.send, color: btnTxtColor.value, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addComment() async {
    final content = commentController.text.trim();
    if (content.isEmpty) return;

    await controller.addComment(widget.post.id!, content, parentCommentId: controller.replyingToCommentId.value.isNotEmpty ? controller.replyingToCommentId.value : null);

    // ✅ Update comments count in real-time
    commentsCount.value = controller.comments.length;

    commentController.clear();

    // Scroll to bottom after adding comment
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.minScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _likeComment(CommentModel comment) {
    // Implement comment liking
    print('Like comment ${comment.id}');
  }

  void _sharePost() async {
    // Call controller's sharePost method
    await controller.sharePost(widget.post);

    // Update local shares count to reflect the change
    final updatedPost = controller.posts.firstWhere((p) => p.id == widget.post.id, orElse: () => widget.post);
    sharesCount.value = updatedPost.sharesCount;
  }

  void _showRepliesBottomSheet(CommentModel comment) {
    final TextEditingController replyController = TextEditingController();
    final RxBool isSending = false.obs;
    final RxInt repliesOffset = 0.obs;
    final RxBool hasMoreReplies = true.obs;
    final RxBool isLoadingReplies = false.obs;
    final RxBool isLoadingMoreReplies = false.obs;
    final RxList<CommentModel> displayedReplies = <CommentModel>[].obs;
    final RxInt totalReplies = (comment.replyCount ?? 0).obs;

    // Load replies from API
    Future<void> loadReplies({bool loadMore = false}) async {
      if (loadMore) {
        if (!hasMoreReplies.value || isLoadingMoreReplies.value) return;
        isLoadingMoreReplies.value = true;
      } else {
        isLoadingReplies.value = true;
      }

      try {
        final replies = await controller.loadReplies(comment.id!, offset: repliesOffset.value, limit: 10);

        if (replies.isNotEmpty) {
          if (loadMore) {
            displayedReplies.addAll(replies);
          } else {
            displayedReplies.value = replies;
          }

          repliesOffset.value += replies.length;
          hasMoreReplies.value = displayedReplies.length < totalReplies.value;
        } else {
          hasMoreReplies.value = false;
        }
      } finally {
        isLoadingReplies.value = false;
        isLoadingMoreReplies.value = false;
      }
    }

    // Initialize by loading first batch
    loadReplies();

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: lightGrey.value)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Replies',
                          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Replying to ${comment.displayAuthorName}',
                          style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", color: grey2.value),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _closeTopRouteSafely,
                    icon: Icon(Icons.close, color: darkGrey.value),
                  ),
                ],
              ),
            ),

            // Original Comment
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(width: 1, color: primaryColor.value.withOpacity(0.1)),
                color: lightGrey.value.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: lightGrey.value,
                        backgroundImage: comment.displayAuthorPicture.isNotEmpty ? NetworkImage(comment.displayAuthorPicture) : null,
                        child: comment.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 14) : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        comment.displayAuthorName,
                        style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        comment.formattedTime,
                        style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", color: grey2.value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    comment.content!,
                    style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
                  ),
                ],
              ),
            ),

            // Replies List
            Expanded(
              child: Obx(() {
                // Loading state with shimmer
                if (isLoadingReplies.value && displayedReplies.isEmpty) {
                  return _buildRepliesLoadingShimmer();
                }

                // Empty state
                if (displayedReplies.isEmpty && !isLoadingReplies.value) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 48, color: grey2.value.withOpacity(0.5)),
                        const SizedBox(height: 12),
                        Text(
                          'No replies yet',
                          style: TextStyle(fontSize: 15, fontFamily: "Nunito Sans", color: grey2.value),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Be the first to reply!',
                          style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", color: grey2.value.withOpacity(0.7)),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: displayedReplies.length + (hasMoreReplies.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Load more button
                    if (index == displayedReplies.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Obx(
                            () => isLoadingMoreReplies.value
                                ? CircularProgressIndicator(color: primaryColor.value, strokeWidth: 2)
                                : TextButton.icon(
                                    onPressed: () => loadReplies(loadMore: true),
                                    icon: Icon(Icons.expand_more, color: primaryColor.value, size: 18),
                                    label: Text(
                                      'Load More Replies',
                                      style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                    ),
                                  ),
                          ),
                        ),
                      );
                    }

                    final reply = displayedReplies[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: lightGrey.value,
                                backgroundImage: reply.displayAuthorPicture.isNotEmpty ? NetworkImage(reply.displayAuthorPicture) : null,
                                child: reply.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 14) : null,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  reply.displayAuthorName,
                                  style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ),
                              Text(
                                reply.formattedTime,
                                style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", color: grey2.value),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            reply.content!,
                            style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),

            // Reply Input
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor.value,
                border: Border(top: BorderSide(color: lightGrey.value)),
                boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: replyController,
                        decoration: InputDecoration(
                          hintText: 'Write a reply...',
                          hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: lightGrey.value),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: lightGrey.value),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(color: primaryColor.value),
                          ),
                          filled: true,
                          fillColor: lightGrey.value,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        maxLines: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Obx(
                      () => InkWell(
                        onTap: isSending.value
                            ? null
                            : () async {
                                final content = replyController.text.trim();
                                if (content.isEmpty) return;

                                isSending.value = true;

                                await controller.addComment(widget.post.id!, content, parentCommentId: comment.id);

                                // Reload replies to show the new one
                                repliesOffset.value = 0;
                                await loadReplies();
                                totalReplies.value += 1;

                                replyController.clear();
                                isSending.value = false;

                                // Update comments count
                                commentsCount.value = controller.comments.length;
                              },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                          child: isSending.value
                              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value)))
                              : Icon(Icons.send, color: btnTxtColor.value, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
  }

  void _handleBackPressed() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _closeTopRouteSafely() {
    Navigator.of(context, rootNavigator: true).maybePop();
  }

  Widget _buildRepliesLoadingShimmer() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 14, backgroundColor: lightGrey.value),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 12,
                          width: 100,
                          decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 9,
                          width: 60,
                          decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.7), borderRadius: BorderRadius.circular(4)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 11,
                  width: double.infinity,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(height: 5),
                Container(
                  height: 11,
                  width: 150,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      height: 9,
                      width: 50,
                      decoration: BoxDecoration(color: lightGrey.value.withOpacity(0.7), borderRadius: BorderRadius.circular(4)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
