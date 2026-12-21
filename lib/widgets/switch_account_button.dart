import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/search_provider.dart';
import '../screens/welcome_screen.dart';
import '../theme/app_theme.dart';

/// Header button shown on every screen inside the app. Signs the current user
/// out and returns to the Welcome screen so they can log out or switch accounts.
class SwitchAccountButton extends StatelessWidget {
  const SwitchAccountButton({super.key});

  void _switchAccount(BuildContext context) {
    // Grab everything we need first: this screen is removed by the navigation.
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final search = context.read<SearchProvider>();
    final navigator = Navigator.of(context);

    // Don't leave the previous user's cart or search behind for the next one.
    auth.signOut();
    cart.clear();
    search.updateQuery('');

    // Drop the whole back stack so "back" can never return to the app.
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: 'Switch account',
      child: GestureDetector(
        onTap: () => _switchAccount(context),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: brutBox(
            isDark: isDark,
            color: isDark ? AppColors.darkSurface : Colors.white,
            radius: 14,
          ),
          child: Icon(
            Icons.switch_account_rounded,
            size: 22,
            color: isDark ? AppColors.darkPurple : AppColors.purple,
          ),
        ),
      ),
    );
  }
}
