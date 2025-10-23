import 'package:flutter/material.dart';

class ChatBubblePainter extends CustomPainter {
  final bool isFromMe;
  final Color bubbleColor;
  final double cornerRadius;
  final double tailLength;

  ChatBubblePainter({
    required this.isFromMe,
    required this.bubbleColor,
    this.cornerRadius = 16.0,
    this.tailLength = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = bubbleColor
      ..style = PaintingStyle.fill;

    final path = Path();

    if (isFromMe) {
      // Right side bubble (sent by me)
      _drawRightBubble(path, size);
    } else {
      // Left side bubble (received)
      _drawLeftBubble(path, size);
    }

    canvas.drawPath(path, paint);
  }

  void _drawRightBubble(Path path, Size size) {
    final width = size.width;
    final height = size.height;

    // Start from top-left corner (rounded)
    path.moveTo(cornerRadius, 0);

    // Top edge - straight line across top
    path.lineTo(width - cornerRadius, 0);

    // Top-right corner (rounded)
    path.quadraticBezierTo(width, 0, width, cornerRadius);

    // Right edge - straight line down to where tail begins
    path.lineTo(width, height - cornerRadius - tailLength);

    // Start the tail (pointing to bottom-right)
    // First part of the tail going down-right
    path.lineTo(width - tailLength * 0.5, height - tailLength);
    path.lineTo(width - tailLength, height);

    // Continue along bottom edge (left of tail)
    path.lineTo(cornerRadius, height);

    // Bottom-left corner (rounded)
    path.quadraticBezierTo(0, height, 0, height - cornerRadius);

    // Left edge
    path.lineTo(0, cornerRadius);

    // Top-left corner (rounded)
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    path.close();
  }

  void _drawLeftBubble(Path path, Size size) {
    final width = size.width;
    final height = size.height;

    // Start from top-left corner (where tail begins)
    path.moveTo(tailLength, 0);

    // Top edge with rounded corners
    path.lineTo(width - cornerRadius * 2, 0);
    path.quadraticBezierTo(width, 0, width, cornerRadius);

    // Right edge
    path.lineTo(width, height - cornerRadius);
    path.quadraticBezierTo(width, height, width - cornerRadius, height);

    // Bottom edge with rounded corner
    path.lineTo(tailLength + cornerRadius, height);
    path.quadraticBezierTo(tailLength, height, tailLength, height - cornerRadius);

    // Create the tail (pointing left)
    path.lineTo(tailLength, height - tailLength);
    path.lineTo(tailLength * 0.3, height - tailLength * 0.7);
    path.quadraticBezierTo(0, height - tailLength, 0, height - tailLength - cornerRadius);

    // Left edge
    path.lineTo(0, cornerRadius);
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    path.close();
  }

  @override
  bool shouldRepaint(ChatBubblePainter oldDelegate) {
    return oldDelegate.isFromMe != isFromMe ||
        oldDelegate.bubbleColor != bubbleColor ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.tailLength != tailLength;
  }
}

// Enhanced Chat Bubble with Modern Gradient and Shadow
class ModernChatBubblePainter extends CustomPainter {
  final bool isFromMe;
  final Color bubbleColor;
  final Color? shadowColor;
  final double cornerRadius;
  final double tailLength;
  final double shadowBlur;
  final Offset shadowOffset;

  ModernChatBubblePainter({
    required this.isFromMe,
    required this.bubbleColor,
    this.shadowColor,
    this.cornerRadius = 18.0,
    this.tailLength = 14.0,
    this.shadowBlur = 8.0,
    this.shadowOffset = const Offset(0, 2),
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw shadow first
    if (shadowColor != null) {
      final shadowPaint = Paint()
        ..color = shadowColor!
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur);

      final shadowPath = _createBubblePath(size, shadowOffset);
      canvas.drawPath(shadowPath, shadowPaint);
    }

    // Draw the main bubble
    final paint = Paint()
      ..color = bubbleColor
      ..style = PaintingStyle.fill;

    final path = _createBubblePath(size, Offset.zero);
    canvas.drawPath(path, paint);

    // Add subtle border
    final borderPaint = Paint()
      ..color = bubbleColor.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawPath(path, borderPaint);
  }

  Path _createBubblePath(Size size, Offset offset) {
    final path = Path();
    final width = size.width;
    final height = size.height;

    if (isFromMe) {
      _drawRightBubbleWithOffset(path, size, offset);
    } else {
      _drawLeftBubbleWithOffset(path, size, offset);
    }

    return path;
  }

  void _drawRightBubbleWithOffset(Path path, Size size, Offset offset) {
    final width = size.width;
    final height = size.height;
    final dx = offset.dx;
    final dy = offset.dy;

    // Start from top-left corner (rounded)
    path.moveTo(cornerRadius + dx, dy);

    // Top edge - straight line across top
    path.lineTo(width - cornerRadius + dx, dy);

    // Top-right corner (rounded)
    path.quadraticBezierTo(width + dx, dy, width + dx, cornerRadius + dy);

    // Right edge - straight line down to where tail begins
    path.lineTo(width + dx, height - cornerRadius - tailLength + dy);

    // Start the tail (pointing to bottom-right)
    // First part of the tail going down-right
    path.lineTo(width - tailLength * 0.5 + dx, height - tailLength + dy);
    path.lineTo(width - tailLength + dx, height + dy);

    // Continue along bottom edge (left of tail)
    path.lineTo(cornerRadius + dx, height + dy);

    // Bottom-left corner (rounded)
    path.quadraticBezierTo(dx, height + dy, dx, height - cornerRadius + dy);

    // Left edge
    path.lineTo(dx, cornerRadius + dy);

    // Top-left corner (rounded)
    path.quadraticBezierTo(dx, dy, cornerRadius + dx, dy);

    path.close();
  }

