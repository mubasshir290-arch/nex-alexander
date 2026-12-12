import 'package:flutter/material.dart';
import '../services/theme_service.dart';
import '../theme/app_palette.dart';

class ThemeProvider extends ChangeNotifier {
  Color get accent => ThemeService.accent;

  ThemeData get themeData => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppPalette.transparent,
    colorScheme: ColorScheme.dark(
      primary: accent,
      secondary: accent,
      surface: AppPalette.backgroundEnd,
      onPrimary: AppPalette.backgroundStart,
      onSecondary: AppPalette.backgroundStart,
      onSurface: AppPalette.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.backgroundStart,
      foregroundColor: AppPalette.textPrimary,
      elevation: 0,
    ),
    dividerColor: AppPalette.cardBorder,
    cardColor: AppPalette.cardFill,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppPalette.textPrimary),
      bodyMedium: TextStyle(color: AppPalette.textPrimary),
      bodySmall: TextStyle(color: AppPalette.textSecondary),
    ),
  );

  Future<void> setAccent(Color color) async {
    await ThemeService.setAccent(color);
    notifyListeners();
  }
}
