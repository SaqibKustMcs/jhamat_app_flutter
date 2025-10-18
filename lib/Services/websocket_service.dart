import 'dart:async';
import 'dart:convert';
import 'package:cloth_shop_flutter/Services/dataService.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../Models/Chat/message_model.dart';
import 'sharedPrefs.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;
  int _retryCount = 0;
  static const int _maxRetries = 3;

  // Stream controllers for different events
  final StreamController<MessageModel> _messageController = StreamController<MessageModel>.broadcast();
  final StreamController<Map<String, dynamic>> _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _readController = StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _chatRoomController = StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<int> _unreadCountController = StreamController<int>.broadcast();
  final StreamController<String> _errorController = StreamController<String>.broadcast();
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();

  // Getters for streams
  Stream<MessageModel> get messageStream => _messageController.stream;
  Stream<Map<String, dynamic>> get typingStream => _typingController.stream;
  Stream<Map<String, dynamic>> get readStream => _readController.stream;
  Stream<Map<String, dynamic>> get chatRoomStream => _chatRoomController.stream;
  Stream<int> get unreadCountStream => _unreadCountController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;

  bool get isConnected => _isConnected;

  /// Helper method to update connection status and notify stream
  void _updateConnectionStatus(bool connected) {
    if (_isConnected != connected) {
      _isConnected = connected;
      print('🔄 Connection status updated: $connected');
      _connectionStatusController.add(connected);
    }
  }

  /// Initialize WebSocket connection
  Future<void> initialize(String userId) async {
    try {
      // Disconnect existing connection if any
      if (_socket != null) {
        await disconnect();
      }

      _currentUserId = userId;

      // Get JWT token
      final token = await SharedPrefs.getToken();
      if (token == null || token.isEmpty) {
        print('❌ No auth token available for WebSocket connection');
        _errorController.add('No authentication token available. Please re-login.');
        return;
      }

      // Check if token is valid
      print('🔍 Checking token validity...');
      final isValid = await isTokenValid();
      if (!isValid) {
        print('❌ Token is invalid or expired. Please re-login.');
        _errorController.add('Authentication token expired. Please re-login.');
        return;
      }
      print('✅ Token is valid');

      // Clean token - remove Bearer prefix if present
      String cleanToken = token;
      if (token.startsWith('Bearer ')) {
        cleanToken = token.substring(7);
      }

      print('🔌 Initializing WebSocket connection for user: $userId');
      print('🔐 Using token: ${cleanToken.substring(0, 20)}...');
      print('🔐 Token length: ${cleanToken.length}');
      print('🔐 Original token length: ${token.length}');
      print('🔐 Token starts with Bearer: ${token.startsWith('Bearer ')}');
      print('🔐 Cleaned token preview: ${cleanToken.length > 50 ? cleanToken.substring(0, 50) + '...' : cleanToken}');

      // Configure socket with proper timeout and connection options
      _socket = IO.io(
        'http://10.220.133.95:3101/chat', 
        IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': cleanToken})
          .enableAutoConnect()
          .setTimeout(15000) // 15 seconds timeout
          .enableReconnection()
          .setReconnectionAttempts(3)
          .setReconnectionDelay(3000) // 3 seconds delay between attempts
          .setReconnectionDelayMax(8000) // Max 8 seconds delay
          .setRandomizationFactor(0.5)
          .build()
      );

      print('🔧 Socket configured with timeout: 15s, reconnection attempts: 3');

      _setupEventListeners();
    } catch (e) {
      print('❌ WebSocket initialization error: $e');
      _errorController.add('Failed to initialize WebSocket connection');
    }
  }

  /// Setup event listeners
  void _setupEventListeners() {
    if (_socket == null) return;

    // Connection events
    _socket!.onConnect((_) {
      print('✅ WebSocket connected successfully - waiting for server confirmation');
      // Don't set _isConnected = true yet, wait for server confirmation
      _retryCount = 0; // Reset retry count on successful connection
      
      // Add a timeout for server confirmation (10 seconds) - increased for JWT processing
      Future.delayed(Duration(seconds: 10), () {
        if (!_isConnected && _socket != null) {
          print('⏰ No server confirmation received within 10 seconds');
          print('🔍 Possible causes: JWT token invalid, server authentication error, or network issues');
          print('🔄 Attempting to get fresh token and retry...');
          
          // Try to get a fresh token and retry connection
          _handleAuthenticationTimeout();
        }
      });
    });

    _socket!.onConnectTimeout((_) {
      print('⏰ WebSocket connection timeout');
      _updateConnectionStatus(false);
      _errorController.add('Connection timeout. Please check your network.');
      
      // Retry on timeout if under limit
      if (_retryCount < _maxRetries) {
        _retryCount++;
        print('🔄 Retrying connection after timeout... (attempt $_retryCount/$_maxRetries)');
        Future.delayed(Duration(seconds: 3), () {
          if (!_isConnected && _currentUserId != null) {
            _socket?.disconnect();
            _socket?.dispose();
            initialize(_currentUserId!);
          }
        });
      }
    });

    _socket!.onDisconnect((reason) {
      print('❌ WebSocket disconnected: $reason');
      _updateConnectionStatus(false);
      
      // If disconnected due to server-side issues (like auth failure), don't retry immediately
      if (reason == 'io server disconnect') {
        print('🔐 Server disconnected client - likely authentication issue');
        _errorController.add('Connection rejected by server. Please check your authentication token.');
        return;
      } else if (reason == 'transport close' || reason == 'transport error') {
        print('🔌 Transport layer disconnect - network issue');
        // Allow retry for transport issues
      } else {
        print('🔌 Unexpected disconnect reason: $reason');
      }
    });

    _socket!.onConnectError((error) {
      print('❌ WebSocket connection error: $error');
      _updateConnectionStatus(false);
      
      String errorMessage = 'Connection failed: $error';
      
      // Check if it's a timeout error
      if (error.toString().contains('timeout') || error.toString().contains('TIMEOUT')) {
        print('⏰ WebSocket connection timeout detected');
        errorMessage = 'Connection timeout. Please check your network connection.';
      }
      // Check if it's a JWT token error
      else if (error.toString().contains('invalid token') || 
               error.toString().contains('JsonWebTokenError') ||
               error.toString().contains('Unauthorized')) {
        print('🔐 JWT Token error detected. Please re-login to get a fresh token.');
        errorMessage = 'Authentication token expired. Please re-login.';
        _errorController.add(errorMessage);
        return; // Don't retry on auth errors
      }
      
      _errorController.add(errorMessage);

      // Auto-reconnect with retry limit - only for non-auth errors
      if (_retryCount < _maxRetries && !errorMessage.contains('expired')) {
        _retryCount++;
        print('🔄 Attempting to reconnect WebSocket... (attempt $_retryCount/$_maxRetries)');
        // Use exponential backoff for retries
        int retryDelay = (2 * _retryCount * 1000).clamp(2000, 10000); // 2s to 10s
        Future.delayed(Duration(milliseconds: retryDelay), () {
          if (!_isConnected && _currentUserId != null) {
            print('🔄 Executing retry attempt $_retryCount/$_maxRetries...');
            _socket?.disconnect();
            _socket?.dispose();
            initialize(_currentUserId!);
          }
        });
      } else {
        print('❌ Max retry attempts reached. WebSocket connection failed.');
        _errorController.add('Max retry attempts reached. Please check your connection.');
      }
    });

    // Chat events
    _socket!.on('new_message', (data) {
      print('📨 New message received: $data');
      print('📨 Message type: ${data.runtimeType}');
      print('📨 Connection status: $_isConnected');
      
      try {
        final message = MessageModel.fromJson(data);
        print('📨 Parsed message successfully: ${message.messageContent}');
        _messageController.add(message);
        print('📨 Message added to stream controller');
      } catch (e) {
        print('❌ Error parsing new message: $e');
        print('❌ Raw data causing error: $data');
      }
    });

    _socket!.on('user_typing', (data) {
      print('⌨️ User typing: $data');
      _typingController.add(data);
    });

    _socket!.on('messages_read', (data) {
      print('👁️ Messages read: $data');
      _readController.add(data);
    });

    _socket!.on('chat_room_update', (data) {
      print('🏠 Chat room update: $data');
      _chatRoomController.add(data);
    });

    _socket!.on('unread_count_update', (data) {
      print('🔢 Unread count update: $data');
      _unreadCountController.add(data['unreadCount'] ?? 0);
    });

    _socket!.on('error', (data) {
      print('❌ WebSocket error: $data');
      _errorController.add(data['message'] ?? 'Unknown error');
    });

    // Authentication error from server
    _socket!.on('auth_error', (data) {
      print('🔐 Server authentication error: $data');
      _updateConnectionStatus(false);
      _errorController.add(data['message'] ?? 'Authentication failed');
    });

    // Connection confirmation
    _socket!.on('connection_confirmed', (data) {
      print('✅ WebSocket connection confirmed by server: $data');
      _updateConnectionStatus(true);
      _retryCount = 0; // Reset retry count on successful authentication
    });

    // Confirmation events
    _socket!.on('joined_chat_room', (data) {
      print('✅ Joined chat room: $data');
      _chatRoomController.add({
        'type': 'joined',
        'chatRoomId': data['chatRoomId'],
        'data': data,
      });
    });

    _socket!.on('left_chat_room', (data) {
      print('👋 Left chat room: $data');
      _chatRoomController.add({
        'type': 'left',
        'chatRoomId': data['chatRoomId'],
        'data': data,
      });
    });

    _socket!.on('message_sent', (data) {
      print('✅ Message sent confirmation: $data');
    });
  }

  /// Join a chat room
  void joinChatRoom(String chatRoomId) {
    print('🚪 Attempting to join chat room: $chatRoomId');
    print('🚪 Socket status: ${_socket != null ? 'Connected' : 'Null'}');
    print('🚪 Connection status: $_isConnected');
    print('🚪 ChatRoomId type: ${chatRoomId.runtimeType}');
    print('🚪 ChatRoomId length: ${chatRoomId.length}');
    print('🚪 Current userId: $_currentUserId');
    
    if (_socket == null) {
      print('❌ Socket is null, cannot join chat room');
      _errorController.add('WebSocket not initialized. Cannot join chat room.');
      return;
    }
    
    if (!_isConnected) {
      print('❌ WebSocket not connected, cannot join chat room');
      _errorController.add('WebSocket not connected. Cannot join chat room.');
      return;
    }
    
    if (_currentUserId == null || _currentUserId!.isEmpty) {
      print('❌ No current user ID, cannot join chat room');
      _errorController.add('User not authenticated. Cannot join chat room.');
      return;
    }

    if (chatRoomId.isEmpty) {
      print('❌ Invalid chat room ID - empty string');
      _errorController.add('Invalid chat room ID');
      return;
    }

    try {
      final joinData = {'chatRoomId': chatRoomId};
      print('🚪 Emitting join_chat_room event with data: $joinData');
      print('🚪 Data type check: ${joinData.runtimeType}');
      print('🚪 Stringified data: ${joinData.toString()}');
      
      _socket!.emit('join_chat_room', joinData);
      print('🚪 Join event emitted successfully');
      
      // Set a timeout to detect if join fails
      Timer(Duration(seconds: 5), () {
        print('⏰ Join timeout - no confirmation received for room: $chatRoomId');
        // Don't show error here as it might be handled elsewhere
      });
      
    } catch (e) {
      print('❌ Error emitting join_chat_room event: $e');
      _errorController.add('Failed to send join request: $e');
    }
  }

  /// Leave a chat room
  void leaveChatRoom(String chatRoomId) {
    if (_socket == null || !_isConnected) {
      print('❌ WebSocket not connected, cannot leave chat room');
      return;
    }

    print('🚪 Leaving chat room: $chatRoomId');
    _socket!.emit('leave_chat_room', {'chatRoomId': chatRoomId});
  }

  /// Send a message
  void sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required MessageType messageType,
    required String messageContent,
    String? mediaUrl,
    String? replyTo,
    MessageMetadata? metadata,
  }) {
    print('📤 Attempting to send message:');
    print('📤 ChatRoomId: $chatRoomId');
    print('📤 SenderId: $senderId');
    print('📤 MessageContent: $messageContent');
    print('📤 Socket status: ${_socket != null ? 'Connected' : 'Null'}');
    print('📤 Connection status: $_isConnected');
    
    if (_socket == null || !_isConnected) {
      print('❌ WebSocket not connected, cannot send message');
      return;
    }

    final messageData = {
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageType': messageType.value,
      'messageContent': messageContent,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      if (replyTo != null) 'replyTo': replyTo,
      if (metadata != null) 'metadata': metadata.toJson(),
    };
    
    print('📤 Sending message via WebSocket with data: $messageData');
    _socket!.emit('send_message', messageData);
  }

  /// Start typing indicator
  void startTyping(String chatRoomId) {
    if (_socket == null || !_isConnected || _currentUserId == null) {
      return;
    }

    _socket!.emit('typing_start', {'chatRoomId': chatRoomId, 'userId': _currentUserId});
  }

  /// Stop typing indicator
  void stopTyping(String chatRoomId) {
    if (_socket == null || !_isConnected || _currentUserId == null) {
      return;
    }

    _socket!.emit('typing_stop', {'chatRoomId': chatRoomId, 'userId': _currentUserId});
  }

  /// Mark messages as read
  void markMessagesAsRead(String chatRoomId) {
    if (_socket == null || !_isConnected) {
      return;
    }

    print('👁️ Marking messages as read via WebSocket');
    _socket!.emit('mark_messages_read', {'chatRoomId': chatRoomId});
  }

  /// Notify that a chat room was opened (for unread count updates)
  void chatRoomOpened(String chatRoomId) {
    if (_socket == null || !_isConnected) {
      return;
    }

    print('🏠 Chat room opened: $chatRoomId');
    _socket!.emit('chat_room_opened', {'chatRoomId': chatRoomId});
  }

  /// Reconnect WebSocket
  Future<void> reconnect() async {
    if (_currentUserId != null) {
      _retryCount = 0; // Reset retry count for manual reconnect
      await disconnect();
      await initialize(_currentUserId!);
    }
  }

  /// Reconnect with fresh token (for when token expires)
  Future<void> reconnectWithFreshToken() async {
    if (_currentUserId != null) {
      print('🔄 Reconnecting with fresh token...');
      _retryCount = 0;
      await disconnect();
      await initialize(_currentUserId!);
    }
  }

  /// Check if token is valid by making a test API call
  Future<bool> isTokenValid() async {
    try {
      final token = await SharedPrefs.getToken();
      if (token == null || token.isEmpty) return false;

      // Make a simple API call to test token validity
      final response = await DataService().genericDioGetCall('/auth/getLoggedInUsers');
      return response != null && response.statusCode != null && response.statusCode! <= 201;
    } catch (e) {
      print('❌ Token validation failed: $e');
      return false;
    }
  }

  /// Handle authentication timeout by trying to refresh token and reconnect
  Future<void> _handleAuthenticationTimeout() async {
    try {
      print('🔄 Handling authentication timeout...');
      
      // Disconnect current socket
      await disconnect();
      
      // Check if token is valid
      final isValid = await isTokenValid();
      if (!isValid) {
        print('❌ Token is invalid, reporting authentication error');
        _errorController.add('Authentication token is invalid or expired. Please log in again.');
        return;
      }
      
      // Try reconnecting with retry limit
      if (_retryCount < _maxRetries && _currentUserId != null) {
        _retryCount++;
        print('🔄 Retrying WebSocket connection after auth timeout... (attempt $_retryCount/$_maxRetries)');
        
        // Wait a bit before retrying
        await Future.delayed(Duration(seconds: 2));
        await initialize(_currentUserId!);
      } else {
        print('❌ Max retry attempts reached after authentication timeout');
        _errorController.add('Server authentication timeout. Unable to establish secure connection.');
      }
    } catch (e) {
      print('❌ Error handling authentication timeout: $e');
      _errorController.add('Authentication error. Please try logging in again.');
    }
  }

  /// Disconnect WebSocket
  Future<void> disconnect() async {
    if (_socket != null) {
      print('🔌 Disconnecting WebSocket');
      _updateConnectionStatus(false);
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
  }

  /// Dispose all resources
  void dispose() {
    disconnect();
    _messageController.close();
    _typingController.close();
    _readController.close();
    _chatRoomController.close();
    _unreadCountController.close();
    _errorController.close();
    _connectionStatusController.close();
  }
}