  void _drawLeftBubbleWithOffset(Path path, Size size, Offset offset) {
    final width = size.width;
    final height = size.height;
    final dx = offset.dx;
    final dy = offset.dy;

    // Start from top-left corner (where tail begins)
    path.moveTo(tailLength + dx, dy);

    // Top edge with rounded corners
    path.lineTo(width - cornerRadius * 2 + dx, dy);
    path.quadraticBezierTo(width + dx, dy, width + dx, cornerRadius + dy);

    // Right edge
    path.lineTo(width + dx, height - cornerRadius + dy);
    path.quadraticBezierTo(width + dx, height + dy, width - cornerRadius + dx, height + dy);

    // Bottom edge with rounded corner
    path.lineTo(tailLength + cornerRadius + dx, height + dy);
    path.quadraticBezierTo(
      tailLength + dx, 
      height + dy, 
      tailLength + dx, 
      height - cornerRadius + dy
    );

    // Create the tail (pointing left) - more refined
    path.lineTo(tailLength + dx, height - tailLength + dy);
    path.lineTo(tailLength * 0.7 + dx, height - tailLength * 0.6 + dy);
    path.lineTo(tailLength * 0.4 + dx, height - tailLength * 0.3 + dy);
    path.quadraticBezierTo(
      dx, 
      height - tailLength + dy, 
      dx, 
      height - tailLength - cornerRadius + dy
    );

    // Left edge
    path.lineTo(dx, cornerRadius + dy);
    path.quadraticBezierTo(dx, dy, cornerRadius + dx, dy);

    path.close();
  }

  @override
  bool shouldRepaint(ModernChatBubblePainter oldDelegate) {
    return oldDelegate.isFromMe != isFromMe ||
        oldDelegate.bubbleColor != bubbleColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.tailLength != tailLength ||
        oldDelegate.shadowBlur != shadowBlur ||
        oldDelegate.shadowOffset != shadowOffset;
  }
}

// Custom Clipper for even more advanced shapes
class ChatBubbleClipper extends CustomClipper<Path> {
  final bool isFromMe;
  final double cornerRadius;
  final double tailLength;

  ChatBubbleClipper({
    required this.isFromMe,
    this.cornerRadius = 18.0,
    this.tailLength = 14.0,
  });

  @override
  Path getClip(Size size) {
    final path = Path();

    if (isFromMe) {
      _drawRightBubble(path, size);
    } else {
      _drawLeftBubble(path, size);
    }

    return path;
  }

  void _drawRightBubble(Path path, Size size) {
    final width = size.width;
    final height = size.height;

    // Start from top-left corner (rounded)
    path.moveTo(cornerRadius, 0);

    // Top edge - straight line across top
    path.lineTo(width - cornerRadius, 0);

    // Top-right corner (rounded)
    path.quadraticBezierTo(width, 0, width, cornerRadius);

    // Right edge - straight line down to where tail begins
    path.lineTo(width, height - cornerRadius - tailLength);

    // Start the tail (pointing to bottom-right)
    // First part of the tail going down-right
    path.lineTo(width - tailLength * 0.5, height - tailLength);
    path.lineTo(width - tailLength, height);

    // Continue along bottom edge (left of tail)
    path.lineTo(cornerRadius, height);

    // Bottom-left corner (rounded)
    path.quadraticBezierTo(0, height, 0, height - cornerRadius);

    // Left edge
    path.lineTo(0, cornerRadius);

    // Top-left corner (rounded)
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    path.close();
  }

  void _drawLeftBubble(Path path, Size size) {
    final width = size.width;
    final height = size.height;

    // Start from top-left corner (where tail begins)
    path.moveTo(tailLength, 0);

    // Top edge with rounded corners
    path.lineTo(width - cornerRadius * 2, 0);
    path.quadraticBezierTo(width, 0, width, cornerRadius);

    // Right edge
    path.lineTo(width, height - cornerRadius);
    path.quadraticBezierTo(width, height, width - cornerRadius, height);

    // Bottom edge with rounded corner
    path.lineTo(tailLength + cornerRadius, height);
    path.quadraticBezierTo(tailLength, height, tailLength, height - cornerRadius);

    // Create the tail (pointing left) - smoother curve
    path.lineTo(tailLength, height - tailLength);
    path.lineTo(tailLength * 0.7, height - tailLength * 0.6);
    path.lineTo(tailLength * 0.4, height - tailLength * 0.3);
    path.quadraticBezierTo(0, height - tailLength, 0, height - tailLength - cornerRadius);

    // Left edge
    path.lineTo(0, cornerRadius);
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    path.close();
  }

  @override
  bool shouldReclip(ChatBubbleClipper oldClipper) {
    return oldClipper.isFromMe != isFromMe ||
        oldClipper.cornerRadius != cornerRadius ||
        oldClipper.tailLength != tailLength;
  }
}
