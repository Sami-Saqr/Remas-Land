import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animator.dart';

/// Glassy floating pill bottom navigation bar matching Figma node 117:2272.
///
/// 4 tabs: Home, Search, Cart, Profile.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    this.cartItemCount = 0,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartItemCount;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    final tabs = [
      _GlassNavTab(
        branchIndex: 0,
        label: strings.navHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      _GlassNavTab(
        branchIndex: 1,
        label: strings.navSearch,
        icon: Icons.search_rounded,
        activeIcon: Icons.search_rounded,
      ),
      _GlassNavTab(
        branchIndex: 2,
        label: strings.navCart,
        icon: Icons.shopping_cart_outlined,
        activeIcon: Icons.shopping_cart_rounded,
        isCart: true,
      ),
      _GlassNavTab(
        branchIndex: 3,
        label: strings.navProfile,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    final glassBg = isDark
        ? AppColors.figmaNavGlassDark
        : AppColors.figmaNavGlassLight;
    final borderColor = isDark
        ? colors.border.withValues(alpha: 0.6)
        : AppColors.onPrimary.withValues(alpha: 0.65);
    final iconColor = isDark
        ? AppColors.darkInkPrimary
        : AppColors.authGreen500;
    final pillColor = isDark
        ? AppColors.darkSurfaceTint.withValues(alpha: 0.85)
        : AppColors.figmaNavActivePill;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        bottom: bottomPadding > 0 ? bottomPadding + 6 : AppSpacing.md,
      ),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.authGreen500.withValues(
                  alpha: isDark ? 0.35 : 0.12,
                ),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: glassBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: tabs.map((tab) {
                    final isSelected = tab.branchIndex == currentIndex;
                    return GestureDetector(
                      onTap: () => onTap(tab.branchIndex),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: AppConstants.indicatorAnimationDuration,
                        curve: Curves.easeOutCubic,
                        height: 34,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 12 : 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? pillColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _NavIconWithBadge(
                              key: tab.isCart
                                  ? FlyToCartAnimator.cartTargetKey
                                  : null,
                              icon: isSelected ? tab.activeIcon : tab.icon,
                              color: iconColor,
                              badgeCount: tab.isCart ? cartItemCount : 0,
                              listenToCartImpact: tab.isCart,
                            ),
                            AnimatedSize(
                              duration: AppConstants.indicatorAnimationDuration,
                              curve: Curves.easeOutCubic,
                              child: isSelected
                                  ? Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 6,
                                      ),
                                      child: Text(
                                        tab.label,
                                        style: AppTypography.micro.copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: iconColor,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavTab {
  const _GlassNavTab({
    required this.branchIndex,
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isCart = false,
  });

  final int branchIndex;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isCart;
}

class _NavIconWithBadge extends StatefulWidget {
  const _NavIconWithBadge({
    required this.icon,
    required this.color,
    this.badgeCount = 0,
    this.listenToCartImpact = false,
    super.key,
  });

  final IconData icon;
  final Color color;
  final int badgeCount;
  final bool listenToCartImpact;

  @override
  State<_NavIconWithBadge> createState() => _NavIconWithBadgeState();
}

class _NavIconWithBadgeState extends State<_NavIconWithBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _bounceController;
  Animation<double>? _bounceScale;

  @override
  void initState() {
    super.initState();
    if (widget.listenToCartImpact) {
      _bounceController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
      );
      _bounceScale = TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 1.0,
            end: 1.32,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 45,
        ),
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 1.32,
            end: 0.92,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 30,
        ),
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 0.92,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 25,
        ),
      ]).animate(_bounceController!);
      FlyToCartAnimator.cartImpactTick.addListener(_onCartImpact);
    }
  }

  void _onCartImpact() {
    _bounceController?.forward(from: 0);
  }

  @override
  void dispose() {
    if (widget.listenToCartImpact) {
      FlyToCartAnimator.cartImpactTick.removeListener(_onCartImpact);
      _bounceController?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(widget.icon, size: 22, color: widget.color),
        if (widget.badgeCount > 0)
          PositionedDirectional(
            end: -7,
            top: -5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: const BoxDecoration(
                color: AppColors.accentAmber,
                borderRadius: AppRadii.radiusPill,
              ),
              alignment: Alignment.center,
              child: Text(
                widget.badgeCount > 99 ? '99+' : '${widget.badgeCount}',
                style: AppTypography.overline.copyWith(
                  color: AppColors.onPrimary,
                  fontSize: 9,
                  height: 1.1,
                ),
              ),
            ),
          ),
      ],
    );

    if (_bounceScale == null) return content;
    return ScaleTransition(scale: _bounceScale!, child: content);
  }
}
