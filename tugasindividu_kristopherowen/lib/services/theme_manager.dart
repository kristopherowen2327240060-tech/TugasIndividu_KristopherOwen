import 'package:flutter/material.dart';

class ThemeManager {
  static final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier(
    ThemeMode.light,
  );
  static void toggleTheme(bool isDarkMode) {
    themeModeNotifier.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }
}