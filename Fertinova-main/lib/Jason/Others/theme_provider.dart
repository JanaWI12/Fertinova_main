import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  // الحالة الابتدائية هي اتباع سيستم الموبايل
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  // دالة لتبديل الثيم
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // السطر ده هو اللي بيخلي كل الصفحات تتحدث فوراً
  }
}
