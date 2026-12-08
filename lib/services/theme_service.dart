import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const _accentKey = 'accent_color';

  static final List<Color> availableAccents = [
    const Color(0xFF00E5FF), // cyan
    const Color(0xFF64FFDA), // teal
    const Color(0xFF69FF47), // green
    const Color(0xFFFFD740), // amber
    const Color(0xFFFF6E40), // deep orange
    const Color(0xFFE040FB), // purple
    const Color(0xFFFF4081), // pink
    const Color(0xFF448AFF), // blue
  ];

  static Color get accent => _currentAccent;
  static Color _currentAccent = availableAccents[0];

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_accentKey);
    if (value != null) {
      _currentAccent = Color(value);
    }
  }

  static Future<void> setAccent(Color color) async {
    _currentAccent = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, color.value);
  }

  static ThemeData buildTheme(Color accent) {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: const Color(0xFF111111),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: accent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: accent,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
      cardTheme: const CardTheme(
        color: Color(0xFF111111),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF111111),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent.withAlpha(80)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent.withAlpha(60)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent),
        ),
        hintStyle: const TextStyle(color: Color(0xFF555555)),
        labelStyle: TextStyle(color: accent),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Color(0xFFCCCCCC)),
        bodySmall: TextStyle(color: Color(0xFF888888)),
      ),
      useMaterial3: true,
    );
  }
}