import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: themeProvider.toggleTheme,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: brutBox(
          isDark: isDark,
          color: isDark ? AppColors.darkSurface : Colors.white,
          radius: 14,
        ),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          size: 22,
          color: isDark ? AppColors.darkLime : AppColors.charcoal,
        ),
      ),
    );
  }
}
