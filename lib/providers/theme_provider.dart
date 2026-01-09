import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// هذا المزود يحفظ حالة الثيم (هل هو فاتح أم داكن؟)
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  // نبدأ بالوضع التلقائي للنظام
  ThemeNotifier() : super(ThemeMode.system);

  // دالة التبديل بين الفاتح والداكن
  void toggleTheme() {
    if (state == ThemeMode.dark) {
      state = ThemeMode.light;
    } else {
      state = ThemeMode.dark;
    }
  }
}