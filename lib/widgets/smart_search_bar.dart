import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class SmartSearchBar extends StatelessWidget {
  const SmartSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          decoration: brutBox(
            isDark: isDark,
            color: isDark ? AppColors.darkSurface : Colors.white,
            radius: 18,
            shadowOffset: const Offset(3, 3),
          ),
          child: TextField(
            onChanged: search.updateQuery,
            style: TextStyle(
              color: isDark ? AppColors.darkTextPrimary : AppColors.charcoal,
            ),
            decoration: InputDecoration(
              hintText: 'Search games, brands...',
              hintStyle: TextStyle(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.charcoal.withValues(alpha: 0.6),
              ),
              prefixIcon: Icon(
                Icons.search,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.charcoal,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        if (search.results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(10),
            decoration: brutBox(
              isDark: isDark,
              color: isDark ? AppColors.darkSurfaceElevated : Colors.white,
              radius: 16,
              shadowOffset: const Offset(3, 3),
            ),
            child: Column(
              children: search.results.map((entry) {
                final game = entry.game;
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      game.imageUrl,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 40,
                        height: 40,
                        color: isDark ? AppColors.darkSurface : AppColors.cream,
                      ),
                    ),
                  ),
                  title: Text(
                    game.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.charcoal,
                    ),
                  ),
                  subtitle: Text(
                    'EGP ${game.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.charcoal.withValues(alpha: 0.75),
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.add,
                      color: isDark ? AppColors.darkLime : AppColors.charcoal,
                    ),
                    onPressed: () => context.read<CartProvider>().add(game),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
