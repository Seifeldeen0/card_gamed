import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_toggle_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      color: primaryText,
                    ),
                  ),
                  const ThemeToggleButton(),
                ],
              ),
              const SizedBox(height: 24),

              // User Info Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: brutBox(
                  isDark: isDark,
                  color: isDark ? AppColors.darkSurface : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: brutBox(
                        isDark: isDark,
                        color: isDark ? AppColors.darkLime : AppColors.lime,
                        borderColor: isDark
                            ? AppColors.darkLime
                            : AppColors.charcoal,
                        radius: 30,
                        shadowOffset: const Offset(2, 2),
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Seif',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cairo, Egypt',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'ACCOUNT',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 12),

              _ProfileOptionTile(
                icon: Icons.receipt_long_rounded,
                title: 'My Orders',
                subtitle: 'Track active and past game orders',
                isDark: isDark,
              ),
              _ProfileOptionTile(
                icon: Icons.location_on_rounded,
                title: 'Delivery Address',
                subtitle: 'Manage saved shipping locations',
                isDark: isDark,
              ),
              _ProfileOptionTile(
                icon: Icons.credit_card_rounded,
                title: 'Payment Methods',
                subtitle: 'Cash on Delivery & saved cards',
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: brutBox(
        isDark: isDark,
        color: isDark ? AppColors.darkSurface : Colors.white,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.cream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isDark ? AppColors.darkPurple : AppColors.purple,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: secondaryText),
        ],
      ),
    );
  }
}
