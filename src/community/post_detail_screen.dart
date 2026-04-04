import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../lib/Constants/colors.dart';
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

  @override
  void initState() {
    super.initState();
    controller.loadComments(widget.post.id!);
    
    // Scroll to bottom when comments are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && controller.comments.isNotEmpty) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
          style: TextStyle(
            fontSize: 18,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w600,
            color: darkGrey.value,
          ),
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
              controller: _scrollController,
              child: Column(
                children: [
                  _buildPostContent(),
                  const SizedBox(height: 16),
                  _buildCommentsSection(),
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
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: lightGrey.value,
                backgroundImage: post.displayAuthorPicture.isNotEmpty
                    ? NetworkImage(post.displayAuthorPicture)
                    : null,
                child: post.displayAuthorPicture.isEmpty
                    ? Icon(Icons.person, color: grey2.value, size: 20)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.displayAuthorName,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: darkGrey.value,
                      ),
                    ),
                    Text(
                      post.formattedTime,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Nunito Sans",
                        color: grey2.value,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Content
          if (post.content != null && post.content!.isNotEmpty) ...[
            Text(
              post.content!,
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                color: darkGrey.value,
                height: 1.4,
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
            style: TextStyle(
              fontSize: 16,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
            ),
          ),
          const SizedBox(height: 12),
        ],
        PollPostWidget(
          pollOptions: widget.post.pollOptions!,
          showResults: true,
          onVote: (optionId) => controller.voteOnPoll(widget.post.id!, optionId),
        ),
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
          width: double.infinity,
          height: 250,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: lightGrey.value,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: widget.post.isImage
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: lightGrey.value,
                        child: Icon(
                          Icons.image_not_supported,
                          color: grey2.value,
                          size: 50,
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.black,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.play_circle_outline, color: Colors.white, size: 60),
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
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          icon: Icons.chat_bubble_outline,
          label: widget.post.commentsCount.toString(),
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          icon: Icons.share_outlined,
          label: widget.post.sharesCount.toString(),
          onTap: _sharePost,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isActive ? primaryColor.value.withOpacity(0.1) : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? primaryColor.value : grey2.value,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w500,
                color: isActive ? primaryColor.value : grey2.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() {
        if (controller.comments.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 60,
                  color: grey2.value.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No comments yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w500,
                    color: grey2.value,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Be the first to comment!',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Nunito Sans",
                    color: grey2.value,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Comments (${controller.comments.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w600,
                  color: darkGrey.value,
                ),
              ),
            ),
            ...controller.comments.map((comment) => _buildCommentItem(comment)),
          ],
        );
      }),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: lightGrey.value,
                backgroundImage: comment.displayAuthorPicture.isNotEmpty
                    ? NetworkImage(comment.displayAuthorPicture)
                    : null,
                child: comment.displayAuthorPicture.isEmpty
                    ? Icon(Icons.person, color: grey2.value, size: 16)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.displayAuthorName,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: darkGrey.value,
                      ),
                    ),
                    Text(
                      comment.formattedTime,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: "Nunito Sans",
                        color: grey2.value,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => controller.setReplyingTo(comment.id!),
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
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: "Nunito Sans",
                              color: grey2.value,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _likeComment(comment),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            comment.isLiked ? Icons.favorite : Icons.favorite_border,
                            color: comment.isLiked ? primaryColor.value : grey2.value,
                            size: 16,
                          ),
                          if (comment.likesCount > 0) ...[
                            const SizedBox(width: 4),
                            Text(
                              comment.likesCount.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: "Nunito Sans",
                                color: comment.isLiked ? primaryColor.value : grey2.value,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment.content!,
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Nunito Sans",
              color: darkGrey.value,
              height: 1.4,
            ),
          ),
          
          // Replies
          if (comment.hasReplies) ...[
            const SizedBox(height: 12),
            ...comment.replies!.map((reply) => Container(
              margin: const EdgeInsets.only(left: 32, bottom: 8),
              child: _buildReplyItem(reply),
            )),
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
          backgroundImage: reply.displayAuthorPicture.isNotEmpty
              ? NetworkImage(reply.displayAuthorPicture)
              : null,
          child: reply.displayAuthorPicture.isEmpty
              ? Icon(Icons.person, color: grey2.value, size: 12)
              : null,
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
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    reply.formattedTime,
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: "Nunito Sans",
                      color: grey2.value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                reply.content!,
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: "Nunito Sans",
                  color: darkGrey.value,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentInput() {
    return Obx(() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: lightGrey.value),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (controller.replyingToCommentId.value.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: primaryColor.value.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.getReplyText(),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Nunito Sans",
                        color: primaryColor.value,
                      ),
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
                    hintStyle: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      color: grey2.value,
                    ),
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
              Obx(() => InkWell(
                onTap: controller.isAddingComment.value ? null : _addComment,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.value,
                    shape: BoxShape.circle,
                  ),
                  child: controller.isAddingComment.value
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              )),
            ],
          ),
        ],
      ),
    ));
  }

  void _addComment() {
    final content = commentController.text.trim();
    if (content.isEmpty) return;

    controller.addComment(
      widget.post.id!,
      content,
      parentCommentId: controller.replyingToCommentId.value.isNotEmpty
          ? controller.replyingToCommentId.value
          : null,
    );

    commentController.clear();
    
    // Scroll to bottom after adding comment
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _likeComment(CommentModel comment) {
    // Implement comment liking
    print('Like comment ${comment.id}');
  }

  void _sharePost() {
    Get.snackbar(
      'Share',
      'Sharing functionality would be implemented here',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: primaryColor.value,
      colorText: Colors.white,
    );
  }

  void _handleBackPressed() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}
