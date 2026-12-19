import 'package:material_ui/material_ui.dart';

class AppColors {
  // Light palette
  static const Color charcoal = Color(0xFF1A1A1A);
  static const Color lime = Color(0xFFD4FF3A);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color orange = Color(0xFFFF7A00);
  static const Color cream = Color(0xFFFFF8E7);
  static const Color pink = Color(0xFFFF4D8D);

  // Dark palette (5 rules)
  static const Color darkBackground = Color(0xFF121417);      // Rule 1: Base grey
  static const Color darkSurface = Color(0xFF1C1F24);         // Rule 2: Card surface
  static const Color darkSurfaceElevated = Color(0xFF262A31); // Rule 2: Elevated surface
  static const Color darkBorder = Color(0xFF2E333D);          // Subtle framing border
  static const Color darkTextPrimary = Color(0xFFE6E8EB);     // Rule 3: Titles
  static const Color darkTextSecondary = Color(0xFFA0A6AE);   // Rule 3: Body / subtitles

  // Rule 4: Desaturated brand colours (~45% saturation)
  static const Color darkLime = Color(0xFFCEE67E);
  static const Color darkPurple = Color(0xFF8B6DC7);
  static const Color darkOrange = Color(0xFFE09E63);
  static const Color darkPink = Color(0xFFE07B9F);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.charcoal,
        secondary: AppColors.lime,
        surface: Colors.white,
        surfaceContainerHighest: AppColors.cream,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.charcoal,
        displayColor: AppColors.charcoal,
        fontFamily: 'sans-serif',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: AppColors.charcoal,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.charcoal),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.darkTextPrimary,
        secondary: AppColors.darkLime,
        surface: AppColors.darkSurface,
        surfaceContainerHighest: AppColors.darkSurfaceElevated,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.darkTextSecondary,
        displayColor: AppColors.darkTextPrimary,
        fontFamily: 'sans-serif',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: AppColors.darkTextPrimary,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
      ),
    );
  }
}

BoxDecoration brutBox({
  Color? color,
  double radius = 16,
  Color? borderColor,
  double borderWidth = 2.5,
  Offset shadowOffset = const Offset(4, 4),
  bool isDark = false,
}) {
  final resolvedColor =
      color ?? (isDark ? AppColors.darkSurface : Colors.white);
  final resolvedBorder =
      borderColor ?? (isDark ? AppColors.darkBorder : AppColors.charcoal);

  return BoxDecoration(
    color: resolvedColor,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: resolvedBorder,
      width: isDark ? 1.5 : borderWidth,
    ),
    boxShadow: isDark
        ? []
        : [
            BoxShadow(color: resolvedBorder, offset: shadowOffset, blurRadius: 0),
          ],
  );
}
