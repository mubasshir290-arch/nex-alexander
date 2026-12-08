import 'package:flutter/material.dart';
import '../services/theme_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _theme = ThemeService.buildTheme(ThemeService.availableAccents[0]);
  Color _accent = ThemeService.availableAccents[0];

  ThemeData get currentTheme => _theme;
  Color get accent => _accent;

  ThemeProvider() {
    _init();
  }

  Future<void> _init() async {
    await ThemeService.load();
    _accent = ThemeService.accent;
    _theme = ThemeService.buildTheme(_accent);
    notifyListeners();
  }

  Future<void> setAccent(Color color) async {
    await ThemeService.setAccent(color);
    _accent = color;
    _theme = ThemeService.buildTheme(color);
    notifyListeners();
  }
}