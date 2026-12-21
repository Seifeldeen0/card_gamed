import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum BrutButtonStyle { dark, lime, purple }

/// Full-width neo-brutalist button used by the welcome / authentication flow.
class BrutButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final BrutButtonStyle style;
  final bool loading;

  const BrutButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.style = BrutButtonStyle.dark,
    this.loading = false,
  });

  Color _background(bool isDark) => switch (style) {
    BrutButtonStyle.dark =>
      isDark ? AppColors.darkSurfaceElevated : AppColors.charcoal,
    BrutButtonStyle.lime => isDark ? AppColors.darkLime : AppColors.lime,
    BrutButtonStyle.purple => isDark ? AppColors.darkPurple : AppColors.purple,
  };

  Color _border(bool isDark) => switch (style) {
    BrutButtonStyle.dark => isDark ? AppColors.darkPurple : AppColors.purple,
    BrutButtonStyle.lime => isDark ? AppColors.darkLime : AppColors.charcoal,
    BrutButtonStyle.purple =>
      isDark ? AppColors.darkPurple : AppColors.charcoal,
  };

  Color _foreground(bool isDark) => switch (style) {
    BrutButtonStyle.dark => isDark ? AppColors.darkTextPrimary : Colors.white,
    BrutButtonStyle.lime => isDark ? AppColors.darkBackground : AppColors.charcoal,
    BrutButtonStyle.purple => isDark ? AppColors.darkBackground : Colors.white,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = _foreground(isDark);
    final enabled = onTap != null && !loading;

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: brutBox(
              isDark: isDark,
              color: _background(isDark),
              radius: 20,
              borderColor: _border(isDark),
              shadowOffset: const Offset(6, 6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: loading
                  ? [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: foreground,
                        ),
                      ),
                    ]
                  : [
                      Text(
                        label,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(icon, color: foreground),
                      ],
                    ],
            ),
          ),
        ),
      ),
    );
  }
}
