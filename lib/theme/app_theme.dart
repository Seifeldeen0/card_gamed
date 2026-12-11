import 'package:flutter/material.dart';

class AppColors {
  static const Color charcoal = Color(0xFF1A1A1A);
  static const Color lime = Color(0xFFD4FF3A);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color orange = Color(0xFFFF7A00);
  static const Color cream = Color(0xFFFFF8E7);
  static const Color pink = Color(0xFFFF4D8D);
}

class AppTheme {
  static ThemeData get theme {
    final base = ThemeData.light(useMaterial3: true);
    
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.charcoal,
        secondary: AppColors.lime,
        surface: AppColors.cream,
      ),
      // Use standard Flutter text theme (no internet needed)
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.charcoal,
        displayColor: AppColors.charcoal,
        fontFamily: 'sans-serif', // Built-in font
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: AppColors.charcoal,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: AppColors.charcoal),
      ),
    );
  }
}

BoxDecoration brutBox({
  Color color = Colors.white,
  double radius = 16,
  Color borderColor = AppColors.charcoal,
  double borderWidth = 2.5,
  Offset shadowOffset = const Offset(4, 4),
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: borderWidth),
    boxShadow: [
      BoxShadow(color: borderColor, offset: shadowOffset, blurRadius: 0),
    ],
  );
}