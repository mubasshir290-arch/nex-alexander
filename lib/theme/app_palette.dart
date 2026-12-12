import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const backgroundStart = Color(0xFF0E1014);
  static const backgroundEnd = Color(0xFF1C1F24);
  static const silver = Color(0xFFC0C6CE);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9AA1AB);
  static const cardFill = Color(0x0FFFFFFF);
  static const cardBorder = Color(0x59D9DEE5);
  static const transparent = Color(0x00000000);

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundStart, backgroundEnd],
  );

  static const accentOptions = <Color>[
    silver,
    Color(0xFF00E5FF),
    Color(0xFF0A84FF),
    Color(0xFF30D158),
    Color(0xFFFF9F0A),
    Color(0xFFFF375F),
    Color(0xFFBF5AF2),
  ];
}
