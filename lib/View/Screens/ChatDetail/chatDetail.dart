import 'dart:async';
import 'dart:math' as math;
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Chat/chat_controller.dart';
import '../../../Models/Chat/chat_room_model.dart';
import '../../../Models/Chat/message_model.dart';
import '../../Widgets/imagePickerActionSheet.dart';
import '../../../Services/uploadMediaService.dart';
import '../../../Services/voice_recording_service.dart';
import '../../../Services/sharedPrefs.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../Widgets/ChatBubble/enhanced_chat_bubble.dart';

class ChatDetailScreen extends StatefulWidget {
  final ChatRoomModel chatRoom;

  const ChatDetailScreen({super.key, required this.chatRoom});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final ChatController chatController = Get.find<ChatController>();
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  Timer? _typingTimer;
  bool _isTyping = false;

  // Voice recording
  late VoiceRecordingService voiceRecordingService;
  bool _isRecording = false;
  bool _isLongPressing = false;

  // Reactive text state
  final RxString _messageText = ''.obs;

  // Voice message metadata
  double _lastRecordingDuration = 0.0;
  int _lastRecordingFileSize = 0;

  // Audio playback
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingMessageId;
  bool _isPlaying = false;
  Duration _playbackPosition = Duration.zero;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<void>? _completionSubscription;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onMessagesScroll);

    // Initialize voice recording service
    voiceRecordingService = Get.put(VoiceRecordingService());

    // Ensure reactive variable is in sync with text controller
    _syncTextState();

    // Set current chat room immediately and load messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatRoomId = _getChatRoomId();
      if (chatRoomId != null) {
        print('🚀 ChatDetailScreen initializing for chat room: $chatRoomId');
        // Set current chat room ID immediately so WebSocket messages are captured
        chatController.currentChatRoomId.value = chatRoomId;
        print('🚀 Set ChatController.currentChatRoomId to: $chatRoomId');
        chatController.loadMessages(chatRoomId);
      } else {
        print('❌ Chat room ID is null, cannot initialize chat detail screen');
        Get.back();
        controllerToast(
          'Error',
          'Invalid chat room',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      if (!mounted || !_isPlaying) return;
      setState(() {
        _playbackPosition = position;
      });
    });

    _completionSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _currentlyPlayingMessageId = null;
        _isPlaying = false;
        _playbackPosition = Duration.zero;
      });
    });
  }

  /// Helper method to safely get chat room ID
  String? _getChatRoomId() {
    final chatRoomId = widget.chatRoom.id;
    if (chatRoomId == null || chatRoomId.isEmpty) {
      return null;
    }
    return chatRoomId;
  }

  /// Helper method to sync reactive variable with text controller
  void _syncTextState() {
    _messageText.value = messageController.text;
  }

  @override
  void dispose() {
    scrollController.removeListener(_onMessagesScroll);
    _typingTimer?.cancel();
    messageController.dispose();
    scrollController.dispose();

    // Clean up voice recording
    if (_isRecording) {
      voiceRecordingService.cancelRecording();
    }

    // Clean up audio player
    _positionSubscription?.cancel();
    _completionSubscription?.cancel();
    _audioPlayer.dispose();

    // Clean up reactive text variable
    _messageText.close();

    // Mark messages as read when user leaves the chat
    // Use addPostFrameCallback to avoid setState during dispose
    if (widget.chatRoom.id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        chatController.markChatRoomAsRead(widget.chatRoom.id!);
      });
    }

    // Leave chat room when screen is disposed
    // Use addPostFrameCallback to avoid setState during dispose
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chatController.leaveChatRoom();
    });
    super.dispose();
  }

  void _onMessagesScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    // reverse:true -> older messages are reached near maxScrollExtent
    if (position.pixels >= position.maxScrollExtent - 160) {
      chatController.loadMoreMessages();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBuyer = widget.chatRoom.buyerId == chatController.currentUserId.value;
    final otherUser = isBuyer ? widget.chatRoom.seller : widget.chatRoom.buyer;

    return WillPopScope(
      onWillPop: () async {
        // Mark messages as read when user uses system back button
        if (widget.chatRoom.id != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            chatController.markChatRoomAsRead(widget.chatRoom.id!);
          });
        }
        return true; // Allow navigation back
      },
      child: Scaffold(
        backgroundColor: background.value,
        appBar: AppBar(
          backgroundColor: primaryColor.value,
          elevation: 0,
          leading: InkWell(
            onTap: () {
              // Mark messages as read when user presses back button
              if (widget.chatRoom.id != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  chatController.markChatRoomAsRead(widget.chatRoom.id!);
                });
              }
              Get.back();
            },
            child: Icon(Icons.arrow_back_ios, color: btnTxtColor.value, size: 20),
          ),
          title: Row(
            children: [
              // Profile image
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
                child: otherUser?.profilePic != null && otherUser!.profilePic.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          otherUser.profilePic,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.person, size: 20, color: grey2.value);
                          },
                        ),
                      )
                    : Icon(Icons.person, size: 20, color: grey2.value),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      otherUser?.fullName ?? otherUser?.name ?? 'Unknown User',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: btnTxtColor.value,
                      ),
                    ),
                    Text(
                      widget.chatRoom.shop?.shopName ?? 'Shop',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: btnTxtColor.value.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            // More options
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: btnTxtColor.value),
              onSelected: (value) {
                switch (value) {
                  case 'delete':
                    _showDeleteChatConfirmation();
                    break;
                  case 'block':
                    _showBlockUserConfirmation();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Delete Chat', style: TextStyle(color: darkGrey.value)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(
                    children: [
                      Icon(Icons.block, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text('Block User', style: TextStyle(color: darkGrey.value)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: Obx(() {
                print(
                  '🔄 ChatDetailScreen Obx rebuild - messages count: ${chatController.messages.length}',
                );
                print(
                  '🔄 ChatDetailScreen Obx rebuild - isLoadingMessages: ${chatController.isLoadingMessages.value}',
                );
                print(
                  '🔄 ChatDetailScreen Obx rebuild - currentChatRoomId: ${chatController.currentChatRoomId.value}',
                );

                if (chatController.isLoadingMessages.value) {
                  print('🔄 Building loading state');
                  return _buildLoadingState();
                }

                if (chatController.messages.isEmpty) {
                  print('🔄 Building empty state');
                  return _buildEmptyState();
                }

                print('🔄 Building messages list with ${chatController.messages.length} messages');
                return _buildMessagesList();
              }),
            ),

            // Message input
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => _buildSkeletonMessage(index % 2 == 0),
      ),
    );
  }

  Widget _buildSkeletonMessage(bool isMe) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
            ),
            SizedBox(width: 8),
          ],
          Container(
            width: 200,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightGrey.value,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                SizedBox(height: 4),
                Container(
                  height: 12,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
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
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: primaryColor.value.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.chat_bubble_outline, size: 40, color: primaryColor.value),
          ),
          SizedBox(height: 16),
          Text(
            'Start a conversation',
            style: TextStyle(
              fontSize: 18,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Send a message to begin chatting',
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w400,
              color: grey2.value,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: scrollController,
      padding: EdgeInsets.all(16),
      itemCount: chatController.messages.length + (chatController.isLoadingMoreMessages.value ? 1 : 0),
      reverse: true,
      itemBuilder: (context, index) {
        if (index >= chatController.messages.length) {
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
        final message = chatController.messages[index];
        final isMe = message.senderId == chatController.currentUserId.value;
        final currentDate = message.createdAt ?? DateTime.now();
        final nextDate = (index + 1 < chatController.messages.length)
            ? (chatController.messages[index + 1].createdAt ?? DateTime.now())
            : null;
        final shouldShowDateDivider =
            nextDate == null || !_isSameDate(currentDate, nextDate);

        return Column(
          children: [
            if (shouldShowDateDivider) _buildDateDivider(currentDate),
            _buildMessageBubble(message, isMe),
          ],
        );
      },
    );
  }

  Widget _buildMessageBubble(MessageModel message, bool isMe) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
              child: message.sender?.profilePic != null && message.sender!.profilePic.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        message.sender!.profilePic,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.person, size: 16, color: grey2.value);
                        },
                      ),
                    )
                  : Icon(Icons.person, size: 16, color: grey2.value),
            ),
            SizedBox(width: 8),
          ],

          // Enhanced Message bubble with custom painter
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              child: _buildEnhancedMessageBubble(message, isMe),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedMessageBubble(MessageModel message, bool isMe) {
    final otherBubbleColor = cardColor.value;
    final otherTextColor = darkGrey.value;

    return EnhancedChatBubble(
      message: message.messageContent,
      isFromMe: isMe,
      backgroundColor: isMe ? primaryColor.value : otherBubbleColor,
      textColor: isMe ? Colors.white : otherTextColor,
      maxWidth: isMe
          ? MediaQuery.of(context).size.width * 0.75
          : MediaQuery.of(context).size.width * 0.75,
      cornerRadius: 18.0,
      tailLength: isMe ? 0.0 : 12.0,
      showShadow: true,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Message content
          if (message.isTextMessage)
            Text(
              message.messageContent,
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w400,
                color: isMe ? Colors.white : otherTextColor,
                height: 1.3, // Better line height for readability
              ),
            )
          else if (message.isImageMessage)
            _buildImageMessage(message)
          else if (message.isVideoMessage)
            _buildVideoMessage(message)
          else if (message.isFileMessage)
            _buildFileMessage(message)
          else if (message.isVoiceMessage)
            _buildVoiceMessage(message),

          SizedBox(height: 6),

          // Time and read status
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                _formatMessageTime(message.createdAt ?? DateTime.now()),
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w400,
                  color: isMe ? Colors.white.withOpacity(0.8) : grey2.value,
                ),
              ),
              if (isMe) ...[
                SizedBox(width: 4),
                Icon(
                  message.isRead ? Icons.done_all : Icons.done,
                  size: 14,
                  color: message.isRead ? Colors.blue.shade300 : Colors.white.withOpacity(0.8),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageMessage(MessageModel message) {
    return Container(
      constraints: BoxConstraints(maxWidth: 200, maxHeight: 200),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: message.mediaUrl != null
            ? Image.network(
                message.mediaUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 100,
                    color: lightGrey.value,
                    child: Icon(Icons.broken_image, color: grey2.value),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 100,
                    color: lightGrey.value,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                        color: primaryColor.value,
                      ),
                    ),
                  );
                },
              )
            : Container(
                height: 100,
                color: lightGrey.value,
                child: Icon(Icons.image, color: grey2.value),
              ),
      ),
    );
  }

  Widget _buildVideoMessage(MessageModel message) {
    return Container(
      width: 200,
      height: 120,
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
      child: Stack(
        children: [
          if (message.metadata?.thumbnail != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                message.metadata!.thumbnail!,
                fit: BoxFit.cover,
                width: 200,
                height: 120,
              ),
            ),
          Center(
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.play_arrow, color: Colors.white, size: 24),
            ),
          ),
          if (message.metadata?.duration != null)
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _formatDuration(message.metadata!.duration!),
                  style: TextStyle(fontSize: 12, color: Colors.white, fontFamily: "Nunito Sans"),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFileMessage(MessageModel message) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.attach_file, color: grey2.value),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.metadata?.fileName ?? 'File',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w500,
                    color: darkGrey.value,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (message.metadata?.fileSize != null)
                  Text(
                    _formatFileSize(message.metadata!.fileSize!),
                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", color: grey2.value),
                  ),
              ],
            ),
          ),
          Icon(Icons.download, color: primaryColor.value),
        ],
      ),
    );
  }

  Widget _buildVoiceMessage(MessageModel message) {
    final isCurrentlyPlaying = _currentlyPlayingMessageId == message.id;
    final bars = _getWaveHeights(message);
    final totalDurationMs = ((message.metadata?.duration ?? 0) * 1000).clamp(1, 3600000);
    final playedMs = isCurrentlyPlaying ? _playbackPosition.inMilliseconds.clamp(0, totalDurationMs) : 0;
    final progress = (playedMs / totalDurationMs).clamp(0.0, 1.0);
    final activeBars = (bars.length * progress).floor();
    final durationText = message.metadata?.duration != null
        ? _formatDuration(message.metadata!.duration!)
        : '00:00';

    return GestureDetector(
      onTap: () => _toggleVoicePlayback(message),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: cardColor.value,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isCurrentlyPlaying ? primaryColor.value.withOpacity(0.35) : lightGrey.value),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.value,
              ),
              child: Icon(
                isCurrentlyPlaying && _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 18,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 26,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(bars.length, (i) {
                          final isPlayed = i <= activeBars;
                          return AnimatedContainer(
                            duration: Duration(milliseconds: 120),
                            width: 2.6,
                            height: bars[i],
                            decoration: BoxDecoration(
                              color: isPlayed ? primaryColor.value : grey2.value.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    durationText,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: grey2.value,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<double> _getWaveHeights(MessageModel message) {
    final seedString = [
      message.id ?? '',
      message.mediaUrl ?? '',
      message.createdAt?.millisecondsSinceEpoch.toString() ?? '',
      message.metadata?.duration?.toString() ?? '',
      message.metadata?.fileSize?.toString() ?? '',
      message.messageContent,
    ].join('|');
    final seed = seedString.hashCode.abs();
    return List<double>.generate(22, (index) {
      final v = ((seed + (index * 53) + (index * index * 7)) % 14) + 3; // 3..16
      return v.toDouble();
    });
  }

  Widget _buildMessageInput() {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
      decoration: BoxDecoration(
        color: background.value,
        boxShadow: [
          BoxShadow(color: darkGrey.value.withOpacity(0.06), blurRadius: 10, offset: Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          // Image/Attachment button
          IconButton(
            onPressed: _showAttachmentOptions,
            icon: Icon(Icons.image_outlined, color: primaryColor.value),
          ),

          // Message input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Obx(() {
                final typingUsers = chatController.getTypingUsers();
                final hintText = typingUsers.isNotEmpty ? ' typing...' : 'Type a message...';

                return TextField(
                  controller: messageController,
                  onChanged: (text) {
                    print('📝 Text changed: "$text"');
                    _messageText.value = text;
                    _onTextChanged(text);
                  },
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      color: grey2.value,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                );
              }),
            ),
          ),

          SizedBox(width: 8),

          // Dynamic Send/Voice button
          Obx(() => _buildSendOrVoiceButton()),
        ],
      ),
    );
  }

  Widget _buildSendOrVoiceButton() {
    // Use reactive variables to track text changes
    final hasText = _messageText.value.trim().isNotEmpty;
    final isRecording = voiceRecordingService.isRecording.value;

    // Also check the controller text as a fallback
    final controllerText = messageController.text.trim();
    final actuallyHasText = hasText || controllerText.isNotEmpty;

    print(
      '🔘 Button state: hasText=$hasText, controllerText="$controllerText", actuallyHasText=$actuallyHasText, isRecording=$isRecording',
    );

    if (actuallyHasText || isRecording) {
      // Show send button when there's text or recording
      return Container(
        decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
        child: IconButton(
          onPressed: isRecording ? _stopAndSendVoiceMessage : _sendMessage,
          icon: Icon(Icons.send, color: Colors.white),
        ),
      );
    } else {
      // Show voice button when no text
      return GestureDetector(
        onLongPressStart: (_) {
          print('🎤 Long press started');
          setState(() {
            _isLongPressing = true;
          });
          // Use Future.microtask to avoid GetX context issues
          Future.microtask(() => _startVoiceRecording());
        },
        onLongPressEnd: (_) {
          print('🎤 Long press ended');
          setState(() {
            _isLongPressing = false;
          });
          _stopVoiceRecording();
        },
        onLongPressCancel: () {
          print('🎤 Long press cancelled');
          setState(() {
            _isLongPressing = false;
          });
          // Only cancel if we're actually recording
          if (_isRecording) {
            _cancelVoiceRecording();
          }
        },
        child: _LongPressWaveMicVisual(
          isActive: _isLongPressing || _isRecording,
          child: Container(
            decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
            child: IconButton(
              onPressed: null, // Disable tap, only long press works
              icon: Icon(Icons.mic, color: Colors.white),
            ),
          ),
        ),
      );
    }
  }

  void _onTextChanged(String text) {
    final chatRoomId = _getChatRoomId();
    if (chatRoomId == null) return;

    if (text.isNotEmpty && !_isTyping) {
      _isTyping = true;
      chatController.startTyping(chatRoomId);
    }

    _typingTimer?.cancel();
    _typingTimer = Timer(Duration(seconds: 2), () {
      if (_isTyping) {
        _isTyping = false;
        chatController.stopTyping(chatRoomId);
      }
    });
  }

  void _sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final isBuyer = widget.chatRoom.buyerId == chatController.currentUserId.value;
    final receiverId = isBuyer ? widget.chatRoom.sellerId : widget.chatRoom.buyerId;

    final chatRoomId = _getChatRoomId();
    if (chatRoomId == null) {
      controllerToast(
        'Error',
        'Invalid chat room',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    if (receiverId.isEmpty) {
      controllerToast(
        'Error',
        'Cannot determine receiver for message',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    chatController.sendMessage(
      chatRoomId: chatRoomId,
      receiverId: receiverId,
      messageType: MessageType.text,
      messageContent: text,
    );

    messageController.clear();
    _syncTextState(); // Ensure reactive variable is synced
    print(
      '🧹 Cleared message: _messageText.value="${_messageText.value}", controller.text="${messageController.text}"',
    );

    if (_isTyping) {
      _isTyping = false;
      chatController.stopTyping(chatRoomId);
    }

    // Scroll to bottom to show latest messages
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (scrollController.hasClients) {
    //     scrollController.animateTo(scrollController.position.maxScrollExtent, duration: Duration(milliseconds: 300), curve: Curves.easeOut);
    //   }
    // });
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: grey2.value.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 24),

            Text(
              'Send Attachment',
              style: TextStyle(
                fontSize: 20,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w700,
                color: darkGrey.value,
              ),
            ),
            SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(Icons.camera_alt, 'Camera', () {
                  Get.back();
                  _pickImageFromCamera();
                }),
                _buildAttachmentOption(Icons.photo_library, 'Gallery', () {
                  Get.back();
                  _pickImageFromGallery();
                }),
              ],
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: primaryColor.value.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primaryColor.value, size: 28),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontFamily: "Nunito Sans",
              fontWeight: FontWeight.w500,
              color: darkGrey.value,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteChatConfirmation() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Chat',
          style: TextStyle(
            fontSize: 20,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this chat? This action cannot be undone.',
          style: TextStyle(
            fontSize: 16,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey2.value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: grey2.value,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              // TODO: Implement delete chat
              controllerToast(
                'Info',
                'Delete chat functionality coming soon',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.orange.shade400,
                colorText: Colors.white,
                margin: const EdgeInsets.all(10),
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w700,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBlockUserConfirmation() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Block User',
          style: TextStyle(
            fontSize: 20,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        content: Text(
          'Are you sure you want to block this user? You will not be able to receive messages from them.',
          style: TextStyle(
            fontSize: 16,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey2.value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: grey2.value,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              // TODO: Implement block user
              controllerToast(
                'Info',
                'Block user functionality coming soon',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.orange.shade400,
                colorText: Colors.white,
                margin: const EdgeInsets.all(10),
              );
            },
            child: Text(
              'Block',
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w700,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatMessageTime(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  Widget _buildDateDivider(DateTime dateTime) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Divider(color: grey1.value)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              _formatDateDividerText(dateTime),
              style: TextStyle(
                fontSize: 12,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: grey2.value,
              ),
            ),
          ),
          Expanded(child: Divider(color: grey1.value)),
        ],
      ),
    );
  }

  String _formatDateDividerText(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final yesterday = today.subtract(Duration(days: 1));

    if (msgDay == today) return 'Today';
    if (msgDay == yesterday) return 'Yesterday';
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Pick image from camera
  void _pickImageFromCamera() {
    ImagePickerActionSheet(
      onCompletion: (result) {
        if (result is File || result is XFile) {
          _sendImageMessage(result);
        } else if (result is String && result != 'No file selected.') {
          controllerToast(
            'Error',
            result,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
        }
      },
    ).imgFromCamera(context);
  }

  /// Pick image from gallery
  void _pickImageFromGallery() {
    ImagePickerActionSheet(
      onCompletion: (result) {
        if (result is File || result is XFile) {
          _sendImageMessage(result);
        } else if (result is String && result != 'No file selected.') {
          controllerToast(
            'Error',
            result,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
        }
      },
    ).imgFromGallery(context);
  }

  /// Send image message
  Future<void> _sendImageMessage(dynamic imageFile) async {
    try {
      // Show loading indicator
      Get.dialog(
        Center(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: background.value,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primaryColor.value),
                SizedBox(height: 16),
                Text(
                  'Sending image...',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w500,
                    color: darkGrey.value,
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Convert to File if it's XFile
      File file;
      if (imageFile is XFile) {
        file = File(imageFile.path);
      } else {
        file = imageFile as File;
      }

      // Upload image to server
      final uploadService = UploadMediaService();
      final uploadResult = await uploadService.callUploadMedia(context, 'chat', file);

      if (uploadResult != null && uploadResult.isNotEmpty) {
        // Validate chat room ID before sending
        final chatRoomId = widget.chatRoom.id;
        if (chatRoomId == null || chatRoomId.isEmpty) {
          Get.back(); // Close loading dialog
          controllerToast(
            'Error',
            'Chat room ID is missing',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
          return;
        }

        // Determine receiver ID safely
        final currentUserId = chatController.currentUserId.value;
        final receiverId = widget.chatRoom.buyerId == currentUserId
            ? widget.chatRoom.sellerId
            : widget.chatRoom.buyerId;

        if (receiverId.isEmpty) {
          Get.back(); // Close loading dialog
          controllerToast(
            'Error',
            'Cannot determine receiver for message',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
          return;
        }

        // Send image message
        await chatController.sendMessage(
          chatRoomId: chatRoomId,
          receiverId: receiverId,
          messageType: MessageType.image,
          messageContent: 'Image',
          mediaUrl: uploadResult,
        );

        Get.back(); // Close loading dialog
        controllerToast(
          'Success',
          'Image sent successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      } else {
        Get.back(); // Close loading dialog
        controllerToast(
          'Error',
          'Failed to upload image',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      Get.back(); // Close loading dialog
      print('Error sending image: $e');
      controllerToast(
        'Error',
        'Failed to send image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  // Voice Recording Methods
  Future<void> _startVoiceRecording() async {
    try {
      print('🎤 ChatDetail: Starting voice recording...');

      // Prevent multiple recording attempts
      if (_isRecording) {
        print('🎤 ChatDetail: Already recording, ignoring start request');
        return;
      }

      final success = await voiceRecordingService.startRecording();
      print('🎤 ChatDetail: Recording start result: $success');
      if (success) {
        setState(() {
          _isRecording = true;
        });
        print('🎤 ChatDetail: Recording state set to true, showing indicator...');

        // Show recording indicator
        _showRecordingIndicator();
      } else {
        // Show alternative options for devices that don't support recording
        _showRecordingAlternatives();
      }
    } catch (e) {
      print('Error starting voice recording: $e');
      controllerToast(
        'Error',
        'Failed to start recording: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  Future<void> _stopVoiceRecording() async {
    print('⏹️ ChatDetail: _stopVoiceRecording called - _isRecording: $_isRecording');
    if (!_isRecording) {
      print('⏹️ ChatDetail: Not recording, ignoring stop request');
      return;
    }

    try {
      // Store metadata before stopping
      _lastRecordingDuration = voiceRecordingService.recordingDuration.value;
      _lastRecordingFileSize = voiceRecordingService.getRecordingFileSize();

      print(
        '⏹️ ChatDetail: Storing metadata - duration: $_lastRecordingDuration, fileSize: $_lastRecordingFileSize',
      );

      final recordingPath = await voiceRecordingService.stopRecording();
      print('⏹️ ChatDetail: Recording stopped, path: $recordingPath');

      setState(() {
        _isRecording = false;
      });

      if (recordingPath != null && File(recordingPath).existsSync()) {
        print('⏹️ ChatDetail: Recording file exists, sending directly');
        // Close recording indicator first
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back();
        }
        // Send voice message directly like WhatsApp
        await _sendVoiceMessage(recordingPath);
      } else {
        print('⏹️ ChatDetail: Recording file does not exist or is null');
        // Close recording indicator first
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back();
        }
        controllerToast(
          'Error',
          'Recording file not found. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      print('Error stopping voice recording: $e');
      setState(() {
        _isRecording = false;
      });
      // Close recording indicator on error
      if (Get.key.currentState?.canPop() ?? false) {
        Get.back();
      }
    }
  }

  Future<void> _cancelVoiceRecording() async {
    print('❌ ChatDetail: _cancelVoiceRecording called - _isRecording: $_isRecording');
    if (!_isRecording) return;

    try {
      print('❌ ChatDetail: Calling voiceRecordingService.cancelRecording()...');
      await voiceRecordingService.cancelRecording();
      setState(() {
        _isRecording = false;
      });
      print('❌ ChatDetail: Recording cancelled successfully');
    } catch (e) {
      print('Error cancelling voice recording: $e');
      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _stopAndSendVoiceMessage() async {
    if (!_isRecording) return;

    try {
      // Store metadata before stopping
      _lastRecordingDuration = voiceRecordingService.recordingDuration.value;
      _lastRecordingFileSize = voiceRecordingService.getRecordingFileSize();

      final recordingPath = await voiceRecordingService.stopRecording();
      setState(() {
        _isRecording = false;
      });

      if (recordingPath != null && File(recordingPath).existsSync()) {
        // Close recording indicator first
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back();
        }
        await _sendVoiceMessage(recordingPath);
      }
    } catch (e) {
      print('Error stopping and sending voice message: $e');
      setState(() {
        _isRecording = false;
      });
      // Close recording indicator on error
      if (Get.key.currentState?.canPop() ?? false) {
        Get.back();
      }
    }
  }

  void _showRecordingIndicator() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: grey2.value.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 24),

            // Animated recording indicator
            _buildAnimatedRecordingIndicator(),
            SizedBox(height: 16),

            Text(
              'Recording...',
              style: TextStyle(
                fontSize: 18,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            SizedBox(height: 8),

            // Duration with animation
            _buildAnimatedDuration(),
            SizedBox(height: 24),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Delete button
                GestureDetector(
                  onTap: () {
                    if (Get.key.currentState?.canPop() ?? false) {
                      Get.back();
                    }
                    _cancelVoiceRecording();
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red.shade300, width: 2),
                    ),
                    child: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 28),
                  ),
                ),

                // Recording status indicator
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle),
                  child: Icon(Icons.mic, color: Colors.white, size: 28),
                ),

                // Send recorded voice message
                GestureDetector(
                  onTap: _stopAndSendVoiceMessage,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: primaryColor.value.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor.value.withOpacity(0.3), width: 2),
                    ),
                    child: Icon(Icons.send, color: primaryColor.value, size: 28),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Instructions
            Text(
              'Release to send • Tap delete to cancel',
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedRecordingIndicator() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1000),
      tween: Tween(begin: 0.8, end: 1.2),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.red.shade400.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulsing background
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.red.shade400.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
                // Microphone icon
                Icon(Icons.mic, color: Colors.white, size: 40),
                // Recording dot
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      onEnd: () {
        // Restart animation
        if (voiceRecordingService.isRecording.value) {
          _buildAnimatedRecordingIndicator();
        }
      },
    );
  }

  Widget _buildAnimatedDuration() {
    return Obx(() {
      // Access the observable directly to ensure proper GetX reactivity
      final duration = voiceRecordingService.recordingDuration.value;
      final formattedDuration =
          '${(duration / 60).floor().toString().padLeft(2, '0')}:${(duration % 60).floor().toString().padLeft(2, '0')}';

      return TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: 500),
        tween: Tween(begin: 0.9, end: 1.0),
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: primaryColor.value.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryColor.value.withOpacity(0.3)),
              ),
              child: Text(
                formattedDuration,
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w700,
                  color: primaryColor.value,
                ),
              ),
            ),
          );
        },
      );
    });
  }

  void _showRecordingAlternatives() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: background.value,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: grey2.value.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 24),

            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: Colors.orange.shade100, shape: BoxShape.circle),
              child: Icon(Icons.mic_off, color: Colors.orange.shade600, size: 30),
            ),
            SizedBox(height: 16),

            Text(
              'Voice Recording Not Available',
              style: TextStyle(
                fontSize: 18,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            SizedBox(height: 8),

            Text(
              'Your device doesn\'t support voice recording. This might be an emulator or device without microphone support.',
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),

            // Alternative options
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Get.back();
                      // Focus on text input
                      FocusScope.of(context).requestFocus(FocusNode());
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primaryColor.value),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Type Message',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: primaryColor.value,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      // Show image picker
                      _pickImageFromGallery();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor.value,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Send Image',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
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

  Future<void> _sendVoiceMessage(String recordingPath) async {
    try {
      final recFile = File(recordingPath);
      final uploadName = recFile.uri.pathSegments.isNotEmpty
          ? recFile.uri.pathSegments.last
          : 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final uploadSize = recFile.existsSync() ? recFile.lengthSync() : _lastRecordingFileSize;

      // Upload voice file to server
      final uploadService = UploadMediaService();
      final uploadResult = await uploadService.callUploadMedia(
        context,
        'chat',
        recFile,
      );

      if (uploadResult != null && uploadResult.isNotEmpty) {
        // Validate chat room ID before sending
        final chatRoomId = widget.chatRoom.id;
        if (chatRoomId == null || chatRoomId.isEmpty) {
          controllerToast(
            'Error',
            'Chat room ID is missing',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
          return;
        }

        // Determine receiver ID safely
        final currentUserId = chatController.currentUserId.value;
        final receiverId = widget.chatRoom.buyerId == currentUserId
            ? widget.chatRoom.sellerId
            : widget.chatRoom.buyerId;

        if (receiverId.isEmpty) {
          controllerToast(
            'Error',
            'Cannot determine receiver for message',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
          return;
        }

        // Send voice message
        await chatController.sendMessage(
          chatRoomId: chatRoomId,
          receiverId: receiverId,
          messageType: MessageType.voice,
          messageContent: 'Voice Message',
          mediaUrl: uploadResult,
          metadata: MessageMetadata(
            duration: _lastRecordingDuration.round(),
            fileName: uploadName,
            fileSize: uploadSize,
          ),
        );

        // Auto-play the sent voice message like WhatsApp
        _autoPlaySentVoiceMessage(uploadResult);
      } else {
        controllerToast(
          'Error',
          'Failed to upload voice message',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      print('Error sending voice message: $e');
      controllerToast(
        'Error',
        'Failed to send voice message: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  // Auto-play sent voice message like WhatsApp
  Future<void> _autoPlaySentVoiceMessage(String mediaUrl) async {
    try {
      // Wait a short time for the message to appear in the UI
      await Future.delayed(Duration(milliseconds: 500));

      // Stop any currently playing audio
      await _stopCurrentPlayback();

      // Same path as manual play: auth download on Android when URL is protected/tiny-error body.
      await _playVoiceSource(mediaUrl);

      // Find the message in the chat to update UI state
      MessageModel? sentMessage;
      try {
        sentMessage = chatController.messages.firstWhere(
          (msg) => msg.mediaUrl == mediaUrl && msg.isVoiceMessage,
        );
      } catch (e) {
        // Message not found yet, continue without setting UI state
        print('Voice message not found in chat list yet');
      }

      if (sentMessage != null) {
        setState(() {
          _currentlyPlayingMessageId = sentMessage!.id;
          _isPlaying = true;
          _playbackPosition = Duration.zero;
        });
      } else {
        // Set a temporary playing state for auto-play
        setState(() {
          _currentlyPlayingMessageId = 'temp_voice_play';
          _isPlaying = true;
          _playbackPosition = Duration.zero;
        });
      }
    } catch (e) {
      print('Error auto-playing sent voice message: $e');
    }
  }

  // Voice Playback Methods
  Future<void> _toggleVoicePlayback(MessageModel message) async {
    try {
      if (_currentlyPlayingMessageId == message.id) {
        // Currently playing this message - pause/stop it
        if (_isPlaying) {
          await _audioPlayer.pause();
          setState(() {
            _isPlaying = false;
          });
        } else {
          await _audioPlayer.resume();
          setState(() {
            _isPlaying = true;
          });
        }
      } else {
        // Play this message (stop any currently playing)
        await _stopCurrentPlayback();

        if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty) {
          await _playVoiceSource(message.mediaUrl!);

          setState(() {
            _currentlyPlayingMessageId = message.id;
            _isPlaying = true;
            _playbackPosition = Duration.zero;
          });
        } else {
          controllerToast(
            'Error',
            'Voice message file not available',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
        }
      }
    } catch (e) {
      print('Error playing voice message: $e');
      controllerToast(
        'Error',
        'Failed to play voice message',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  Future<void> _stopCurrentPlayback() async {
    try {
      await _audioPlayer.stop();
      setState(() {
        _currentlyPlayingMessageId = null;
        _isPlaying = false;
        _playbackPosition = Duration.zero;
      });
    } catch (e) {
      print('Error stopping audio playback: $e');
    }
  }


  Future<void> _playVoiceSource(String source) async {
    if (source.startsWith('http')) {
      await _playProtectedOrPublicUrl(source);
      return;
    }

    await _audioPlayer.play(DeviceFileSource(source));
  }

  Future<void> _playProtectedOrPublicUrl(String url) async {
    const int minAudioBytes = 256;

    final token = await SharedPrefs.getToken();
    final tempDir = await getTemporaryDirectory();
    final lastSeg = Uri.tryParse(url)?.pathSegments.last ?? 'audio.bin';
    final ext = lastSeg.contains('.') ? lastSeg.split('.').last : 'm4a';
    final localPath = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.$ext';

    final headers = <String, dynamic>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = token.startsWith('Bearer ') ? token : 'Bearer $token';
    }

    // Prefer authenticated download first. Android often "plays" 403/error HTML saved as
    // a tiny file (e.g. 44 bytes) via UrlSource — hear nothing. Only accept HTTP 200 and min size.
    try {
      final response = await Dio().download(
        url,
        localPath,
        options: Options(
          headers: headers,
          followRedirects: true,
          validateStatus: (status) => status == 200,
          receiveTimeout: const Duration(seconds: 45),
        ),
        deleteOnError: true,
      );

      final file = File(localPath);
      if (response.statusCode == 200 && file.existsSync()) {
        final len = file.lengthSync();
        if (len > minAudioBytes) {
          await _audioPlayer.stop();
          await _audioPlayer.play(DeviceFileSource(localPath));
          return;
        }
        try {
          await file.delete();
        } catch (_) {}
        print('⚠️ Voice download too small ($len bytes), not playing garbage/error body');
      }
    } catch (e) {
      print('⚠️ Authenticated voice download failed: $e');
    }

    // Fallback: direct URL (public CDN or token-less media).
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      print('❌ Voice playback failed: $e');
      if (mounted) {
        controllerToast(
          'Error',
          'Could not play voice message',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    }
  }
}

class _LongPressWaveMicVisual extends StatefulWidget {
  final bool isActive;
  final Widget child;

  const _LongPressWaveMicVisual({required this.isActive, required this.child});

  @override
  State<_LongPressWaveMicVisual> createState() => _LongPressWaveMicVisualState();
}

class _LongPressWaveMicVisualState extends State<_LongPressWaveMicVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 900));
    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _LongPressWaveMicVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final t = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.isActive)
                ...List.generate(3, (i) {
                  final phase = (t + (i * 0.22)) % 1.0;
                  return Transform.scale(
                    scale: 1.0 + (phase * 0.9),
                    child: Opacity(
                      opacity: (1.0 - phase) * 0.35,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: primaryColor.value.withOpacity(0.6), width: 2),
                        ),
                      ),
                    ),
                  );
                }),
              if (widget.isActive)
                Positioned(
                  top: 2,
                  child: Row(
                    children: List.generate(5, (i) {
                      final h = 4.0 + (math.sin((t * 2 * math.pi) + i) + 1) * 4.0;
                      return Container(
                        margin: EdgeInsets.symmetric(horizontal: 1),
                        width: 2.2,
                        height: h,
                        decoration: BoxDecoration(
                          color: primaryColor.value,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ),
              widget.child,
            ],
          );
        },
      ),
    );
  }
}
