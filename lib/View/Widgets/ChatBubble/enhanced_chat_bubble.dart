import 'package:flutter/material.dart';
import 'custom_chat_bubble_painter.dart';

class EnhancedChatBubble extends StatelessWidget {
  final String message;
  final bool isFromMe;
  final Color? backgroundColor;
  final Color? textColor;
  final double maxWidth;
  final EdgeInsets? padding;
  final TextStyle? textStyle;
  final Widget? child;
  final double cornerRadius;
  final double tailLength;
  final bool showShadow;

  const EnhancedChatBubble({
    Key? key,
    required this.message,
    required this.isFromMe,
    this.backgroundColor,
    this.textColor,
    this.maxWidth = 280.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.textStyle,
    this.child,
    this.cornerRadius = 18.0,
    this.tailLength = 14.0,
    this.showShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final defaultBgColor = isFromMe 
        ? Theme.of(context).primaryColor 
        : Theme.of(context).cardColor;
    
    final defaultTextColor = isFromMe
        ? Colors.white
        : Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    final bubbleColor = backgroundColor ?? defaultBgColor;
    final messageTextColor = textColor ?? defaultTextColor;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: CustomPaint(
        painter: showShadow 
            ? ModernChatBubblePainter(
                isFromMe: isFromMe,
                bubbleColor: bubbleColor,
                shadowColor: Colors.black.withOpacity(0.1),
                shadowBlur: 8.0,
                shadowOffset: const Offset(0, 2),
                cornerRadius: cornerRadius,
                tailLength: tailLength,
              )
            : ChatBubblePainter(
                isFromMe: isFromMe,
                bubbleColor: bubbleColor,
                cornerRadius: cornerRadius,
                tailLength: tailLength,
              ),
        child: Container(
          padding: padding,
          child: child ?? Text(
            message,
            style: textStyle ?? TextStyle(
              color: messageTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedChatBubble extends StatefulWidget {
  final String message;
  final bool isFromMe;
  final Color? backgroundColor;
  final Color? textColor;
  final double maxWidth;
  final EdgeInsets? padding;
  final TextStyle? textStyle;
  final Widget? child;
  final double cornerRadius;
  final double tailLength;
  final bool showShadow;
  final Duration animationDuration;

  const AnimatedChatBubble({
    Key? key,
    required this.message,
    required this.isFromMe,
    this.backgroundColor,
    this.textColor,
    this.maxWidth = 280.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.textStyle,
    this.child,
    this.cornerRadius = 18.0,
    this.tailLength = 14.0,
    this.showShadow = true,
    this.animationDuration = const Duration(milliseconds: 300),
  }) : super(key: key);

  @override
  State<AnimatedChatBubble> createState() => _AnimatedChatBubbleState();
}

class _AnimatedChatBubbleState extends State<AnimatedChatBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: EnhancedChatBubble(
              message: widget.message,
              isFromMe: widget.isFromMe,
              backgroundColor: widget.backgroundColor,
              textColor: widget.textColor,
              maxWidth: widget.maxWidth,
              padding: widget.padding,
              textStyle: widget.textStyle,
              child: widget.child,
              cornerRadius: widget.cornerRadius,
              tailLength: widget.tailLength,
              showShadow: widget.showShadow,
            ),
          ),
        );
      },
    );
  }
}

class GradientChatBubble extends StatelessWidget {
  final String message;
  final bool isFromMe;
  final List<Color>? gradientColors;
  final Color? textColor;
  final double maxWidth;
  final EdgeInsets? padding;
  final TextStyle? textStyle;
  final Widget? child;
  final double cornerRadius;
  final double tailLength;
  final bool showShadow;

  const GradientChatBubble({
    Key? key,
    required this.message,
    required this.isFromMe,
    this.gradientColors,
    this.textColor,
    this.maxWidth = 280.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.textStyle,
    this.child,
    this.cornerRadius = 18.0,
    this.tailLength = 14.0,
    this.showShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final defaultColors = isFromMe
        ? [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.8)]
        : [Theme.of(context).cardColor, Theme.of(context).cardColor.withOpacity(0.9)];
    
    final colors = gradientColors ?? defaultColors;
    final textColor = this.textColor ?? (isFromMe ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ClipPath(
        clipper: ChatBubbleClipper(
          isFromMe: isFromMe,
          cornerRadius: cornerRadius,
          tailLength: tailLength,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: showShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          padding: padding,
          child: child ?? Text(
            message,
            style: textStyle ?? TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
