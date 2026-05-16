import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Chat/chat_controller.dart';
import '../../../Models/Chat/chat_room_model.dart';
import '../ChatDetail/chatDetail.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatController chatController = Get.put(ChatController());
  final ScrollController _chatRoomsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _chatRoomsScrollController.addListener(_onChatRoomsScroll);
    // Load chat rooms when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chatController.loadChatRooms();
    });
  }

  void _onChatRoomsScroll() {
    if (!_chatRoomsScrollController.hasClients) return;
    final position = _chatRoomsScrollController.position;
    if (position.pixels >= position.maxScrollExtent - 160) {
      chatController.loadMoreChatRooms();
    }
  }

  @override
  void dispose() {
    _chatRoomsScrollController.dispose();
    // Don't dispose chat controller here as it's global
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColor.value,
        elevation: 0,
        leading: Navigator.of(context).canPop()
            ? InkWell(
                onTap: () => Get.back(),
                child: Icon(Icons.arrow_back_ios, color: btnTxtColor.value, size: 20),
              )
            : null,
        title: Text(
          'Messages',
          style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: btnTxtColor.value),
        ),
        actions: [
          // Connection status indicator
          Obx(
            () => InkWell(
              onTap: !chatController.isConnected.value ? () => chatController.reconnect() : null,
              child: Container(
                margin: EdgeInsets.only(right: 16),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: chatController.isConnected.value ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: chatController.isConnected.value ? Colors.green : Colors.red, shape: BoxShape.circle),
                    ),
                    SizedBox(width: 4),
                    Text(
                      chatController.isConnected.value ? 'Online' : 'Tap to reconnect',
                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: chatController.isConnected.value ? Colors.green : Colors.red),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (chatController.isLoading.value) {
          return _buildLoadingState();
        }

        if (chatController.chatRooms.isEmpty) {
          return _buildEmptyState();
        }

        return _buildChatRoomsList();
      }),
    );
  }

  Widget _buildLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(padding: EdgeInsets.all(16), itemCount: 5, itemBuilder: (context, index) => _buildSkeletonChatRoom()),
    );
  }

  Widget _buildSkeletonChatRoom() {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightGrey.value.withOpacity(0.6)),
        boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          // Profile image skeleton
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
          ),
          SizedBox(width: 16),
          // Content skeleton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 16,
                  width: 120,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                ),
                SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 200,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(7)),
                ),
                SizedBox(height: 4),
                Container(
                  height: 12,
                  width: 80,
                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6)),
                ),
              ],
            ),
          ),
          // Unread badge skeleton
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.chat_bubble_outline, size: 60, color: primaryColor.value),
          ),
          SizedBox(height: 24),
          Text(
            'No Messages Yet',
            style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
          ),
          SizedBox(height: 12),
          Text(
            'Start a conversation by visiting\na shop and tapping the chat icon',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
          ),
          SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: primaryColor.value,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Explore Shops',
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatRoomsList() {
    return RefreshIndicator(
      onRefresh: () => chatController.loadChatRooms(),
      child: ListView.builder(
        controller: _chatRoomsScrollController,
        padding: EdgeInsets.all(16),
        itemCount: chatController.chatRooms.length + (chatController.isLoadingMoreChatRooms.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= chatController.chatRooms.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: primaryColor.value),
                ),
              ),
            );
          }
          final chatRoom = chatController.chatRooms[index];
          return _buildChatRoomCard(chatRoom);
        },
      ),
    );
  }

  Widget _buildChatRoomCard(ChatRoomModel chatRoom) {
    // Determine if current user is buyer or seller
    final isBuyer = chatRoom.buyerId == chatController.currentUserId.value;
    final otherUser = isBuyer ? chatRoom.seller : chatRoom.buyer;
    final unreadCount = isBuyer ? chatRoom.unreadCount.buyer : chatRoom.unreadCount.seller;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightGrey.value.withOpacity(0.6)),
        boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openChatDetail(chatRoom),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // Profile image
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
                      child: otherUser?.profilePic != null && otherUser!.profilePic.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.network(
                                otherUser.profilePic,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(Icons.person, size: 28, color: grey2.value);
                                },
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                      strokeWidth: 2,
                                      color: primaryColor.value,
                                    ),
                                  );
                                },
                              ),
                            )
                          : Icon(Icons.person, size: 28, color: grey2.value),
                    ),
                    // Online status indicator
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: background.value, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and time
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              otherUser?.fullName ?? otherUser?.name ?? 'Unknown User',
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (chatRoom.lastMessage != null)
                            Text(
                              _formatTime(chatRoom.lastMessage!.timestamp),
                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                            ),
                        ],
                      ),
                      SizedBox(height: 4),

                      // Shop name
                      // Text(
                      //   chatRoom.shop?.shopName ?? 'Shop',
                      //   style: TextStyle(
                      //     fontSize: 14,
                      //     fontFamily: "Nunito Sans",
                      //     fontWeight: FontWeight.w500,
                      //     color: primaryColor.value,
                      //   ),
                      //   maxLines: 1,
                      //   overflow: TextOverflow.ellipsis,
                      // ),
                      // SizedBox(height: 4),

                      // Last message
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chatRoom.lastMessage?.content ?? 'No messages yet',
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: unreadCount > 0 ? darkGrey.value : grey2.value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: primaryColor.value, borderRadius: BorderRadius.circular(12)),
                              child: Text(
                                unreadCount > 99 ? '99+' : unreadCount.toString(),
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openChatDetail(ChatRoomModel chatRoom) async {
    // Mark messages as read when opening chat
    chatController.markChatRoomAsRead(chatRoom.id!);

    await Get.to(() => ChatDetailScreen(chatRoom: chatRoom));
    // Single controlled refresh after returning from detail screen.
    if (mounted) {
      await chatController.loadChatRooms();
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}
