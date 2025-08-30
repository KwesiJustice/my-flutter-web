import 'package:flutter/material.dart';

/// Lightweight toast helper using [ScaffoldMessenger].
///
/// This avoids third-party dependencies and works consistently across
/// platforms. Keeps the API simple: provide a [BuildContext] and a message.
void showToast({
  BuildContext? context,
  required String message,
  Color? backgroundColor,
  Color? textColor,
  Duration? duration,
}) {
  try {
    if (context == null) return;
    final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
    if (scaffoldMessenger == null) {
      debugPrint('No ScaffoldMessenger available to show SnackBar.');
      return;
    }

    scaffoldMessenger.clearSnackBars();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: textColor ?? Colors.white),
        ),
        backgroundColor: backgroundColor ?? Colors.black87,
        duration: duration ?? const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Dismiss',
          onPressed: scaffoldMessenger.clearSnackBars,
          textColor: textColor ?? Colors.white,
        ),
      ),
    );
  } catch (e) {
    debugPrint('Toast error: $e');
  }
}