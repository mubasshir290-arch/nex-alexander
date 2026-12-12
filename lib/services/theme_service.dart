import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_palette.dart';

class ThemeService {
  static const _key = 'accent_color';
  static const _defaultAccent = AppPalette.silver;
  static Color _accent = _defaultAccent;

  static Color get accent => _accent;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_key);
    if (value != null) _accent = Color(value);
  }

  static Future<void> setAccent(Color color) async {
    _accent = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, color.value);
  }
}
