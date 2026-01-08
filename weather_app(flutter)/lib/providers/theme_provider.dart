import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDark = false;

  ThemeData get theme => _isDark
      ? ThemeData.dark().copyWith(
          primaryColor: Colors.purple[900],
          scaffoldBackgroundColor: Colors.grey[900],
        )
      : ThemeData.light().copyWith(
          primaryColor: Colors.purple,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        );

  // --- THIS IS THE NEW PART ---
  // Returns Dark Grey in dark mode, and Blue in light mode
  Color get forecastColor => _isDark 
      ? Colors.grey[800]! 
      : Colors.blueAccent;

  bool get isDark => _isDark;

  void toggleTheme(bool isDark) {
    _isDark = isDark;
    notifyListeners();
  }
}