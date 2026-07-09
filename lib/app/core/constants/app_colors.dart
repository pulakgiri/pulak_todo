import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Priority colors
  static const Color priorityLow = Color(0xFF4CAF50);
  static const Color priorityMedium = Color(0xFF2196F3);
  static const Color priorityHigh = Color(0xFFFF9800);
  static const Color priorityCritical = Color(0xFFF44336);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // 7 Theme Presets
  static const Map<String, ThemePresetData> presets = {
    'midnight': ThemePresetData(
      name: 'Midnight',
      isDark: true,
      bgColor: Color(0xFF0F0D2E),
      cardColor: Color(0xFF1A1833),
      primaryColor: Color(0xFF6C63FF),
      secondaryColor: Color(0xFFFF6584),
      accentColor: Color(0xFF00BCD4),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFFB0B0D0),
      surfaceColor: Color(0xFF201E3A),
    ),
    'ocean': ThemePresetData(
      name: 'Ocean',
      isDark: true,
      bgColor: Color(0xFF0A1628),
      cardColor: Color(0xFF0E2040),
      primaryColor: Color(0xFF4FC3F7),
      secondaryColor: Color(0xFF00BCD4),
      accentColor: Color(0xFF80DEEA),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFFB0C4DE),
      surfaceColor: Color(0xFF142238),
    ),
    'forest': ThemePresetData(
      name: 'Forest',
      isDark: true,
      bgColor: Color(0xFF0A1A0A),
      cardColor: Color(0xFF0F2510),
      primaryColor: Color(0xFF4CAF50),
      secondaryColor: Color(0xFF8BC34A),
      accentColor: Color(0xFFA5D6A7),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFFB0C4B0),
      surfaceColor: Color(0xFF132015),
    ),
    'sunset': ThemePresetData(
      name: 'Sunset',
      isDark: true,
      bgColor: Color(0xFF1A0A0A),
      cardColor: Color(0xFF2A0F0A),
      primaryColor: Color(0xFFFF6584),
      secondaryColor: Color(0xFFFF9800),
      accentColor: Color(0xFFFFCC80),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFFD4A0A0),
      surfaceColor: Color(0xFF231010),
    ),
    'lavender': ThemePresetData(
      name: 'Lavender',
      isDark: true,
      bgColor: Color(0xFF1A0A2E),
      cardColor: Color(0xFF251040),
      primaryColor: Color(0xFFCE93D8),
      secondaryColor: Color(0xFFBA68C8),
      accentColor: Color(0xFFE1BEE7),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFFC4A0D4),
      surfaceColor: Color(0xFF1F1038),
    ),
    'amoled': ThemePresetData(
      name: 'AMOLED',
      isDark: true,
      bgColor: Color(0xFF000000),
      cardColor: Color(0xFF0D0D0D),
      primaryColor: Color(0xFF6C63FF),
      secondaryColor: Color(0xFFFF6584),
      accentColor: Color(0xFF00BCD4),
      textColor: Color(0xFFFFFFFF),
      subtextColor: Color(0xFF888888),
      surfaceColor: Color(0xFF111111),
    ),
    'minimal': ThemePresetData(
      name: 'Minimal White',
      isDark: false,
      bgColor: Color(0xFFF5F5F5),
      cardColor: Color(0xFFFFFFFF),
      primaryColor: Color(0xFF6C63FF),
      secondaryColor: Color(0xFFFF6584),
      accentColor: Color(0xFF00BCD4),
      textColor: Color(0xFF1A1A2E),
      subtextColor: Color(0xFF666666),
      surfaceColor: Color(0xFFEEEEEE),
    ),
  };
}

class ThemePresetData {
  final String name;
  final bool isDark;
  final Color bgColor;
  final Color cardColor;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final Color textColor;
  final Color subtextColor;
  final Color surfaceColor;

  const ThemePresetData({
    required this.name,
    required this.isDark,
    required this.bgColor,
    required this.cardColor,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.textColor,
    required this.subtextColor,
    required this.surfaceColor,
  });
}
