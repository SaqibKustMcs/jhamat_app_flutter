import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/post_model.dart';
import '../community_controller.dart';
import 'poll_post_widget.dart';

class PostItem extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const PostItem({super.key, required this.post, this.onTap, this.onLike, this.onComment, this.onShare});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 12),
                if (post.content != null && post.content!.isNotEmpty) _buildContent(),
                // Show poll section for poll posts OR if there are poll options or question
                if (post.type == PostType.poll || post.hasPoll || (post.question != null && post.question!.isNotEmpty)) _buildPollSection(),
                if (post.hasMedia) _buildMediaSection(),
                const SizedBox(height: 16),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
        IconButton(
          onPressed: () => _showMoreOptions(),
          icon: Icon(Icons.more_vert, color: grey2.value),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Text(
      post.content!,
      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
    );
  }

  Widget _buildPollSection() {
    // Debug logging
    print('🔍 Building poll section for post ${post.id}:');
    print('  - Post type: ${post.type}');
    print('  - Is poll: ${post.isPoll}');
    print('  - Has poll: ${post.hasPoll}');
    print('  - Question: ${post.question}');
    print('  - Poll options: ${post.pollOptions?.length ?? 0}');
    print('  - Poll options content: ${post.pollOptions}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.question != null && post.question!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            post.question!,
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
        ],
        if (post.pollOptions != null && post.pollOptions!.isNotEmpty) ...[
          const SizedBox(height: 12),
          PollPostWidget(
            pollOptions: post.pollOptions!,
            onVote: (optionId) {
              // Handle vote - this would be managed by the controller
              print('🔍 Vote cast for option: $optionId');
            },
          ),
        ],
        // Show debug info in development
        if (post.pollOptions != null && post.pollOptions!.isEmpty && (post.question?.isNotEmpty == true)) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Text('Poll detected but no options available', style: TextStyle(fontSize: 12, color: Colors.orange.shade700)),
          ),
        ],
      ],
    );
  }

  Widget _buildMediaSection() {
    if (!post.hasMedia) return const SizedBox.shrink();

    if (post.isImage && post.mediaUrls!.length == 1) {
      return _buildSingleImage();
    } else if (post.isImage && post.mediaUrls!.length > 1) {
      return _buildImageCarousel();
    } else if (post.isVideo && post.mediaUrls!.length == 1) {
      return _buildVideoPlayer();
    }

    return const SizedBox.shrink();
  }

  Widget _buildSingleImage() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          post.mediaUrls!.first,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: lightGrey.value,
              child: Icon(Icons.image_not_supported, color: grey2.value, size: 50),
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      height: 200,
      child: PageView.builder(
        itemCount: post.mediaUrls!.length,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(right: index < post.mediaUrls!.length - 1 ? 8 : 0),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                post.mediaUrls![index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: lightGrey.value,
                    child: Icon(Icons.image_not_supported, color: grey2.value, size: 50),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.black),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Placeholder for video player
            Container(
              color: Colors.black87,
              child: Icon(Icons.play_circle_outline, color: Colors.white, size: 60),
            ),
            // Video thumbnail would go here
            // VideoPlayer widget would be implemented here
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildActionButton(icon: post.isLiked ? Icons.favorite : Icons.favorite_border, label: post.likesCount.toString(), isActive: post.isLiked, onTap: onLike),
        const SizedBox(width: 24),
        _buildActionButton(icon: Icons.chat_bubble_outline, label: post.commentsCount.toString(), onTap: onComment),
        const SizedBox(width: 24),
        _buildActionButton(icon: Icons.share_outlined, label: post.sharesCount.toString(), onTap: onShare),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, bool isActive = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: isActive ? primaryColor.value.withOpacity(0.1) : Colors.transparent),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isActive ? primaryColor.value : grey2.value),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: isActive ? primaryColor.value : grey2.value),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: grey2.value, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            _buildOptionTile(Icons.bookmark_border, 'Save Post'),
            _buildOptionTile(Icons.report_outlined, 'Report Post'),
            if (post.authorId == Get.find<CommunityController>().currentUserId.value) ...[
              _buildOptionTile(Icons.edit_outlined, 'Edit Post'),
              _buildOptionTile(Icons.delete_outline, 'Delete Post', isDestructive: true),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(IconData icon, String title, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : grey2.value),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", color: isDestructive ? Colors.red : darkGrey.value),
      ),
      onTap: () {
        Get.back();
        // Handle option selection
      },
    );
  }
}
