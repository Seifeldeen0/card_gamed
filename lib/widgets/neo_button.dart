import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class NeoButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final EdgeInsets padding;

  const NeoButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.charcoal,
    this.textColor = AppColors.cream,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: brutBox(
          color: color,
          radius: 16,
          borderColor: AppColors.charcoal,
          shadowOffset: const Offset(4, 4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}