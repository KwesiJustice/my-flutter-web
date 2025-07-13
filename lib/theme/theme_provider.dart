import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { system, light, dark }

class ThemeProvider extends ChangeNotifier {

  ThemeProvider() {
    _loadTheme();
  }
  AppThemeMode _themeMode = AppThemeMode.system;
  bool get isDarkMode {
    if (_themeMode == AppThemeMode.system) {
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      return brightness == Brightness.dark;
    }
    return _themeMode == AppThemeMode.dark;
  }
  AppThemeMode get themeMode => _themeMode;

  void setThemeMode(AppThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _saveTheme();
    notifyListeners();
  }

  void toggleTheme() {
    if (_themeMode == AppThemeMode.system) {
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      _themeMode = brightness == Brightness.dark ? AppThemeMode.light : AppThemeMode.dark;
    } else if (_themeMode == AppThemeMode.dark) {
      _themeMode = AppThemeMode.light;
    } else {
      _themeMode = AppThemeMode.dark;
    }
    _saveTheme();
    notifyListeners();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt('themeMode') ?? 0;
      _themeMode = AppThemeMode.values[modeIndex];
      notifyListeners();
    } catch (e) {
      // Fallback to system if error
      _themeMode = AppThemeMode.system;
      notifyListeners();
    }
  }

  Future<void> _saveTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('themeMode', _themeMode.index);
    } catch (e) {
      // Handle error if needed
    }
  }
}
