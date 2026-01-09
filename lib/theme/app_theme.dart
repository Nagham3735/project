// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // الألوان الفاتحة (Light Mode)
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true, // تفعيل Material 3 [cite: 8]
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.purple, // اللون الأساسي للتطبيق
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Colors.grey[50],
  );

  // الألوان الداكنة (Dark Mode)
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.purple,
      brightness: Brightness.dark,
    ),
  );
}