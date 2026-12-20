import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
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
  bool _isInitialized = false;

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
    if (!_isInitialized) {
      _fromIndex = targetIndex.toDouble();
      _toIndex = targetIndex.toDouble();
      _isInitialized = true;
    } else if (targetIndex.toDouble() != _toIndex) {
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

    final capsuleColor = isDark ? AppColors.darkSurface : Colors.white;
    final capsuleBorder = isDark
        ? AppColors.darkBorder
        : AppColors.charcoal.withValues(alpha: 0.12);
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.12);
    final activeTileColor = isDark ? AppColors.darkLime : AppColors.lime;
    final brutalBorderColor = isDark ? Colors.black : AppColors.charcoal;

    const double capsuleHeight = 64.0;
    const double tileHeight = 44.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 8, 32, 16),
        child: Container(
          height: capsuleHeight,
          decoration: BoxDecoration(
            color: capsuleColor,
            // Full stadium pill shape from Screenshot 1
            borderRadius: BorderRadius.circular(capsuleHeight / 2),
            border: Border.all(color: capsuleBorder, width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / 3;
              final tileWidth = math.min(66.0, tabWidth - 18);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle vertical dividers
                  Row(
                    children: [
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1,
                        height: 22,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                      Container(
                        width: 1,
                        height: 22,
                        color: dividerColor,
                      ),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                  // Sliding & squashing neo-brutalist active pill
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
                          (tabWidth - tileWidth) / 2;

                      return Positioned(
                        left: leftOffset,
                        top: (capsuleHeight - tileHeight) / 2 - 1,
                        width: tileWidth,
                        height: tileHeight,
                        child: Transform.scale(
                          scaleX: stretchX,
                          scaleY: squashY,
                          child: Container(
                            decoration: BoxDecoration(
                              color: activeTileColor,
                              borderRadius: BorderRadius.circular(14),
                              // Neo-brutalist border & hard offset shadow from Screenshot 2
                              border: Border.all(
                                color: brutalBorderColor,
                                width: 1.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: brutalBorderColor,
                                  offset: const Offset(2.5, 3.0),
                                  blurRadius: 0,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Solid filled icons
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
                scale: isSelected ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 24,
                  color: isSelected ? activeIconColor : inactiveIconColor,
                ),
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -5,
                  right: -9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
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
