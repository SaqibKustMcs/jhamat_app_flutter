import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/comment_model.dart';
import '../../../../Constants/colors.dart';

class CommentWidget extends StatelessWidget {
  final CommentModel comment;
  final VoidCallback? onLike;
  final VoidCallback? onReply;
  final bool showReplies;

  const CommentWidget({
    super.key,
    required this.comment,
    this.onLike,
    this.onReply,
    this.showReplies = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Comment header
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: primaryColor.value,
                backgroundImage: comment.displayAuthorPicture.isNotEmpty
                    ? NetworkImage(comment.displayAuthorPicture)
                    : null,
                child: comment.displayAuthorPicture.isEmpty
                    ? Text(
                        comment.displayAuthorName.isNotEmpty
                            ? comment.displayAuthorName[0].toUpperCase()
                            : 'A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.displayAuthorName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      comment.formattedTime,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Comment content
          Text(
            comment.content ?? '',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          
          // Comment actions
          Row(
            children: [
              InkWell(
                onTap: onLike,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: comment.isLiked ? primaryColor.value.withOpacity(0.1) : Colors.transparent,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        comment.isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: comment.isLiked ? primaryColor.value : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        comment.likesCount.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: comment.isLiked ? primaryColor.value : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              if (showReplies)
                InkWell(
                  onTap: onReply,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.reply,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Reply',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          
          // Replies section (if any)
          if (showReplies && comment.hasReplies) ...[
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.only(left: 16),
              child: Column(
                children: comment.replies!
                    .map((reply) => CommentWidget(
                          comment: reply,
                          onLike: onLike,
                          showReplies: false,
                        ))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
