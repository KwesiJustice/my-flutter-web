import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void showToast({
  required BuildContext context,
  required String message,
  ToastGravity gravity = ToastGravity.BOTTOM,
  Color? backgroundColor,
  Color? textColor,
  double fontSize = 16.0,
  Toast length = Toast.LENGTH_SHORT,
  Duration? customDuration,
}) {
  try {
    if (kIsWeb) {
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
            style: TextStyle(
              fontSize: fontSize,
              color: textColor ?? Colors.black,
            ),
          ),
          backgroundColor: backgroundColor ?? Colors.amber,
          duration: customDuration ??
              (length == Toast.LENGTH_LONG
                  ? const Duration(seconds: 7)
                  : const Duration(seconds: 4)),
          action: SnackBarAction(
            label: 'Dismiss', // Replace with AppLocalizations.of(context)!.dismiss if localization is set up
            onPressed: () {},
            textColor: textColor ?? Colors.black,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final Color defaultBgColor = Theme.of(context).platform == TargetPlatform.iOS
          ? Colors.black87
          : Theme.of(context).colorScheme.primary;
      final Color defaultTextColor = Theme.of(context).platform == TargetPlatform.iOS
          ? Colors.white
          : Theme.of(context).colorScheme.onPrimary;

      Fluttertoast.showToast(
        msg: message,
        toastLength: length,
        gravity: gravity,
        backgroundColor: backgroundColor ?? defaultBgColor,
        textColor: textColor ?? defaultTextColor,
        fontSize: fontSize,
      );
    }
  } catch (e) {
    debugPrint('Toast error: $e');
  }
}