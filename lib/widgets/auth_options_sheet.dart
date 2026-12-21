import 'package:material_ui/material_ui.dart';
import '../screens/auth_screen.dart';
import '../theme/app_theme.dart';
import 'brut_button.dart';

/// Shows the two ways to continue (Log In / Create an Account) and opens the
/// matching form once the user picks one.
Future<void> showAuthOptions(BuildContext context) async {
  final mode = await showModalBottomSheet<AuthMode>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AuthOptionsSheet(),
  );
  if (mode == null || !context.mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => AuthScreen(mode: mode)),
  );
}

class _AuthOptionsSheet extends StatelessWidget {
  const _AuthOptionsSheet();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final captionColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.charcoal;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.cream,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: borderColor, width: isDark ? 1.5 : 3),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: borderColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'HOW DO YOU WANT TO CONTINUE?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 20),
              BrutButton(
                label: 'LOG IN',
                icon: Icons.login_rounded,
                style: BrutButtonStyle.lime,
                onTap: () => Navigator.pop(context, AuthMode.login),
              ),
              const SizedBox(height: 8),
              Text(
                'Use your email and password.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: captionColor),
              ),
              const SizedBox(height: 20),
              BrutButton(
                label: 'CREATE AN ACCOUNT',
                icon: Icons.person_add_rounded,
                style: BrutButtonStyle.purple,
                onTap: () => Navigator.pop(context, AuthMode.signUp),
              ),
              const SizedBox(height: 8),
              Text(
                'New here? Sign up with your email.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: captionColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
