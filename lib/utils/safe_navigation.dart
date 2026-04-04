import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// GetX [Get.back] runs snackbar teardown first and can throw
/// `LateInitializationError` on [SnackbarController] when overlay state is
/// inconsistent. Prefer Flutter [Navigator] for popping routes when you have
/// a [BuildContext].

void popRoute(BuildContext context, [Object? result]) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop(result);
  }
}

void maybePopRoute(BuildContext context) {
  Navigator.of(context).maybePop();
}

/// When no widget [context] is available (e.g. controller), pop via GetX
/// navigator key without using [Get.back] (avoids snackbar close path).
void popRouteFromRoot() {
  final ctx = Get.context;
  if (ctx != null && Navigator.of(ctx).canPop()) {
    Navigator.of(ctx).pop();
    return;
  }
  final state = Get.key.currentState;
  if (state != null && state.canPop()) {
    state.pop();
  }
}
