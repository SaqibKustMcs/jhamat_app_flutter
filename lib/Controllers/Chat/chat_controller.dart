import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import '../../Models/Chat/chat_room_model.dart';
import '../../Models/Chat/message_model.dart';
import '../../Services/Api/chat_api_service.dart';
import '../../Services/websocket_service.dart';
import '../../Services/sharedPrefs.dart';

class ChatController extends GetxController {
  final ChatApiService _chatApiService = ChatApiService();
  final WebSocketService _webSocketService = WebSocketService();
  static const int _pageSize = 10;

  // Public getter for WebSocketService
  WebSocketService get webSocketService => _webSocketService;

  // Observable variables
  final RxList<ChatRoomModel> chatRooms = <ChatRoomModel>[].obs;
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMessages = false.obs;
  final RxBool isLoadingMoreChatRooms = false.obs;
  final RxBool isLoadingMoreMessages = false.obs;
  final RxBool hasMoreChatRooms = true.obs;
  final RxBool hasMoreMessages = true.obs;
  final RxString currentChatRoomId = ''.obs;
  final RxString currentUserId = ''.obs;
  final RxInt unreadCount = 0.obs;
  final RxMap<String, bool> typingUsers = <String, bool>{}.obs;
  final RxBool isConnected = false.obs;
  int _chatRoomsOffset = 0;
  int _messagesOffset = 0;

  // Flag to prevent updates after disposal
  bool _isDisposed = false;

  // Stream subscriptions
  StreamSubscription<MessageModel>? _messageSubscription;
  StreamSubscription<Map<String, dynamic>>? _typingSubscription;
  StreamSubscription<Map<String, dynamic>>? _readSubscription;
  StreamSubscription<Map<String, dynamic>>? _chatRoomSubscription;
  StreamSubscription<int>? _unreadCountSubscription;
  StreamSubscription<String>? _errorSubscription;
  StreamSubscription<bool>? _connectionStatusSubscription;
  Timer? _chatRoomsRefreshDebounce;

  @override
  void onInit() {
    super.onInit();
    _initializeWebSocket();
    _setupWebSocketListeners();
  }

  @override
  void onClose() {
    _isDisposed = true;
    _disposeSubscriptions();
    _webSocketService.dispose();
    super.onClose();
  }

  /// Initialize WebSocket connection
  Future<void> _initializeWebSocket() async {
    try {
      final userId = await SharedPrefs.getUserId();
      if (userId != null && userId.isNotEmpty) {
        currentUserId.value = userId;
        await _webSocketService.initialize(userId);
        isConnected.value = _webSocketService.isConnected;

        if (!isConnected.value) {
          print('⚠️ WebSocket connection failed, will retry...');
          // Retry connection after 3 seconds
          Future.delayed(Duration(seconds: 3), () {
            if (!isConnected.value) {
              _initializeWebSocket();
            }
          });
        }
      } else {
        print('⚠️ No user ID available for WebSocket initialization');
      }
    } catch (e) {
      print('❌ Failed to initialize WebSocket: $e');
      // Retry connection after 5 seconds
      Future.delayed(Duration(seconds: 5), () {
        _initializeWebSocket();
      });
    }
  }

