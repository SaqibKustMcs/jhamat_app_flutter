import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CustomButton extends StatelessWidget {
  String? title;
  final VoidCallback? onTap;
  CustomButton({super.key, this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 56,
        decoration: BoxDecoration(color: primaryColor.value, borderRadius: BorderRadius.circular(10)),
        child: Center(
          child: Text(
            "$title",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: lightGrey.value),
          ).animate().fade(duration: 500.ms).scale(delay: 500.ms),
        ),
      ),
    );
  }
}
