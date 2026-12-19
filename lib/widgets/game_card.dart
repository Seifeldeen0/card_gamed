import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class GameCard extends StatefulWidget {
  final Game game;
  final VoidCallback onTap;

  const GameCard({super.key, required this.game, required this.onTap});

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()
            ..scaleByDouble(
              _isHovered ? 1.03 : 1.0,
              _isHovered ? 1.03 : 1.0,
              1.0,
              1.0,
            ),
          transformAlignment: Alignment.center,
          decoration: brutBox(
            isDark: isDark,
            color: isDark ? AppColors.darkSurface : Colors.white,
            shadowOffset:
                _isHovered ? const Offset(6, 6) : const Offset(4, 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  border: Border(
                    bottom: BorderSide(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.charcoal,
                      width: isDark ? 1.5 : 2.5,
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Image.network(
                    widget.game.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.cream,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.game.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.charcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'EGP ${widget.game.price.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.charcoal,
                          ),
                        ),
                        _AnimatedAddButton(game: widget.game),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedAddButton extends StatefulWidget {
  final Game game;
  const _AnimatedAddButton({required this.game});

  @override
  State<_AnimatedAddButton> createState() => _AnimatedAddButtonState();
}

class _AnimatedAddButtonState extends State<_AnimatedAddButton> {
  bool _isPressed = false;
  bool _showFloatingText = false;

  void _handleTap() {
    setState(() {
      _isPressed = false;
      _showFloatingText = true;
    });

    context.read<CartProvider>().add(widget.game);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showFloatingText = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => _handleTap(),
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: _isPressed ? 0.8 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: brutBox(
                isDark: isDark,
                color: isDark ? AppColors.darkLime : AppColors.lime,
                borderColor: isDark ? AppColors.darkLime : AppColors.charcoal,
                radius: 6,
                borderWidth: 2,
                shadowOffset: const Offset(1, 1),
              ),
              child: Icon(
                Icons.add,
                size: 16,
                color: isDark ? AppColors.darkBackground : AppColors.charcoal,
              ),
            ),
          ),
        ),
        if (_showFloatingText)
          Positioned(
            top: -10,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, -30 * value),
                  child: Opacity(
                    opacity: 1.0 - value,
                    child: Text(
                      '+1',
                      style: TextStyle(
                        color: isDark ? AppColors.darkLime : AppColors.purple,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        shadows: [
                          Shadow(
                            color: isDark
                                ? AppColors.darkBackground
                                : Colors.white,
                            blurRadius: 4,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
