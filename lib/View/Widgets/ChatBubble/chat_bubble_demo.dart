import 'package:flutter/material.dart';
import 'enhanced_chat_bubble.dart';

/// Demo widget showcasing different chat bubble styles
class ChatBubbleDemo extends StatelessWidget {
  const ChatBubbleDemo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enhanced Chat Bubbles'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enhanced Chat Bubbles with Custom Painter',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 24),
            
            // Basic Enhanced Chat Bubbles
            _buildSectionTitle('Basic Enhanced Bubbles'),
            SizedBox(height: 16),
            
            // Sent message (right side)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                EnhancedChatBubble(
                  message: "Hey! How are you doing today? This is a longer message to test the bubble design.",
                  isFromMe: true,
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 16),
            
            // Received message (left side)
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
                SizedBox(width: 8),
                EnhancedChatBubble(
                  message: "I'm doing great! Thanks for asking. The new chat bubbles look amazing!",
                  isFromMe: false,
                  backgroundColor: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 32),
            
            // Animated Chat Bubbles
            _buildSectionTitle('Animated Chat Bubbles'),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedChatBubble(
                  message: "This one animates in! ✨",
                  isFromMe: true,
                  backgroundColor: Colors.purple,
                  textColor: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
                SizedBox(width: 8),
                AnimatedChatBubble(
                  message: "So smooth and elegant! 🎉",
                  isFromMe: false,
                  backgroundColor: Colors.green.shade50,
                ),
              ],
            ),
            SizedBox(height: 32),
            
            // Gradient Chat Bubbles
            _buildSectionTitle('Gradient Chat Bubbles'),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GradientChatBubble(
                  message: "Gradient bubbles for premium feel! 🌈",
                  isFromMe: true,
                  gradientColors: [
                    Colors.pink.shade400,
                    Colors.purple.shade600,
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
                SizedBox(width: 8),
                GradientChatBubble(
                  message: "Beautiful gradients on both sides! ✨",
                  isFromMe: false,
                  gradientColors: [
                    Colors.blue.shade50,
                    Colors.indigo.shade100,
                  ],
                ),
              ],
            ),
            SizedBox(height: 32),
            
            // Different corner radius and tail length
            _buildSectionTitle('Custom Styling Options'),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                EnhancedChatBubble(
                  message: "Custom corner radius and tail!",
                  isFromMe: true,
                  backgroundColor: Colors.orange,
                  textColor: Colors.white,
                  cornerRadius: 25.0,
                  tailLength: 18.0,
                ),
              ],
            ),
            SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade300,
                  ),
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
                SizedBox(width: 8),
                EnhancedChatBubble(
                  message: "No shadow version",
                  isFromMe: false,
                  backgroundColor: Colors.grey.shade100,
                  showShadow: false,
                ),
              ],
            ),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade700,
      ),
    );
  }
}
