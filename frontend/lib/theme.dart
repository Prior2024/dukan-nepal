import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary Colors (Nepal-Inspired)
  static const Color crimsonRed = Color(0xFFDC143C);
  static const Color royalBlue = Color(0xFF003893);
  static const Color vibrantGreen = Color(0xFF00C853);
  static const Color sunsetOrange = Color(0xFFFF6F00);
  
  // Neutral Colors
  static const Color deepNavy = Color(0xFF1A1A2E);
  static const Color softGray = Color(0xFFF5F5F5);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFEEEEEE);
  
  // Semantic Colors
  static const Color warningAmber = Color(0xFFFFB300);
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color infoBlue = Color(0xFF1976D2);
  static const Color successGreen = Color(0xFF00C853);
  
  // Gradients
  static const LinearGradient nepalGradient = LinearGradient(
    colors: [crimsonRed, royalBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient greenGradient = LinearGradient(
    colors: [vibrantGreen, Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Text Styles
  static TextStyle display = GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: deepNavy,
  );
  
  static TextStyle headline = GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: deepNavy,
  );
  
  static TextStyle title = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: deepNavy,
  );
  
  static TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: deepNavy,
  );
  
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.grey,
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: crimsonRed,
      primary: crimsonRed,
      secondary: royalBlue,
      surface: pureWhite,
    ),
    scaffoldBackgroundColor: softGray,
    appBarTheme: AppBarTheme(
      backgroundColor: pureWhite,
      foregroundColor: deepNavy,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: deepNavy,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: crimsonRed,
        foregroundColor: pureWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

class FoodIcons {
  static const Map<String, IconData> items = {
    'Pizza': Icons.local_pizza,
    'Burger': Icons.lunch_dining,
    'Coffee': Icons.local_cafe,
    'Cake': Icons.cake,
    'Asian': Icons.ramen_dining,
    'Breakfast': Icons.free_breakfast,
    'Dessert': Icons.icecream,
    'Drinks': Icons.local_bar,
    'Momo': Icons.set_meal,
    'Rice': Icons.rice_bowl,
    'Noodles': Icons.ramen_dining,
    'Restaurant': Icons.restaurant,
    'Grocery': Icons.local_grocery_store,
    'Pharmacy': Icons.local_pharmacy,
    'Bakery': Icons.bakery_dining,
  };
  
  static IconData get(String name) {
    return items[name] ?? Icons.fastfood;
  }
}
