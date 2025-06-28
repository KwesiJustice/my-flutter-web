import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData darkTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: Color(0xFFBB86FC), // HCI recommended purple
        onPrimary: Colors.black,    // High contrast on purple
        secondary: Color(0xFF03DAC6), // HCI recommended teal
        onSecondary: Colors.black,
        error: Color(0xFFCF6679),
        onError: Colors.black,
        background: Color(0xFF121212), // HCI recommended dark bg
        onBackground: Colors.white,
        surface: Color(0xFF1E1E1E),
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.merriweatherTextTheme(Theme.of(context).textTheme).copyWith(
        displayLarge: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.white),
        titleLarge: GoogleFonts.oswald(
          textStyle: Theme.of(context).textTheme.displayLarge?.copyWith(inherit: true, color: Colors.white),
          fontSize: 48,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          color: Colors.white,
        ),
        displaySmall: GoogleFonts.pacifico(textStyle: const TextStyle(color: Colors.white)),
        bodyMedium: GoogleFonts.merriweather(textStyle: const TextStyle(color: Colors.white)),
        bodyLarge: const TextStyle(color: Colors.white),
        bodySmall: const TextStyle(color: Colors.white70),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Color(0xFF23272F),
        labelStyle: TextStyle(color: Colors.white70),
        hintStyle: TextStyle(color: Colors.white54),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFBB86FC),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  static ThemeData lightTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFF6200EE), // HCI recommended purple
        onPrimary: Colors.white,
        secondary: Color(0xFF018786), // HCI recommended teal
        onSecondary: Colors.white,
        error: Color(0xFFB00020),
        onError: Colors.white,
        background: Color(0xFFF5F5F5),
        onBackground: Colors.black,
        surface: Colors.white,
        onSurface: Colors.black,
      ),
      textTheme: GoogleFonts.merriweatherTextTheme(Theme.of(context).textTheme).copyWith(
        displayLarge: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.black),
        titleLarge: GoogleFonts.oswald(
          textStyle: Theme.of(context).textTheme.displayLarge,
          fontSize: 48,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          color: Colors.black,
        ),
        displaySmall: GoogleFonts.pacifico(textStyle: const TextStyle(color: Colors.black)),
        bodyMedium: GoogleFonts.merriweather(textStyle: const TextStyle(color: Colors.black)),
        bodyLarge: const TextStyle(color: Colors.black),
        bodySmall: const TextStyle(color: Colors.black54),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Color(0xFFF5F5F5),
        labelStyle: TextStyle(color: Colors.black54),
        hintStyle: TextStyle(color: Colors.black38),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF6200EE),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
