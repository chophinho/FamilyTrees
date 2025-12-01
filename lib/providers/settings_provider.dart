import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_color';
  static const String _languageKey = 'language';
  static const String _darkModeKey = 'dark_mode';

  Color _primaryColor = Colors.blue;
  String _language = 'vi';
  bool _isDarkMode = false;

  Color get primaryColor => _primaryColor;
  String get language => _language;
  bool get isDarkMode => _isDarkMode;

  // Danh sách màu có sẵn
  static const List<Color> availableColors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.amber,
    Colors.cyan,
  ];

  // Load settings từ SharedPreferences
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final colorIndex = prefs.getInt(_themeKey) ?? 0;
    _primaryColor = availableColors[colorIndex];

    _language = prefs.getString(_languageKey) ?? 'vi';
    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;

    notifyListeners();
  }

  // Đổi màu chủ đạo
  Future<void> setThemeColor(Color color) async {
    _primaryColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final index = availableColors.indexOf(color);
    await prefs.setInt(_themeKey, index);
  }

  // Đổi ngôn ngữ
  Future<void> setLanguage(String languageCode) async {
    _language = languageCode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  // Đổi chế độ tối
  Future<void> setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  // Reset về mặc định
  Future<void> resetToDefault() async {
    _primaryColor = Colors.blue;
    _language = 'vi';
    _isDarkMode = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Lấy theme data
  ThemeData getThemeData() {
    return ThemeData(
      useMaterial3: true,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
