import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../Constants/colors.dart';
import '../../Widgets/voiceMessage/src/voice_message.dart';
import '../../../Services/websocket_service.dart';
import '../../../Models/Chat/message_model.dart';
import '../../../Services/sharedPrefs.dart';
import '../../../Controllers/Chat/chat_controller.dart';

class ChatRoom extends StatefulWidget {
  final String? chatRoomId;
  final String? receiverId;
  final String? receiverName;
  final String? receiverImage;
  
  ChatRoom({
    super.key, 
    this.chatRoomId, 
    this.receiverId, 
    this.receiverName,
    this.receiverImage,
  });

  @override
  State<ChatRoom> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<ChatRoom> {
  late final ChatController _chatController;
  late final WebSocketService _webSocketService;
  StreamSubscription<List<MessageModel>>? _messagesSubscription;
  StreamSubscription<String>? _errorSubscription;
  String? _currentUserId;
  String? _currentChatRoomId;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List messagesList = [
    // {
    //   "isSelf": true,
    //   "senderId": "123456",
    //   "myId": "123456",
    //   "rId": "1234567",
    //   "msgType": "text",
    //   "image": "",
    //   "text": "Yes waiting for requirements",
    //   "time": "Just Now",
    //   "voice": "",
    //   "rImage": "assets/images/chat1.png"
    // },
    //
    // {
    //   "isSelf": false,
    //   "senderId": "1234567",
    //   "myId": "123456",
    //   "rId": "1234567",
    //   "msgType": "text",
    //   "image": "",
    //   "text": "Message content goes here",
    //   "time": "Yesterday",
    //   "voice": "",
    //   "rImage": "assets/images/chat1.png"
    // },
    {
      "isSelf": true,
      "senderId": "123456",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "text",
      "image": "",
      "text": "Yes waiting for requirements",
      "time": "Just Now",
      "voice": "",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliverAndRead",
    },
    {
      "isSelf": false,
      "senderId": "1234567",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "voice",
      "image": "",
      "voice": "voice",
      "text": "",
      "time": "Yesterday",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliver",
    },
    {
      "isSelf": true,
      "senderId": "123456",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "voice",
      "image": "",
      "voice": "voice",
      "text": "",
      "time": "16 Aug, 2023, 09:32 PM",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliver",
    },
    {
      "isSelf": true,
      "senderId": "123456",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "text",
      "image": "",
      "text": "How are you? svh hdh havbhjb vhbjhb rhhj hdfavbjh dhfvbvjh skj jdv",
      "time": "15 Aug, 2023, 09:32 PM",
      "voice": "",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliver",
    },
    {
      "isSelf": false,
      "senderId": "1234567",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "image",
      "image": "assets/images/msgimage.png",
      "text": "",
      "voice": "",
      "time": "12 Aug, 2023, 09:32 PM",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliver",
    },
    {
      "isSelf": false,
      "senderId": "1234567",
      "myId": "123456",
      "rId": "1234567",
      "msgType": "text",
      "image": "",
      "text": "Message content goes here",
      "time": "11 Aug, 2023, 09:32 PM",
      "voice": "",
      "rImage": "assets/images/chat1.png",
      "deliver": "deliver",
    },
  ];

  @override
  void initState() {
    super.initState();
    // Get the global ChatController instance
    _chatController = Get.find<ChatController>();
    // Get the WebSocketService from the ChatController
    _webSocketService = _chatController.webSocketService;
    _initializeChat();
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _errorSubscription?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    // Don't leave chat room via WebSocket here since ChatController manages it
    // The ChatController will handle leaving when appropriate
    super.dispose();
  }

  Future<void> _initializeChat() async {
    try {
      // Get current user ID
      _currentUserId = await SharedPrefs.getUserId();
      _currentChatRoomId = widget.chatRoomId ?? 'default_chat_room';
      
      print('🚀 Initializing chat for room: $_currentChatRoomId');
      print('🚀 Current user ID: $_currentUserId');
      
      // Ensure WebSocket is connected via ChatController
      print('🔧 Ensuring WebSocket is ready...');
      _showSnackbar('Connecting to chat service...', isError: false);
      
      final isReady = await _chatController.ensureWebSocketReady();
      if (!isReady) {
        _showSnackbar('Failed to connect to chat service', isError: true);
        return;
      }
      
      print('✅ WebSocket ready via ChatController');
      
      if (_currentUserId == null) {
        _showSnackbar('User not logged in. Please login again.', isError: true);
        return;
      }
      
      // Set up message stream listener FIRST before loading messages
      _messagesSubscription = _chatController.messages.listen((List<MessageModel> messages) {
        print('📨 Received messages update from ChatController: ${messages.length} messages');
        
        // Convert ChatController messages to UI format and update
        _updateMessagesFromController(messages);
      });
      
      // Set current chat room in ChatController and join via WebSocket
      if (_currentChatRoomId != null && _currentChatRoomId!.isNotEmpty && _currentUserId != null) {
        print('🚪 Setting current chat room and joining: $_currentChatRoomId');
        
        // Set the current chat room in ChatController first
        _chatController.currentChatRoomId.value = _currentChatRoomId!;
        
        // Load messages and join room via ChatController
        await _chatController.loadMessages(_currentChatRoomId!);
        
        // Trigger immediate UI update after loading (in case stream didn't fire)
        print('🔄 Triggering immediate UI update after loadMessages');
        _updateMessagesFromController(_chatController.messages.value);
        
        // Listen for join confirmation
        _listenForJoinConfirmation();
      } else {
        print('❌ Missing required data for chat room joining');
        _showSnackbar('Missing chat room or user information', isError: true);
      }
      
      // Listen to error stream
      _errorSubscription = _webSocketService.errorStream.listen((error) {
        print('❌ WebSocket error received: $error');
        if (mounted) {
          _showSnackbar(error, isError: true);
        }
      });
      
    } catch (e) {
      print('❌ Error initializing chat: $e');
      _showSnackbar('Error initializing chat: $e', isError: true);
    }
  }

  void _listenForJoinConfirmation() {
    // Listen to chat room stream for join confirmation
    _webSocketService.chatRoomStream.listen((data) {
      print('✅ Chat room event received: $data');
      if (data['type'] == 'joined' && mounted) {
        _showSnackbar('Connected to chat room', isError: false);
      }
    });
  }

  void _showSnackbar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _addMessageToUI(MessageModel message) {
    setState(() {
      final messageData = {
        "isSelf": message.senderId == _currentUserId,
        "senderId": message.senderId,
        "myId": _currentUserId,
        "rId": message.receiverId,
        "msgType": message.messageType.value,
        "image": message.mediaUrl ?? "",
        "text": message.messageContent,
        "voice": message.messageType == MessageType.voice ? "voice" : "",
        "time": message.createdAt?.toString() ?? "Just Now",
        "rImage": widget.receiverImage ?? "assets/images/chat1.png",
        "deliver": "deliver",
      };
      messagesList.add(messageData); // Add to end for newest messages (since ListView is reverse: false)
    });
  }

  void _updateMessagesFromController(List<MessageModel> messages) {
    if (!mounted) return;
    
    print('🔍 _updateMessagesFromController called with ${messages.length} messages');
    print('🔍 Current chat room ID: $_currentChatRoomId');
    print('🔍 Current user ID: $_currentUserId');
    
    setState(() {
      // Clear existing messages and rebuild from ChatController
      messagesList.clear();
      
      // Filter messages for current room first
      final roomMessages = messages.where((message) {
        print('🔍 Checking message chatRoomId: ${message.chatRoomId} vs current: $_currentChatRoomId');
        return message.chatRoomId == _currentChatRoomId;
      }).toList();
      
      print('🔍 Filtered ${roomMessages.length} messages for current room');
      
      // Sort messages by creation time (oldest first) since ListView reverse: false
      roomMessages.sort((a, b) {
        final timeA = a.createdAt ?? DateTime.now();
        final timeB = b.createdAt ?? DateTime.now();
        return timeA.compareTo(timeB);
      });
      
      // Convert MessageModel list to UI format in chronological order
      for (final message in roomMessages) {
        print('🔍 Converting message: ${message.messageContent} from ${message.senderId}');
        final messageData = {
          "isSelf": message.senderId == _currentUserId,
          "senderId": message.senderId,
          "myId": _currentUserId,
          "rId": message.receiverId,
          "msgType": message.messageType.value,
          "image": message.mediaUrl ?? "",
          "text": message.messageContent,
          "voice": message.messageType == MessageType.voice ? "voice" : "",
          "time": message.createdAt?.toString() ?? "Just Now",
          "rImage": widget.receiverImage ?? "assets/images/chat1.png",
          "deliver": "deliver",
        };
        messagesList.add(messageData);
      }
      
      print('📱 Updated UI with ${messagesList.length} messages from ChatController (sorted chronologically)');
      
      // Auto-scroll to bottom after updating messages
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients && messagesList.isNotEmpty) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _currentUserId == null || widget.receiverId == null) {
      return;
    }

    final messageContent = _messageController.text.trim();
    final chatRoomId = _currentChatRoomId ?? 'default_chat_room';
    
    print('📤 Sending message via ChatController: $messageContent to room: $chatRoomId');
    
    // Clear the input field first
    _messageController.clear();
    
    // Send via ChatController (which handles both WebSocket and API and UI updates)
    await _chatController.sendMessage(
      chatRoomId: chatRoomId,
      receiverId: widget.receiverId!,
      messageType: MessageType.text,
      messageContent: messageContent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGrey.value,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                          child: Icon(Icons.arrow_back, color: grey3.value),
                        ),
                      ),
                      SizedBox(width: 16),
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        child: Image.asset("assets/images/chat1.png", fit: BoxFit.fill),
                      ),
                      SizedBox(width: 10),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.receiverName ?? "Alan Carrington",
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                          Text(
                            "Online",
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff21BB4C)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {},
                    child: Container(
                      height: 40,
                      width: 40,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Image.asset("assets/images/Calling.png"),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    color: lightGrey.value,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.only(bottom: 80, right: 10, left: 10),
                      reverse: false,
                      itemCount: messagesList.length,
                      itemBuilder: (BuildContext context, int index) {
                        return messageContainer(
                          time: "${messagesList[index]["time"]}",
                          deliver: "${messagesList[index]["deliver"]}",

                          myId: "${messagesList[index]["myId"]}",
                          image: "${messagesList[index]["image"]}",
                          rId: "${messagesList[index]["rId"]}",
                          senderId: "${messagesList[index]["senderId"]}",
                          text: "${messagesList[index]["text"]}",
                          voice: "${messagesList[index]["voice"]}",
                          rImage: "${messagesList[index]["rImage"]}",
                          isSelf: "${messagesList[index]["isSelf"]}",
                          msgType: "${messagesList[index]["msgType"]}",
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    child: Container(
                      height: MediaQuery.of(context).size.height,
                      width: MediaQuery.of(context).size.width,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 70.93,
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(color: lightGrey.value),
                            child: Center(
                              child: sendMessageField(
                                hintText: 'Type message',
                                prefix: Padding(
                                  padding: const EdgeInsets.only(left: 18.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(height: 22, width: 14.67, child: Image.asset("assets/images/sendS.png")),
                                          SizedBox(width: 12),
                                          Container(height: 22, width: 2, color: lightGrey.value),
                                          SizedBox(width: 12),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                sufix: Padding(
                                  padding: const EdgeInsets.only(right: 18.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(height: 22, width: 14.67, child: Image.asset("assets/images/mice.png")),
                                          SizedBox(width: 12),
                                          Container(height: 22, width: 2, color: lightGrey.value),
                                          SizedBox(width: 12),
                                          GestureDetector(
                                            onTap: _sendMessage,
                                            child: Container(height: 22, width: 14.67, child: Image.asset("assets/images/send.png")),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  messageContainer({
    String? myId,
    String? rId,
    String? rImage,
    String? senderId,
    String? text,
    String? voice,
    String? image,
    String? isSelf,
    String? msgType,
    String? time,
    String? deliver,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: isSelf == "true" ? MainAxisAlignment.end : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 38.0, bottom: 20, top: 10),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: Get.width * 0.75, minWidth: Get.width * 0.1),
                child: DecoratedBox(
                  decoration: myId != senderId
                      ? BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            bottomLeft: Radius.circular(0),
                            bottomRight: Radius.circular(15),
                            topRight: Radius.circular(15),
                          ),
                          color: background.value,
                        )
                      : BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(15),
                            bottomLeft: Radius.circular(15),
                            bottomRight: Radius.circular(0),
                            topRight: Radius.circular(15),
                          ),
                          color: msgType == "voice" ? background.value : primaryColor.value,
                        ),
                  child: Column(
                    children: [
                      msgType == "text"
                          ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                "${text}",
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: isSelf == "true" ? background.value : grey3.value),
                              ),
                            )
                          : msgType == "image"
                          ? Container(
                              height: 200,
                              width: 200,
                              decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(12)),
                              child: Image.asset("$image", fit: BoxFit.fill),
                            )
                          : isSelf == true
                          ? Container(
                              child: VoiceMessage(
                                contactPlayIconColor: darkGrey.value,

                                meFgColor: primaryColor.value,
                                radius: 20.0,
                                meBgColor: background.value,
                                noiseCount: 5,
                                mePlayIconColor: darkGrey.value,
                                contactBgColor: darkGrey.value,
                                contactPlayIconBgColor: Colors.white,
                                contactFgColor: background.value,
                                formatDuration: (v) {
                                  print('-----> duration $v');
                                  return '';
                                },
                                showDuration: false,

                                // duration: Duration(seconds: 2),
                                duration: Duration(seconds: 5),

                                played: true,
                                // To show played badge or not.
                                me: true,
                                // Set message side.
                                onPlay: () {}, // Do something when voice played.
                              ),
                            )
                          : VoiceMessage(
                              meBgColor: Colors.red,
                              noiseCount: 5,

                              waveForm: [10],
                              mePlayIconColor: darkGrey.value,
                              contactBgColor: background.value,
                              contactPlayIconBgColor: background.value,
                              contactFgColor: background.value,

                              showDuration: true,
                              // duration: Duration(seconds: 2),
                              duration: Duration(seconds: 6),
                              formatDuration: (v) {
                                print('-----> duration $v');
                                return '';
                              },

                              // mePlayIconColor: primaryColor.value,

                              // contactBgColor: primaryColor.value,
                              // contactPlayIconColor:Colors.red,
                              audioSrc: '',
                              played: true,
                              // To show played badge or not.
                              me: false,
                              // Set message side.
                              onPlay: () {}, // Do something when voice played.
                            ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              bottom: 0,

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: isSelf == "true" ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  isSelf == "true"
                      ? SizedBox(height: 0, width: 0)
                      : Container(
                          height: 32,
                          width: 32,
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Image.asset("assets/images/chat1.png", fit: BoxFit.fill),
                        ),
                  SizedBox(width: 10),

                  Padding(
                    padding: const EdgeInsets.only(right: 0),
                    child: Row(
                      children: [
                        Text(
                          "$time",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                        ),
                        SizedBox(width: 3),

                        if (isSelf == "true")
                          deliver == "deliver"
                              ? Container(height: 8, width: 14.5, child: Image.asset("assets/images/111.png"))
                              : Container(height: 8, width: 14.5, child: Image.asset("assets/images/112.png")),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  sendMessageField({Widget? prefix, Widget? sufix, String? hintText}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: TextFormField(
        controller: _messageController,
        cursorColor: darkGrey.value,
        onFieldSubmitted: (_) => _sendMessage(),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
          hintStyle: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
          hintText: hintText,
          prefixIcon: prefix,
          suffixIcon: sufix,
          filled: true,
          fillColor: background.value,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(32), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(32), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(32), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
