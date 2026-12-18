import 'package:flutter/material.dart';

import '../services/settings_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _loadTheme() async {
    final bool isDark =
    await SettingsService.getDarkMode();

    _themeMode =
    isDark ? ThemeMode.dark : ThemeMode.light;

    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    _themeMode =
    enabled ? ThemeMode.dark : ThemeMode.light;

    await SettingsService.setDarkMode(enabled);

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!isDarkMode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;

    await SettingsService.setDarkMode(
      mode == ThemeMode.dark,
    );

    notifyListeners();
  }
}