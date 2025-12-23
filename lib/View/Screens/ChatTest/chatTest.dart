import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Chat/chat_controller.dart';
import '../../../Controllers/Auth/auth_controller.dart';

class ChatTestScreen extends StatefulWidget {
  const ChatTestScreen({super.key});

  @override
  State<ChatTestScreen> createState() => _ChatTestScreenState();
}

class _ChatTestScreenState extends State<ChatTestScreen> {
  final ChatController chatController = Get.find<ChatController>();
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: primaryColor.value,
        title: Text(
          'Chat Test',
          style: TextStyle(
            fontSize: 20,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: background.value,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Status
            Obx(() => Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: chatController.isConnected.value 
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: chatController.isConnected.value 
                      ? Colors.green 
                      : Colors.red,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    chatController.isConnected.value 
                        ? Icons.wifi 
                        : Icons.wifi_off,
                    color: chatController.isConnected.value 
                        ? Colors.green 
                        : Colors.red,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WebSocket Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: "Nunito Sans",
                            fontWeight: FontWeight.w600,
                            color: darkGrey.value,
                          ),
                        ),
                        Text(
                          chatController.isConnected.value 
                              ? 'Connected' 
                              : 'Disconnected',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: "Nunito Sans",
                            color: chatController.isConnected.value 
                                ? Colors.green 
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!chatController.isConnected.value)
                    ElevatedButton(
                      onPressed: () => chatController.reconnect(),
                      child: Text('Reconnect'),
                    ),
                ],
              ),
            )),
            
            SizedBox(height: 20),
            
            // User Info
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current User',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  SizedBox(height: 8),
                  Obx(() => Text(
                    'ID: ${chatController.currentUserId.value}',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      color: grey2.value,
                    ),
                  )),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Chat Rooms Count
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGrey.value,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chat Statistics',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Nunito Sans",
                      fontWeight: FontWeight.w600,
                      color: darkGrey.value,
                    ),
                  ),
                  SizedBox(height: 8),
                  Obx(() => Column(
                    children: [
                      Text(
                        'Chat Rooms: ${chatController.chatRooms.length}',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: "Nunito Sans",
                          color: grey2.value,
                        ),
                      ),
                      Text(
                        'Unread Messages: ${chatController.unreadCount.value}',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: "Nunito Sans",
                          color: grey2.value,
                        ),
                      ),
                    ],
                  )),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Test Buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => chatController.loadChatRooms(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor.value,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Load Chat Rooms',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 12),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => chatController.reconnect(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColorDull.value,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Reconnect WebSocket',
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
            
            Spacer(),
            
            // Back Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: primaryColor.value),
                ),
                child: Text(
                  'Back to App',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w600,
                    color: primaryColor.value,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
