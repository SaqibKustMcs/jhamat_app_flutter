import 'dart:math' as math;
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Controllers/Cart/cart_controller.dart';
import '../../Models/Product/product_model.dart';
import '../../Constants/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Animated Add to Cart Button with flying animation
class AnimatedAddToCartButton extends StatefulWidget {
  final ProductModel product;
  final int? quantity;
  final String? size;
  final String? color;
  final GlobalKey? cartIconKey; // Key to the cart icon for animation target
  final VoidCallback? onAdded;
  final bool isLarge; // Whether to use large button style (for ProductDetail)

  const AnimatedAddToCartButton({
    Key? key,
    required this.product,
    this.quantity = 1,
    this.size,
    this.color,
    this.cartIconKey,
    this.onAdded,
    this.isLarge = false,
  }) : super(key: key);

  @override
  State<AnimatedAddToCartButton> createState() => _AnimatedAddToCartButtonState();
}

class _AnimatedAddToCartButtonState extends State<AnimatedAddToCartButton>
    with SingleTickerProviderStateMixin {
  final CartController cartController = Get.find<CartController>();
  late AnimationController _animationController;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleAddToCart() async {
    if (_isAdding) return;

    setState(() {
      _isAdding = true;
    });

    try {
      // Trigger button animation
      _animationController.forward().then((_) {
        _animationController.reverse();
      });

      // Add to cart
      final success = await cartController.addToCart(
        widget.product,
        quantity: widget.quantity ?? 1,
        size: widget.size,
        color: widget.color,
      );

      if (success) {
        // Show flying animation (wrap in try-catch to prevent errors from blocking)
        try {
          _showFlyingAnimation();
        } catch (e) {
          print('⚠️ Flying animation error: $e');
          // Continue even if animation fails
        }

        // Show success snackbar
        controllerToast(
          'Added to Cart',
          '${widget.product.name} added to cart',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: greenCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
          icon: Icon(Icons.check_circle, color: btnTxtColor.value),
        );

        // Callback
        widget.onAdded?.call();
      } else {
        // Show error if add to cart failed
        controllerToast(
          'Error',
          'Failed to add item to cart',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: redCardColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      print('❌ Add to cart error: $e');
      controllerToast(
        'Error',
        'An error occurred while adding to cart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: redCardColor.value,
        colorText: btnTxtColor.value,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
    } finally {
      setState(() {
        _isAdding = false;
      });
    }
  }

  void _showFlyingAnimation() {
    // Check if context is still mounted
    if (!mounted) return;

    // Get the button's position
    final RenderBox? buttonBox = context.findRenderObject() as RenderBox?;
    if (buttonBox == null) {
      print('⚠️ Button RenderBox is null');
      return;
    }

    final buttonPosition = buttonBox.localToGlobal(Offset.zero);
    final buttonSize = buttonBox.size;

    // Try to get cart icon position, otherwise use top right
    Offset targetPosition;
    if (widget.cartIconKey?.currentContext != null) {
      final RenderBox? cartBox = widget.cartIconKey!.currentContext!.findRenderObject() as RenderBox?;
      if (cartBox != null) {
        final cartPosition = cartBox.localToGlobal(Offset.zero);
        final cartSize = cartBox.size;
        targetPosition = Offset(
          cartPosition.dx + cartSize.width / 2,
          cartPosition.dy + cartSize.height / 2,
        );
      } else {
        // Fallback to top right
        final screenSize = MediaQuery.of(context).size;
        targetPosition = Offset(screenSize.width - 30, 50);
      }
    } else {
      // Fallback to top right
      final screenSize = MediaQuery.of(context).size;
      targetPosition = Offset(screenSize.width - 30, 50);
    }

    // Calculate start position (center of button)
    final startPosition = Offset(
      buttonPosition.dx + buttonSize.width / 2,
      buttonPosition.dy + buttonSize.height / 2,
    );

    // Show overlay with flying animation
    try {
      final overlay = Overlay.of(context);
      final overlayEntry = OverlayEntry(
        builder: (context) => _FlyingAnimationWidget(
          startPosition: startPosition,
          targetPosition: targetPosition,
          productImage: widget.product.primaryImage,
        ),
      );

      overlay.insert(overlayEntry);

      // Remove overlay after animation
      Future.delayed(const Duration(milliseconds: 800), () {
        if (overlayEntry.mounted) {
          overlayEntry.remove();
        }
      });
    } catch (e) {
      print('⚠️ Overlay error: $e');
      // Animation failed but cart addition should still work
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final scale = 1.0 - (_animationController.value * 0.1);
        return Transform.scale(
          scale: scale,
          child: Container(
            height: widget.isLarge ? 48 : 31,
            width: widget.isLarge ? null : double.infinity,
            decoration: BoxDecoration(
              color: primaryColor.value,
              borderRadius: BorderRadius.circular(widget.isLarge ? 8 : 4),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(widget.isLarge ? 8 : 4),
                onTap: _isAdding ? null : _handleAddToCart,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: widget.isLarge ? 16 : 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isAdding)
                        SizedBox(
                          width: widget.isLarge ? 20 : 12,
                          height: widget.isLarge ? 20 : 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value),
                          ),
                        )
                      else
                        Container(
                          height: widget.isLarge ? 20 : 12,
                          width: widget.isLarge ? 20 : 12,
                          child: SvgPicture.asset(
                            "assets/images/Group 8.svg",
                            color: btnTxtColor.value,
                          ),
                        ),
                      SizedBox(width: 5),
                      Text(
                        _isAdding ? "Adding..." : "Add to cart",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: widget.isLarge ? 16 : 12,
                          fontFamily: "Nunito Sans",
                          fontWeight: widget.isLarge ? FontWeight.w600 : FontWeight.w400,
                          color: btnTxtColor.value,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Flying animation widget that shows product image flying to cart
class _FlyingAnimationWidget extends StatefulWidget {
  final Offset startPosition;
  final Offset targetPosition;
  final String? productImage;

  const _FlyingAnimationWidget({
    required this.startPosition,
    required this.targetPosition,
    required this.productImage,
  });

  @override
  State<_FlyingAnimationWidget> createState() => _FlyingAnimationWidgetState();
}

class _FlyingAnimationWidgetState extends State<_FlyingAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Create curved animation
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Calculate current position using Bezier curve
        final t = _animation.value;
        final currentX = widget.startPosition.dx +
            (widget.targetPosition.dx - widget.startPosition.dx) * t;
        final currentY = widget.startPosition.dy +
            (widget.targetPosition.dy - widget.startPosition.dy) * t -
            // Add arc effect (parabolic curve)
            100 * math.sin(t * math.pi);

        // Calculate scale and opacity
        final scale = 0.3 + (0.7 * (1 - t));
        final opacity = 1.0 - (t * 0.5);

        return Positioned(
          left: currentX - 20,
          top: currentY - 20,
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: primaryColor.value,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: widget.productImage != null
                    ? ClipOval(
                        child: Image.network(
                          widget.productImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.shopping_cart,
                              color: btnTxtColor.value,
                              size: 20,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.shopping_cart,
                        color: btnTxtColor.value,
                        size: 20,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

