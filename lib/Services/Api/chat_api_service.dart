import 'dart:convert';
import 'package:dio/dio.dart';
import '../../Models/Chat/chat_room_model.dart';
import '../../Models/Chat/message_model.dart';
import '../dataService.dart';

class ChatApiService {
  final DataService _dataService = DataService();

  /// Create a new chat room
  Future<Map<String, dynamic>?> createChatRoom({
    required String buyerId,
    required String sellerId,
    required String shopId,
  }) async {
    try {
      print('🏠 Creating chat room for buyer: $buyerId, seller: $sellerId, shop: $shopId');

      final body = {
        'buyerId': buyerId,
        'sellerId': sellerId,
        'shopId': shopId,
      };

      final result = await _dataService.genericDioPostCall('/chat/create', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Chat room created successfully');
        return result.data;
      } else {
        print('⚠️ Chat room creation failed with status: ${result?.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Create Chat Room Exception: $e');
      return null;
    }
  }

  /// Get or create chat room
  Future<String?> getOrCreateChatRoom({
    required String buyerId,
    required String sellerId,
    required String shopId,
  }) async {
    try {
      print('🔍 Getting or creating chat room for buyer: $buyerId, seller: $sellerId, shop: $shopId');

      final body = {
        'buyerId': buyerId,
        'sellerId': sellerId,
        'shopId': shopId,
      };

      final result = await _dataService.genericDioPostCall('/chat/get-or-create', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Chat room retrieved/created successfully');
        return result.data['chatRoomId'];
      } else {
        print('⚠️ Get or create chat room failed with status: ${result?.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Get or Create Chat Room Exception: $e');
      return null;
    }
  }

  /// Get all chat rooms for the authenticated user
  Future<List<ChatRoomModel>> getChatRooms({int limit = 10, int offset = 0}) async {
    try {
      print('📋 Getting chat rooms for authenticated user');

      final result = await _dataService.genericDioGetCall(
        '/chat/list',
        queryParameters: {'limit': limit, 'offset': offset},
      );

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Chat rooms retrieved successfully');
        
        if (result.data is List) {
          return (result.data as List)
              .map((json) => ChatRoomModel.fromJson(json))
              .toList();
        } else {
          print('⚠️ Unexpected response format for chat rooms');
          return [];
        }
      } else {
        print('⚠️ Chat rooms fetch failed with status: ${result?.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Get Chat Rooms Exception: $e');
      return [];
    }
  }

  /// Send a message
  Future<Map<String, dynamic>?> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required MessageType messageType,
    required String messageContent,
    String? mediaUrl,
    String? replyTo,
    MessageMetadata? metadata,
  }) async {
    try {
      print('💬 Sending message to chat room: $chatRoomId');

      final body = {
        'chatRoomId': chatRoomId,
        'senderId': senderId,
        'receiverId': receiverId,
        'messageType': messageType.value,
        'messageContent': messageContent,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
        if (replyTo != null) 'replyTo': replyTo,
        if (metadata != null) 'metadata': metadata.toJson(),
      };

      final result = await _dataService.genericDioPostCall('/chat/message', data: body);

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Message sent successfully');
        return result.data;
      } else {
        print('⚠️ Message send failed with status: ${result?.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Send Message Exception: $e');
      return null;
    }
  }

  /// Get messages in a chat room
  Future<List<MessageModel>> getMessages(
    String chatRoomId, {
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      print('📨 Getting messages for chat room: $chatRoomId');
      print('📡 API URL: /chat/messages/$chatRoomId');

      final result = await _dataService.genericDioGetCall(
        '/chat/messages/$chatRoomId',
        queryParameters: {'limit': limit, 'offset': offset},
      );

      print('📡 API Response status: ${result?.statusCode}');
      print('📡 API Response data type: ${result?.data.runtimeType}');
      print('📡 API Response data: ${result?.data}');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Messages retrieved successfully');
        
        if (result.data is List) {
          final messageList = (result.data as List)
              .map((json) {
                try {
                  return MessageModel.fromJson(json);
                } catch (e) {
                  print('❌ Error parsing message JSON: $e');
                  print('❌ Message JSON: $json');
                  return null;
                }
              })
              .where((message) => message != null)
              .cast<MessageModel>()
              .toList();
          
          print('📨 Parsed ${messageList.length} messages successfully');
          return messageList;
        } else {
          print('⚠️ Unexpected response format for messages - not a List');
          print('⚠️ Response data: ${result.data}');
          return [];
        }
      } else {
        print('⚠️ Messages fetch failed with status: ${result?.statusCode}');
        print('⚠️ Response: ${result?.data}');
        return [];
      }
    } catch (e) {
      print('❌ Get Messages Exception: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  /// Mark messages as read
  Future<bool> markMessagesAsRead(String chatRoomId) async {
    try {
      print('👁️ Marking messages as read for chat room: $chatRoomId');

      final result = await _dataService.genericDioPostCall('/chat/messages/$chatRoomId/read', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Messages marked as read successfully');
        return true;
      } else {
        print('⚠️ Mark messages as read failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Mark Messages as Read Exception: $e');
      return false;
    }
  }

  /// Delete a message
  Future<bool> deleteMessage(String messageId) async {
    try {
      print('🗑️ Deleting message: $messageId');

      final result = await _dataService.genericDioPostCall('/chat/message/$messageId/delete', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Message deleted successfully');
        return true;
      } else {
        print('⚠️ Message deletion failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Delete Message Exception: $e');
      return false;
    }
  }

  /// Get unread message count for the authenticated user
  Future<int> getUnreadCount() async {
    try {
      print('🔢 Getting unread count for authenticated user');

      final result = await _dataService.genericDioGetCall('/chat/unread-count');

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Unread count retrieved successfully');
        return result.data['unreadCount'] ?? 0;
      } else {
        print('⚠️ Unread count fetch failed with status: ${result?.statusCode}');
        return 0;
      }
    } catch (e) {
      print('❌ Get Unread Count Exception: $e');
      return 0;
    }
  }

  /// Deactivate a chat room
  Future<bool> deactivateChatRoom(String chatRoomId) async {
    try {
      print('🔒 Deactivating chat room: $chatRoomId');

      final result = await _dataService.genericDioPostCall('/chat/room/$chatRoomId/deactivate', data: {});

      if (result != null && result.statusCode != null && result.statusCode! <= 201) {
        print('✅ Chat room deactivated successfully');
        return true;
      } else {
        print('⚠️ Chat room deactivation failed with status: ${result?.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Deactivate Chat Room Exception: $e');
      return false;
    }
  }
}
