import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProviders extends ChangeNotifier {
  static const String _key = 'is_dark_mode';
  bool _isDark = false;

  bool get isDark => _isDark;
  ThemeMode get themMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_key, _isDark);
  }
}
