import 'package:flutter/material.dart';

final ThemeData nepalTheme = ThemeData(
  useMaterial3: false, // Critical for older-style theming
  primaryColor: const Color(0xFFDC143C), // Nepal Red
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFDC143C),
    foregroundColor: Colors.white,
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF003893), // Nepal Blue
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 16),
    ),
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      color: Color(0xFFDC143C),
    ),
    bodyLarge: TextStyle(fontSize: 16),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    selectedItemColor: Color(0xFF003893),
    unselectedItemColor: Colors.grey,
  ),
);

Widget nepalGradient({required Widget child}) {
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFDC143C).withOpacity(0.05),
          const Color(0xFF003893).withOpacity(0.05),
        ],
      ),
    ),
    child: child,
  );
}
