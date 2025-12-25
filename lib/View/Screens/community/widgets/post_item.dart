import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:typed_data';
import '../models/post_model.dart';
import '../community_controller.dart';
import 'poll_post_widget.dart';
import 'comment_section_widget.dart';

class PostItem extends StatefulWidget {
  final PostModel post;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const PostItem({super.key, required this.post, this.onTap, this.onLike, this.onComment, this.onShare});

  @override
  State<PostItem> createState() => _PostItemState();
}

class _PostItemState extends State<PostItem> {
  bool _showComments = false;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isVideoInitialized = false;
  bool _isVideoPlaying = false;
  Uint8List? _videoThumbnail;

  @override
  void initState() {
    super.initState();
    if (widget.post.isVideo && widget.post.mediaUrls != null && widget.post.mediaUrls!.isNotEmpty) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      final videoUrl = widget.post.mediaUrls!.first;
      print('🎥 Initializing video player for: $videoUrl');

      // Generate thumbnail first
      _generateThumbnail(videoUrl);

      // Initialize video player
      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await _videoController!.initialize();

      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });

        // Create Chewie controller
        _chewieController = ChewieController(
          videoPlayerController: _videoController!,
          autoPlay: false,
          looping: false,
          aspectRatio: _videoController!.value.aspectRatio,
          showControls: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: primaryColor.value,
            handleColor: primaryColor.value,
            backgroundColor: grey2.value.withOpacity(0.3),
            bufferedColor: grey2.value.withOpacity(0.5),
          ),
          placeholder: _videoThumbnail != null
              ? Image.memory(_videoThumbnail!, fit: BoxFit.cover)
              : Container(
                  color: darkGrey.value,
                  child: Icon(Icons.play_circle_outline, color: btnTxtColor.value, size: 60),
                ),
          autoInitialize: true,
        );
      }
    } catch (e) {
      print('❌ Error initializing video: $e');
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
        });
      }
    }
  }

  Future<void> _generateThumbnail(String videoUrl) async {
    try {
      final thumbnail = await VideoThumbnail.thumbnailData(video: videoUrl, imageFormat: ImageFormat.JPEG, maxWidth: 300, quality: 75);

      if (thumbnail != null && mounted) {
        setState(() {
          _videoThumbnail = thumbnail;
        });
      }
    } catch (e) {
      print('⚠️ Error generating thumbnail: $e');
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor.value,
        // borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    if (widget.post.content != null && widget.post.content!.isNotEmpty) _buildContent(),
                    // Show poll section for poll posts OR if there are poll options or question
                    if (widget.post.type == PostType.poll || widget.post.hasPoll || (widget.post.question != null && widget.post.question!.isNotEmpty)) _buildPollSection(),
                    if (widget.post.hasMedia) _buildMediaSection(),
                    const SizedBox(height: 16),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ),

          // Comment section
          if (_showComments) SizedBox(),
          // CommentSectionWidget(
          //   postId: widget.post.id!,
          //   isVisible: _showComments,
          // ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: lightGrey.value,
            backgroundImage: widget.post.displayAuthorPicture.isNotEmpty ? NetworkImage(widget.post.displayAuthorPicture) : null,
            child: widget.post.displayAuthorPicture.isEmpty ? Icon(Icons.person, color: grey2.value, size: 20) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.post.displayAuthorName,
                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
                Text(
                  widget.post.formattedTime,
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
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        widget.post.content!,
        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value, height: 1.4),
      ),
    );
  }

  Widget _buildPollSection() {
    // Enhanced debug logging
    print('\n🗳️ ========== POLL RENDERING ==========');
    print('📝 Post ID: ${widget.post.id}');
    print('📊 Type: ${widget.post.type}');
    print('❓ Question: ${widget.post.question}');
    print('🎯 hasVoted: ${widget.post.hasVoted}');
    print('📋 Options count: ${widget.post.pollOptions?.length ?? 0}');

    if (widget.post.pollOptions != null && widget.post.pollOptions!.isNotEmpty) {
      for (var i = 0; i < widget.post.pollOptions!.length; i++) {
        final opt = widget.post.pollOptions![i];
        print('   ${i + 1}. "${opt.text}" - ${opt.votes} votes (${opt.percentage}%) ${opt.hasUserVoted ? "✓" : ""}');
      }
    }
    print('🔹 Showing: ${widget.post.hasVoted ? "RESULTS" : "VOTING UI"}');
    print('=====================================\n');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.post.question != null && widget.post.question!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.post.question!,
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
            ),
          ],
          if (widget.post.pollOptions != null && widget.post.pollOptions!.isNotEmpty) ...[
            const SizedBox(height: 12),
            PollPostWidget(
              pollOptions: widget.post.pollOptions!,
              showResults: widget.post.hasVoted,
              onVote: (optionId) {
                // Handle vote through controller
                print('🗳️ Vote cast for option: $optionId on post: ${widget.post.id}');
                final controller = Get.find<CommunityController>();
                controller.voteOnPoll(widget.post.id!, optionId);
              },
            ),
          ],
          // Show debug info in development
          if (widget.post.pollOptions != null && widget.post.pollOptions!.isEmpty && (widget.post.question?.isNotEmpty == true)) ...[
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
      ),
    );
  }

  Widget _buildMediaSection() {
    if (!widget.post.hasMedia) return const SizedBox.shrink();

    if (widget.post.isImage && widget.post.mediaUrls!.length == 1) {
      return _buildSingleImage();
    } else if (widget.post.isImage && widget.post.mediaUrls!.length > 1) {
      return _buildImageCarousel();
    } else if (widget.post.isVideo && widget.post.mediaUrls!.length == 1) {
      return _buildVideoPlayer();
    }

    return const SizedBox.shrink();
  }

  Widget _buildSingleImage() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: double.infinity,
      // height: 200,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
      child: ClipRRect(
        // borderRadius: BorderRadius.circular(8),
        child: Image.network(
          widget.post.mediaUrls!.first,
          fit: BoxFit.contain,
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
        itemCount: widget.post.mediaUrls!.length,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(right: index < widget.post.mediaUrls!.length - 1 ? 8 : 0),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.post.mediaUrls![index],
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
    if (!widget.post.isVideo || widget.post.mediaUrls == null || widget.post.mediaUrls!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(color: darkGrey.value),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _isVideoInitialized && _chewieController != null
            ? Chewie(controller: _chewieController!)
            : Stack(
                alignment: Alignment.center,
                children: [
                  // Show thumbnail while loading
                  if (_videoThumbnail != null)
                    Image.memory(_videoThumbnail!, width: double.infinity, height: 250, fit: BoxFit.cover)
                  else
                    Container(
                      color: darkGrey.value.withOpacity(0.9),
                      child: Icon(Icons.play_circle_outline, color: btnTxtColor.value, size: 60),
                    ),
                  // Loading indicator
                  if (!_isVideoInitialized) CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value)),
                ],
              ),
      ),
    );
  }

  Widget _buildActionButtons() {
    // Debug print to check comments count
    print('📊 Post ${widget.post.id} - Comments count: ${widget.post.commentsCount}');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          _buildActionButton(
            icon: widget.post.isLiked ? Icons.favorite : Icons.favorite_border,
            label: '${widget.post.likesCount}',
            isActive: widget.post.isLiked,
            onTap: widget.onLike,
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
                  "${widget.post.commentsCount}",
                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: grey2.value),
                ),
              ],
            ),
          ),
          // _buildActionButton(
          //   icon: _showComments ? Icons.chat_bubble : Icons.chat_bubble_outline,
          //   label: '${widget.post.commentsCount}', // ✅ Shows count including replies
          //   isActive: _showComments,
          //   onTap: () {
          //     // setState(() {
          //     //   _showComments = !_showComments;
          //     // });
          //   },
          // ),
          const SizedBox(width: 24),
          _buildActionButton(
            icon: widget.post.isShared ? Icons.share : Icons.share_outlined,
            label: '${widget.post.sharesCount}',
            isActive: widget.post.isShared,
            onTap: widget.onShare,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, bool isActive = false, VoidCallback? onTap, bool isLikeButton = false}) {
    // For like button, explicitly ensure filled heart is always primary color
    final Color iconColor = isLikeButton ? (icon == Icons.favorite ? primaryColor.value : grey2.value) : (isActive ? primaryColor.value : grey2.value);

    final Color textColor = isActive ? primaryColor.value : grey2.value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('🔍 Action button tapped: $label, isActive: $isActive');
          if (onTap != null) {
            onTap();
            // Add haptic feedback for better UX
            // HapticFeedback.lightImpact();
          }
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: primaryColor.value.withOpacity(0.2),
        highlightColor: primaryColor.value.withOpacity(0.1),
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
      ),
    );
  }

  void _showMoreOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: background.value,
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
            if (widget.post.authorId == Get.find<CommunityController>().currentUserId.value) ...[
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
      leading: Icon(icon, color: isDestructive ? errorTxtColor.value : grey2.value),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", color: isDestructive ? errorTxtColor.value : darkGrey.value),
      ),
      onTap: () {
        Get.back();
        // Handle option selection
      },
    );
  }
}
