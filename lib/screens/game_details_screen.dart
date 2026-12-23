import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/switch_account_button.dart';
import '../widgets/theme_toggle_button.dart';

class GameDetailsScreen extends StatefulWidget {
  final Game game;
  const GameDetailsScreen({super.key, required this.game});

  @override
  State<GameDetailsScreen> createState() => _GameDetailsScreenState();
}

class _GameDetailsScreenState extends State<GameDetailsScreen> {
  bool _isAdded = false;

  void _handleAddToCart() {
    context.read<CartProvider>().add(widget.game);
    setState(() => _isAdded = true);

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final bodyColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.8);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.title),
        actions: const [
          SwitchAccountButton(),
          SizedBox(width: 10),
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: ThemeToggleButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 250,
                width: double.infinity,
                decoration: brutBox(
                  isDark: isDark,
                  color: isDark ? AppColors.darkSurface : AppColors.cream,
                  radius: 24,
                  borderWidth: 3,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Image.network(
                    widget.game.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: isDark ? AppColors.darkSurface : AppColors.cream,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.game.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'EGP ${widget.game.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.darkPurple : AppColors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${widget.game.playersLabel} Players • Age ${widget.game.minAge}+ • ${widget.game.playtime}',
                style: TextStyle(color: bodyColor),
              ),
              const SizedBox(height: 20),
              Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.game.description,
                style: TextStyle(fontSize: 15, color: bodyColor),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _handleAddToCart,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: brutBox(
                    isDark: isDark,
                    color: _isAdded
                        ? (isDark ? AppColors.darkPurple : AppColors.purple)
                        : (isDark ? AppColors.darkLime : AppColors.lime),
                    radius: 16,
                    borderColor: _isAdded
                        ? (isDark ? AppColors.darkLime : AppColors.lime)
                        : (isDark ? AppColors.darkLime : AppColors.charcoal),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _isAdded
                            ? Icon(
                                Icons.check_circle,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : Colors.white,
                                key: const ValueKey('check'),
                              )
                            : Icon(
                                Icons.add_shopping_cart,
                                color: isDark
                                    ? AppColors.darkBackground
                                    : AppColors.charcoal,
                                key: const ValueKey('cart'),
                              ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _isAdded ? 'ADDED TO CART!' : 'ADD TO CART',
                          key: ValueKey(_isAdded),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: _isAdded
                                ? (isDark
                                    ? AppColors.darkTextPrimary
                                    : Colors.white)
                                : (isDark
                                    ? AppColors.darkBackground
                                    : AppColors.charcoal),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}