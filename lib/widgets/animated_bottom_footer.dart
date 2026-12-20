import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_theme.dart';

class AnimatedBottomFooter extends StatefulWidget {
  const AnimatedBottomFooter({super.key});

  @override
  State<AnimatedBottomFooter> createState() => _AnimatedBottomFooterState();
}

class _AnimatedBottomFooterState extends State<AnimatedBottomFooter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _fromIndex = 0.0;
  double _toIndex = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final targetIndex = context.watch<NavigationProvider>().currentIndex;
    if (targetIndex.toDouble() != _toIndex) {
      _animateTo(targetIndex);
    }
  }

  void _animateTo(int newIndex) {
    final currentElastic =
        const ElasticOutCurve(0.78).transform(_controller.value);
    final currentVisualPos =
        ui.lerpDouble(_fromIndex, _toIndex, currentElastic) ?? _toIndex;

    _fromIndex = currentVisualPos;
    _toIndex = newIndex.toDouble();
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final cartCount = context.watch<CartProvider>().itemCount;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Floating pill container styling
    final capsuleColor = isDark ? AppColors.darkSurface : Colors.white;
    final capsuleBorder = isDark
        ? AppColors.darkBorder
        : const Color(0xFFE2E0DA);
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFD8D6D0);

    // Neo-brutalist active indicator colors & hard shadow
    final indicatorFill =
        isDark ? AppColors.darkLime : const Color(0xFFD9FF26);
    const indicatorBorderAndShadow = Color(0xFF1A1A1A);

    const double capsuleHeight = 68.0;
    const double tileHeight = 45.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 8, 32, 16),
        child: Container(
          height: capsuleHeight,
          decoration: BoxDecoration(
            color: capsuleColor,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: capsuleBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / 3;
              final tileWidth = math.min(58.0, tabWidth - 16);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Two thin light-grey vertical dividers
                  Row(
                    children: [
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1,
                        height: 24,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1,
                        height: 24,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ),

                  // Sliding & squashing neo-brutalist active indicator
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final t = _controller.value;
                      final elasticT =
                          const ElasticOutCurve(0.78).transform(t);
                      final currentPos =
                          ui.lerpDouble(_fromIndex, _toIndex, elasticT) ??
                              _toIndex;

                      final distance =
                          (_toIndex - _fromIndex).abs().clamp(1.0, 2.0);
                      double stretchX = 1.0;
                      double squashY = 1.0;

                      if (_controller.isAnimating) {
                        if (t < 0.45) {
                          final phase = math.sin((t / 0.45) * math.pi);
                          stretchX = 1.0 + (0.28 * distance * phase);
                          squashY = 1.0 - (0.14 * phase);
                        } else if (t < 0.85) {
                          final phase =
                              math.sin(((t - 0.45) / 0.40) * math.pi);
                          stretchX = 1.0 - (0.09 * phase);
                          squashY = 1.0 + (0.07 * phase);
                        }
                      }

                      final leftOffset = (currentPos * tabWidth) +
                          (tabWidth - tileWidth) / 2 -
                          1.5;

                      return Positioned(
                        left: leftOffset,
                        top: (capsuleHeight - tileHeight) / 2 - 1.5,
                        width: tileWidth,
                        height: tileHeight,
                        child: Transform.scale(
                          scaleX: stretchX,
                          scaleY: squashY,
                          child: Container(
                            decoration: BoxDecoration(
                              color: indicatorFill,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: indicatorBorderAndShadow,
                                width: 2.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: indicatorBorderAndShadow,
                                  offset: Offset(3.5, 3.5),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // 3 Equal Interactive Columns with Solid Filled Icons
                  Row(
                    children: [
                      _FooterTabItem(
                        icon: Icons.home_rounded,
                        isSelected: nav.currentIndex == 0,
                        isDark: isDark,
                        onTap: () => nav.setIndex(0),
                      ),
                      _FooterTabItem(
                        icon: Icons.shopping_bag_rounded,
                        isSelected: nav.currentIndex == 1,
                        isDark: isDark,
                        badgeCount: cartCount,
                        onTap: () => nav.setIndex(1),
                      ),
                      _FooterTabItem(
                        icon: Icons.account_circle_rounded,
                        isSelected: nav.currentIndex == 2,
                        isDark: isDark,
                        onTap: () => nav.setIndex(2),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FooterTabItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final bool isDark;
  final int badgeCount;
  final VoidCallback onTap;

  const _FooterTabItem({
    required this.icon,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    const activeIconColor = Color(0xFF1A1A1A);
    final inactiveIconColor =
        isDark ? AppColors.darkTextSecondary : const Color(0xFF6E6E6E);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 25,
                  color: isSelected ? activeIconColor : inactiveIconColor,
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -6,
                  right: -10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5.5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkPink : AppColors.pink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkBackground
                            : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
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
