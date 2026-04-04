import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void controllerToast(
  String title,
  String message, {
  dynamic snackPosition,
  Color? backgroundColor,
  Color? colorText,
  dynamic margin,
  Duration? duration,
  Widget? icon,
  Widget? image,
  double? borderRadius,
  dynamic snackStyle,
  double? barBlur,
  double? overlayBlur,
  Color? overlayColor,
  bool? isDismissible,
  dynamic forwardAnimationCurve,
  dynamic reverseAnimationCurve,
  dynamic mainButton,
  dynamic onTap,
  bool? showProgressIndicator,
  Color? progressIndicatorBackgroundColor,
  Color? progressIndicatorValueColor,
  bool? instantInit,
  dynamic padding,
  Color? leftBarIndicatorColor,
  double? maxWidth,
  dynamic titleText,
  dynamic messageText,
  dynamic boxShadows,
  dynamic animationDuration,
}) {
  final text = title.trim().isEmpty ? message : '$title: $message';
  Fluttertoast.showToast(
    msg: text,
    toastLength: (duration != null && duration.inSeconds > 2)
        ? Toast.LENGTH_LONG
        : Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: backgroundColor,
    textColor: colorText ?? Colors.white,
    fontSize: 14,
  );
}
