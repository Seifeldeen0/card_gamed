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

    final barBg = isDark ? AppColors.darkSurface : Colors.white;
    final topBorderColor =
        isDark ? AppColors.darkBorder : AppColors.charcoal;
    final dividerColor = isDark
        ? AppColors.darkBorder
        : AppColors.charcoal.withValues(alpha: 0.18);
    final indicatorColor =
        isDark ? AppColors.darkLime : AppColors.lime;
    final indicatorBorder =
        isDark ? AppColors.darkLime : AppColors.charcoal;

    const double barHeight = 68.0;
    const double pillHeight = 44.0;

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        border: Border(
          top: BorderSide(
            color: topBorderColor,
            width: isDark ? 1.5 : 2.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: barHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / 3;
              final pillWidth = tabWidth - 28;

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle vertical dividers separating the 3 equal columns
                  Row(
                    children: [
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1.5,
                        height: 28,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1.5,
                        height: 28,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ),

                  // Shared Slide & Squash active indicator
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
                          // Elongate horizontally while sliding across columns
                          final phase = math.sin((t / 0.45) * math.pi);
                          stretchX = 1.0 + (0.30 * distance * phase);
                          squashY = 1.0 - (0.14 * phase);
                        } else if (t < 0.85) {
                          // Elastic impact squash when landing on target tab
                          final phase =
                              math.sin(((t - 0.45) / 0.40) * math.pi);
                          stretchX = 1.0 - (0.10 * phase);
                          squashY = 1.0 + (0.08 * phase);
                        }
                      }

                      final leftOffset = (currentPos * tabWidth) +
                          (tabWidth - pillWidth) / 2;

                      return Positioned(
                        left: leftOffset,
                        top: (barHeight - pillHeight) / 2,
                        width: pillWidth,
                        height: pillHeight,
                        child: Transform.scale(
                          scaleX: stretchX,
                          scaleY: squashY,
                          child: Container(
                            decoration: brutBox(
                              isDark: isDark,
                              color: indicatorColor,
                              borderColor: indicatorBorder,
                              radius: 14,
                              borderWidth: 2,
                              shadowOffset: const Offset(2, 2),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // 3 Equal Interactive Columns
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
    final activeIconColor =
        isDark ? AppColors.darkBackground : AppColors.charcoal;
    final inactiveIconColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.65);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 26,
                  color: isSelected ? activeIconColor : inactiveIconColor,
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -6,
                  right: -10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkPink : AppColors.pink,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.charcoal,
                        width: 1.5,
                      ),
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
