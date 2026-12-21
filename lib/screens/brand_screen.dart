import 'package:material_ui/material_ui.dart';
import '../models/brand.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/game_card.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/switch_account_button.dart';
import '../widgets/theme_toggle_button.dart';
import 'game_details_screen.dart';

class BrandScreen extends StatefulWidget {
  final Brand brand;
  const BrandScreen({super.key, required this.brand});

  @override
  State<BrandScreen> createState() => _BrandScreenState();
}

class _BrandScreenState extends State<BrandScreen> {
  String _cat = 'All';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final games = _cat == 'All'
        ? MockData.gamesForBrand(widget.brand.id)
        : MockData.gamesForBrand(widget.brand.id)
            .where((g) => g.category == _cat)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.brand.name),
        actions: const [
          ThemeToggleButton(),
          SizedBox(width: 10),
          SwitchAccountButton(),
          SizedBox(width: 10),
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: ThemeToggleButton(),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: MockData.categories.map((c) {
                final isSelected = _cat == c;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      c,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? (isDark
                                ? AppColors.darkBackground
                                : AppColors.charcoal)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.charcoal),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor:
                        isDark ? AppColors.darkLime : AppColors.lime,
                    backgroundColor:
                        isDark ? AppColors.darkSurface : Colors.white,
                    checkmarkColor:
                        isDark ? AppColors.darkBackground : AppColors.charcoal,
                    side: BorderSide(
                      color: isSelected
                          ? (isDark ? AppColors.darkLime : AppColors.charcoal)
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.charcoal),
                      width: isDark ? 1.5 : 2,
                    ),
                    onSelected: (_) => setState(() => _cat = c),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: games.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, i) => GameCard(
                game: games[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameDetailsScreen(game: games[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
