import 'package:flutter/material.dart';

/// Centralized color palette for the app.
/// All colors are const for performance and immutability.
class AppColor {
  AppColor._(); // Prevent instantiation

  // Backgrounds
  static const Color backgroundColor = Color(0xFFecf1f4);
  static const Color selectBackground = Color(0xFFf1f4f8);

  // Primary and accents
  static const Color mainColor = Color(0xFF192c49);
  static const Color green = Color(0xFF73be93);
  static const Color idColor = Color(0xFF9ca2ac);
  static const Color selectColor = Color(0xFF6f7c8b);
  static const Color halfOval = Color(0xFF646f80);
  static const Color cancelColor = Color(0xFF3c4b60);

  // Semantic colors
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color warningColor = Color(0xFFFFA000);
  static const Color successColor = Color(0xFF388E3C);
  static const Color infoColor = Color(0xFF1976D2);

  // MaterialColor for primary swatch
  static const MaterialColor primarySwatch = MaterialColor(
    0xFF192c49,
    <int, Color>{
      50: Color(0xFFE3E6EA),
      100: Color(0xFFB9C1CC),
      200: Color(0xFF8C99AB),
      300: Color(0xFF5F718A),
      400: Color(0xFF3D5372),
      500: Color(0xFF192c49),
      600: Color(0xFF162742),
      700: Color(0xFF122039),
      800: Color(0xFF0E1931),
      900: Color(0xFF080F22),
    },
  );

  /// Generate a ColorScheme for use in ThemeData
  static ColorScheme colorScheme({bool isDark = false}) => isDark
      ? const ColorScheme.dark(
          primary: mainColor,
          secondary: green,
          surface: backgroundColor,
          error: errorColor,
        )
      : const ColorScheme.light(
          primary: mainColor,
          secondary: green,
          surface: backgroundColor,
          error: errorColor,
        );
}