  /// Setup WebSocket event listeners
  void _setupWebSocketListeners() {
    _messageSubscription = _webSocketService.messageStream.listen((message) {
      print('📨 WebSocket message received in ChatController:');
      print('📨 Message chatRoomId: ${message.chatRoomId}');
      print('📨 Current chatRoomId: ${currentChatRoomId.value}');
      print('📨 Message content: ${message.messageContent}');
      print('📨 Message senderId: ${message.senderId}');

      // Add new message to the current chat if it matches
      // Also handle case where we have messages for this chat room but currentChatRoomId might be empty temporarily
      final shouldAddMessage =
          currentChatRoomId.value == message.chatRoomId ||
          (currentChatRoomId.value.isEmpty &&
              messages.isNotEmpty &&
              messages.any((msg) => msg.chatRoomId == message.chatRoomId));

      if (shouldAddMessage) {
        print('✅ Message belongs to current chat room, adding to messages list');
        // Check if message already exists to avoid duplicates
        final existingIndex = messages.indexWhere((msg) => msg.id == message.id);
        if (existingIndex == -1) {
          // Reconcile with any pending temp/local optimistic message first.
          final tempIndex = _findMatchingTempMessageIndex(message);
          if (tempIndex != -1) {
            messages[tempIndex] = _mergeIncomingWithExisting(message, messages[tempIndex]);
            print('📨 Replaced temp message with realtime message');
          } else {
            // Add new message at index 0 (top of the list)
            messages.insert(0, message);
            print('📨 Added new message to observable list. Total messages: ${messages.length}');
          }
        } else {
          // Update existing message (in case of status changes)
          messages[existingIndex] = _mergeIncomingWithExisting(message, messages[existingIndex]);
          print('📨 Updated existing message in observable list');
        }
      } else {
        print(
          '⚠️ Message does not match current chat room (${message.chatRoomId} vs ${currentChatRoomId.value})',
        );
        print('⚠️ Current messages count: ${messages.length}');
      }
      // Update chat rooms list
      _updateChatRoomLastMessage(message);
    });

    // Listen to unread count updates from WebSocket
    _webSocketService.unreadCountStream.listen((unreadCount) {
      print('🔢 Received unread count update: $unreadCount');
      // Update total unread count
      this.unreadCount.value = unreadCount;
    });

    _typingSubscription = _webSocketService.typingStream.listen((data) {
      final chatRoomId = data['chatRoomId'];
      final userId = data['userId'];
      final isTyping = data['isTyping'] ?? false;

      if (currentChatRoomId.value == chatRoomId) {
        typingUsers[userId] = isTyping;
        if (!isTyping) {
          typingUsers.remove(userId);
        }
      }
    });

    _readSubscription = _webSocketService.readStream.listen((data) {
      // Handle read receipts
      print('📖 Messages read: $data');
    });

    _chatRoomSubscription = _webSocketService.chatRoomStream.listen((data) {
      // Debounce to avoid frequent full-list reloads that cause UI lag.
      _chatRoomsRefreshDebounce?.cancel();
      _chatRoomsRefreshDebounce = Timer(const Duration(milliseconds: 450), () {
        if (!isLoading.value) {
          loadChatRooms();
        }
      });
    });

    _unreadCountSubscription = _webSocketService.unreadCountStream.listen((count) {
      unreadCount.value = count;
    });

    _errorSubscription = _webSocketService.errorStream.listen((error) {
      controllerToast(
        'Connection Error',
        error,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    });

    // Listen to connection status changes and update the observable
    _connectionStatusSubscription = _webSocketService.connectionStatusStream.listen((connected) {
      print('🔄 ChatController received connection status update: $connected');
      isConnected.value = connected;
    });
  }

  /// Dispose all subscriptions
  void _disposeSubscriptions() {
    _messageSubscription?.cancel();
    _typingSubscription?.cancel();
    _readSubscription?.cancel();
    _chatRoomSubscription?.cancel();
    _unreadCountSubscription?.cancel();
    _errorSubscription?.cancel();
    _connectionStatusSubscription?.cancel();
    _chatRoomsRefreshDebounce?.cancel();
  }

  /// Load all chat rooms for the current user
  Future<void> loadChatRooms({bool reset = true}) async {
    try {
      if (reset) {
        isLoading.value = true;
        _chatRoomsOffset = 0;
        hasMoreChatRooms.value = true;
      }
      final userId = currentUserId.value;
      if (userId.isEmpty) {
        final storedUserId = await SharedPrefs.getUserId();
        if (storedUserId != null) {
          currentUserId.value = storedUserId;
        } else {
          print('❌ No user ID available');
          return;
        }
      }

      final rooms = await _chatApiService.getChatRooms(
        limit: _pageSize,
        offset: _chatRoomsOffset,
      );

      if (reset) {
        chatRooms.assignAll(rooms);
      } else {
        final existingIds = chatRooms.map((e) => e.id).toSet();
        final newItems = rooms.where((e) => !existingIds.contains(e.id)).toList();
        chatRooms.addAll(newItems);
      }

      _chatRoomsOffset = chatRooms.length;
      hasMoreChatRooms.value = rooms.length >= _pageSize;
      _sortChatRoomsByRecency();

      // Calculate total unread count
      _calculateUnreadCount();
    } catch (e) {
      print('❌ Error loading chat rooms: $e');
      controllerToast(
        'Error',
        'Failed to load chat rooms',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      if (reset) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreChatRooms() async {
    if (isLoading.value || isLoadingMoreChatRooms.value || !hasMoreChatRooms.value) return;
    try {
      isLoadingMoreChatRooms.value = true;
      await loadChatRooms(reset: false);
    } finally {
      isLoadingMoreChatRooms.value = false;
    }
  }

  /// Load messages for a specific chat room
  Future<void> loadMessages(String chatRoomId, {bool reset = true}) async {
    try {
      print('📨 ChatController.loadMessages called for chatRoomId: $chatRoomId');
      if (reset) {
        isLoadingMessages.value = true;
        _messagesOffset = 0;
        hasMoreMessages.value = true;
        currentChatRoomId.value = chatRoomId;
      }

      // Join the chat room via WebSocket
      print('🚪 Joining chat room via WebSocket...');
      _webSocketService.joinChatRoom(chatRoomId);

      // Load messages from API (already sorted by backend - newest first)
      print('📡 Fetching messages from API for chatRoomId: $chatRoomId');
      final messageList = await _chatApiService.getMessages(
        chatRoomId,
        limit: _pageSize,
        offset: _messagesOffset,
      );
      print('📨 API returned ${messageList.length} messages');

      if (reset) {
        messages.assignAll(messageList);
      } else {
        final existingIds = messages.map((e) => e.id).toSet();
        final olderItems = messageList.where((e) => !existingIds.contains(e.id)).toList();
        messages.addAll(olderItems);
      }
      _messagesOffset = messages.length;
      hasMoreMessages.value = messageList.length >= _pageSize;
      print('💾 ChatController now has ${messages.length} messages');

      if (reset) {
        // Mark messages as read on first load
        print('👁️ Marking messages as read...');
        await _chatApiService.markMessagesAsRead(chatRoomId);
        _webSocketService.markMessagesAsRead(chatRoomId);
        markChatRoomAsRead(chatRoomId);
      }
      print('✅ loadMessages completed successfully');
    } catch (e) {
      print('❌ Error loading messages: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      controllerToast(
        'Error',
        'Failed to load messages',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } finally {
      if (reset) {
        isLoadingMessages.value = false;
      }
    }
  }

  Future<void> loadMoreMessages() async {
    if (currentChatRoomId.value.isEmpty ||
        isLoadingMessages.value ||
        isLoadingMoreMessages.value ||
        !hasMoreMessages.value) {
      return;
    }
    try {
      isLoadingMoreMessages.value = true;
      await loadMessages(currentChatRoomId.value, reset: false);
    } finally {
      isLoadingMoreMessages.value = false;
    }
  }

  /// Send a message
  Future<void> sendMessage({
    required String chatRoomId,
    required String receiverId,
    required MessageType messageType,
    required String messageContent,
    String? mediaUrl,
    String? replyTo,
    MessageMetadata? metadata,
  }) async {
    try {
      final senderId = currentUserId.value;
      if (senderId.isEmpty) {
        print('❌ No sender ID available');
        controllerToast(
          'Error',
          'Please login to send messages',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        return;
      }

      // Create a temporary message for immediate UI update
      final tempMessage = MessageModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        chatRoomId: chatRoomId,
        senderId: senderId,
        receiverId: receiverId,
        messageType: messageType,
        messageContent: messageContent,
        mediaUrl: mediaUrl,
        isRead: false,
        isDeleted: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        replyTo: replyTo,
        metadata: metadata,
      );

      // Add to messages list immediately at index 0 (top of the list)
      messages.insert(0, tempMessage);

      // Send via API (source of truth + persistence).
      // Backend will emit real-time websocket events after save.
      final result = await _chatApiService.sendMessage(
        chatRoomId: chatRoomId,
        senderId: senderId,
        receiverId: receiverId,
        messageType: messageType,
        messageContent: messageContent,
        mediaUrl: mediaUrl,
        replyTo: replyTo,
        metadata: metadata,
      );

      if (result != null) {
        print('✅ Message sent successfully via API');
        final index = messages.indexWhere((msg) => msg.id == tempMessage.id);
        final String? messageId = result['messageId']?.toString();
        if (index != -1 && messageId != null && messageId.isNotEmpty) {
          messages[index] = tempMessage.copyWith(id: messageId, createdAt: DateTime.now(), updatedAt: DateTime.now());
        }
      } else {
        print('⚠️ Message may not have been saved to database');
        final failedMessage = tempMessage.copyWith(
          messageContent: 'Failed to send: $messageContent',
        );
        final index = messages.indexWhere((msg) => msg.id == tempMessage.id);
        if (index != -1) {
          messages[index] = failedMessage;
        }

        controllerToast(
          'Warning',
          'Message may not have been delivered',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      print('❌ Error sending message: $e');
      controllerToast(
        'Error',
        'Failed to send message. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  MessageModel? _parseMessageFromSendResponse(Map<String, dynamic> result) {
    try {
      final dynamic rawMessage = result['message'] ?? result['data'] ?? result;
      if (rawMessage is Map<String, dynamic>) {
        return MessageModel.fromJson(rawMessage);
      }
    } catch (e) {
      print('❌ Failed to parse sendMessage response into MessageModel: $e');
    }
    return null;
  }

  int _findMatchingTempMessageIndex(MessageModel incomingMessage) {
    final now = DateTime.now();
    return messages.indexWhere((msg) {
      if (msg.id == null || !msg.id!.startsWith('temp_')) return false;
      final sameSender = msg.senderId == incomingMessage.senderId;
      final sameReceiver = msg.receiverId == incomingMessage.receiverId;
      final sameRoom = msg.chatRoomId == incomingMessage.chatRoomId;
      final sameType = msg.messageType == incomingMessage.messageType;
      final sameContent = msg.messageContent.trim() == incomingMessage.messageContent.trim();
      final sameMedia = (msg.mediaUrl ?? '') == (incomingMessage.mediaUrl ?? '');

      final createdAt = msg.createdAt ?? now;
      final withinWindow = now.difference(createdAt).inSeconds <= 30;

      return sameSender && sameReceiver && sameRoom && sameType && sameContent && sameMedia && withinWindow;
    });
  }

  MessageModel _mergeIncomingWithExisting(MessageModel incoming, MessageModel existing) {
    final hasIncomingMedia = (incoming.mediaUrl ?? '').isNotEmpty;
    final hasExistingMedia = (existing.mediaUrl ?? '').isNotEmpty;
    final mergedMediaUrl = hasIncomingMedia ? incoming.mediaUrl : (hasExistingMedia ? existing.mediaUrl : null);

    final mergedMetadata = incoming.metadata ?? existing.metadata;

    final hasIncomingContent = incoming.messageContent.trim().isNotEmpty;
    final mergedContent = hasIncomingContent ? incoming.messageContent : existing.messageContent;

    return incoming.copyWith(
      mediaUrl: mergedMediaUrl,
      metadata: mergedMetadata,
      messageContent: mergedContent,
    );
  }

  /// Get or create chat room
  Future<String?> getOrCreateChatRoom({
    required String buyerId,
    required String sellerId,
    required String shopId,
  }) async {
    try {
      isLoading.value = true;

      final chatRoomId = await _chatApiService.getOrCreateChatRoom(
        buyerId: buyerId,
        sellerId: sellerId,
        shopId: shopId,
      );

      if (chatRoomId != null) {
        // Refresh chat rooms list
        await loadChatRooms();
        return chatRoomId;
      } else {
        print('❌ Failed to get or create chat room');
        return null;
      }
    } catch (e) {
      print('❌ Error getting or creating chat room: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Start typing indicator
  void startTyping(String chatRoomId) {
    _webSocketService.startTyping(chatRoomId);
  }

  /// Stop typing indicator
  void stopTyping(String chatRoomId) {
    _webSocketService.stopTyping(chatRoomId);
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      final success = await _chatApiService.deleteMessage(messageId);
      if (success) {
        // Remove from local list
        messages.removeWhere((msg) => msg.id == messageId);
        controllerToast(
          'Success',
          'Message deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      } else {
        controllerToast(
          'Error',
          'Failed to delete message',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
      }
    } catch (e) {
      print('❌ Error deleting message: $e');
      controllerToast(
        'Error',
        'Failed to delete message',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  /// Leave current chat room
  void leaveChatRoom() {
    if (_isDisposed) return; // Prevent updates after disposal

    if (currentChatRoomId.value.isNotEmpty) {
      _webSocketService.leaveChatRoom(currentChatRoomId.value);
      currentChatRoomId.value = '';
      messages.clear();
      typingUsers.clear();
    }
  }

  /// Update chat room's last message
  void _updateChatRoomLastMessage(MessageModel message) {
    final roomIndex = chatRooms.indexWhere((room) => room.id == message.chatRoomId);
    if (roomIndex != -1) {
      final room = chatRooms[roomIndex];

      // Determine if the message is from the current user or the other user
      final isFromCurrentUser = message.senderId == currentUserId.value;

      // Update unread count - if message is from other user, increment unread count
      UnreadCount updatedUnreadCount = room.unreadCount;
      if (!isFromCurrentUser) {
        final isBuyer = room.buyerId == currentUserId.value;
        if (isBuyer) {
          updatedUnreadCount = UnreadCount(
            buyer: room.unreadCount.buyer + 1,
            seller: room.unreadCount.seller,
          );
        } else {
          updatedUnreadCount = UnreadCount(
            buyer: room.unreadCount.buyer,
            seller: room.unreadCount.seller + 1,
          );
        }
      }

      final updatedRoom = room.copyWith(
        lastMessage: LastMessage(
          content: message.messageContent,
          messageType: message.messageType.value,
          senderId: message.senderId,
          timestamp: message.createdAt ?? DateTime.now(),
        ),
        unreadCount: updatedUnreadCount,
      );
      chatRooms[roomIndex] = updatedRoom;
      _sortChatRoomsByRecency();

      // Recalculate total unread count
      _calculateUnreadCount();
    }
  }

  /// Mark chat room as read (set unread count to 0)
  void markChatRoomAsRead(String chatRoomId) {
    if (_isDisposed) return; // Prevent updates after disposal

    final roomIndex = chatRooms.indexWhere((room) => room.id == chatRoomId);
    if (roomIndex != -1) {
      final room = chatRooms[roomIndex];
      final isBuyer = room.buyerId == currentUserId.value;

      final updatedUnreadCount = isBuyer
          ? UnreadCount(buyer: 0, seller: room.unreadCount.seller)
          : UnreadCount(buyer: room.unreadCount.buyer, seller: 0);

      final updatedRoom = room.copyWith(unreadCount: updatedUnreadCount);
      chatRooms[roomIndex] = updatedRoom;

      // Recalculate total unread count
      _calculateUnreadCount();

      // Notify WebSocket that chat room was opened
      _webSocketService.chatRoomOpened(chatRoomId);
    }
  }

  /// Calculate total unread count
  void _calculateUnreadCount() {
    if (_isDisposed) return; // Prevent updates after disposal

    int total = 0;
    for (final room in chatRooms) {
      final isBuyer = room.buyerId == currentUserId.value;
      total += isBuyer ? room.unreadCount.buyer : room.unreadCount.seller;
    }
    unreadCount.value = total;
  }

  void _sortChatRoomsByRecency() {
    final sorted = [...chatRooms];
    sorted.sort((a, b) {
      final aTime = a.lastMessage?.timestamp ?? a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastMessage?.timestamp ?? b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime); // newest first
    });
    chatRooms.assignAll(sorted);
  }

  /// Get unread count for a specific chat room
  int getUnreadCountForRoom(String chatRoomId) {
    final room = chatRooms.firstWhereOrNull((room) => room.id == chatRoomId);
    if (room != null) {
      final isBuyer = room.buyerId == currentUserId.value;
      return isBuyer ? room.unreadCount.buyer : room.unreadCount.seller;
    }
    return 0;
  }

  /// Reconnect WebSocket
  Future<void> reconnect() async {
    await _webSocketService.reconnect();
    isConnected.value = _webSocketService.isConnected;
  }

  /// Ensure WebSocket is connected and ready for use
  Future<bool> ensureWebSocketReady() async {
    if (_webSocketService.isConnected) {
      return true;
    }

    // Try to initialize if not connected
    final userId = currentUserId.value.isNotEmpty
        ? currentUserId.value
        : await SharedPrefs.getUserId();
    if (userId != null && userId.isNotEmpty) {
      currentUserId.value = userId;
      await _initializeWebSocket();

      // Wait up to 10 seconds for connection
      for (int i = 0; i < 20; i++) {
        await Future.delayed(Duration(milliseconds: 500));
        if (_webSocketService.isConnected) {
          isConnected.value = true;
          return true;
        }
      }
    }

    return false;
  }

  /// Check if user is typing
  bool isUserTyping(String userId) {
    return typingUsers[userId] ?? false;
  }

  /// Get typing users list
  List<String> getTypingUsers() {
    return typingUsers.keys.toList();
  }
}
