// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../models/comment_model.dart';
// import '../community_controller.dart';
// import 'comment_widget.dart';
// import 'comment_input_widget.dart';
// import '../../../../Constants/colors.dart';
//
// class CommentSectionWidget extends StatefulWidget {
//   final String postId;
//   final bool isVisible;
//
//   const CommentSectionWidget({
//     super.key,
//     required this.postId,
//     required this.isVisible,
//   });
//
//   @override
//   State<CommentSectionWidget> createState() => _CommentSectionWidgetState();
// }
//
// class _CommentSectionWidgetState extends State<CommentSectionWidget> {
//   final CommunityController controller = Get.find<CommunityController>();
//   String? replyingToCommentId;
//   String? replyingToUserName;
//
//   @override
//   void initState() {
//     super.initState();
//     if (widget.isVisible) {
//       // Load comments when section becomes visible
//       controller.getComments(widget.postId);
//     }
//   }
//
//   @override
//   void didUpdateWidget(CommentSectionWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.isVisible && !oldWidget.isVisible) {
//       // Load comments when section becomes visible
//       controller.getComments(widget.postId);
//     }
//   }
//
//   void _handleComment(String content) async {
//     await controller.createComment(
//       widget.postId,
//       content,
//       parentCommentId: replyingToCommentId,
//     );
//
//     // Reset reply state
//     setState(() {
//       replyingToCommentId = null;
//       replyingToUserName = null;
//     });
//   }
//
//   void _handleReply(String commentId, String userName) {
//     setState(() {
//       replyingToCommentId = commentId;
//       replyingToUserName = userName;
//     });
//   }
//
//   void _cancelReply() {
//     setState(() {
//       replyingToCommentId = null;
//       replyingToUserName = null;
//     });
//   }
//
//   void _handleCommentLike(String commentId) {
//     controller.toggleCommentLike(commentId);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!widget.isVisible) {
//       return const SizedBox.shrink();
//     }
//
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border(
//           top: BorderSide(color: Colors.grey[200]!),
//         ),
//       ),
//       child: Column(
//         children: [
//           // Comments list
//           Container(
//             constraints: const BoxConstraints(maxHeight: 300),
//             child: Obx(() {
//               final comments = controller.getCommentsForPost(widget.postId);
//
//               if (comments.isEmpty) {
//                 return Container(
//                   padding: const EdgeInsets.all(32),
//                   child: Column(
//                     children: [
//                       Icon(
//                         Icons.chat_bubble_outline,
//                         size: 48,
//                         color: Colors.grey[400],
//                       ),
//                       const SizedBox(height: 16),
//                       Text(
//                         'No comments yet',
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Be the first to comment!',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey[500],
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }
//
//               return ListView.builder(
//                 padding: const EdgeInsets.all(16),
//                 itemCount: comments.length,
//                 itemBuilder: (context, index) {
//                   final comment = comments[index];
//                   return CommentWidget(
//                     comment: comment,
//                     onLike: () => _handleCommentLike(comment.id!),
//                     onReply: () => _handleReply(comment.id!, comment.displayAuthorName),
//                   );
//                 },
//               );
//             }),
//           ),
//
//           // Comment input
//           CommentInputWidget(
//             postId: widget.postId,
//             parentCommentId: replyingToCommentId,
//             replyingTo: replyingToUserName,
//             onComment: _handleComment,
//             onCancel: _cancelReply,
//           ),
//         ],
//       ),
//     );
//   }
// }
