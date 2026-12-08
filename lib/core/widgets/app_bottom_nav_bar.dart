import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Curved bottom navigation bar with 5 tabs:
/// Home, Category, Cart, Chatbot, Profile.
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

  static const double _barHeight = 72;
  static const double _fabSize = 56;
  static const double _fabTopOffset = 28;
  static const double _horizontalPadding = AppSpacing.md;

  static List<_NavTabConfig> _buildTabs(AppStrings strings) => [
        _NavTabConfig(
          branchIndex: 0,
          label: strings.navHome,
          iconAsset: AppAssets.navHomeLine,
        ),
        _NavTabConfig(
          branchIndex: 1,
          label: strings.navCategory,
          iconAsset: AppAssets.navShop,
        ),
        _NavTabConfig(
          branchIndex: 2,
          label: strings.navCart,
          iconAsset: AppAssets.navCartLine,
          isCart: true,
        ),
        _NavTabConfig(
          branchIndex: 3,
          label: strings.navChatbot,
          iconData: Icons.smart_toy_outlined,
        ),
        _NavTabConfig(
          branchIndex: 4,
          label: strings.navProfile,
          iconAsset: AppAssets.navProfileBold,
        ),
      ];

  int _visualIndexForBranch(List<_NavTabConfig> tabs, int branchIndex) {
    final tabIndex = tabs.indexWhere((tab) => tab.branchIndex == branchIndex);
    return tabIndex >= 0 ? tabIndex : 0;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final tabs = _buildTabs(strings);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final totalHeight = _fabTopOffset + _barHeight + bottomPadding;
    final activeVisualIndex = _visualIndexForBranch(tabs, currentIndex);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final targetSlotIndex =
        isRtl ? (tabs.length - 1 - activeVisualIndex) : activeVisualIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final contentWidth = width - (_horizontalPadding * 2);
        final slotWidth = contentWidth / tabs.length;

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetSlotIndex.toDouble()),
          duration: AppConstants.indicatorAnimationDuration,
          curve: Curves.easeOutCubic,
          builder: (context, animatedPosition, _) {
            final notchCenterX =
                _horizontalPadding + slotWidth * (animatedPosition + 0.5);
            final activeTab = tabs[activeVisualIndex];

            return SizedBox(
              height: totalHeight,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _barHeight + bottomPadding,
                    child: CustomPaint(
                      painter: _CurvedNavBarPainter(
                        color: colors.navBarBg,
                        notchCenterX: notchCenterX,
                      ),
                    ),
                  ),
                  Positioned(
                    left: _horizontalPadding,
                    right: _horizontalPadding,
                    bottom: bottomPadding,
                    height: _barHeight,
                    child: Row(
                      children: List.generate(tabs.length, (tabIndex) {
                        final tab = tabs[tabIndex];
                        final isSelected = tabIndex == activeVisualIndex;
                        return Expanded(
                          child: _NavTabItem(
                            label: tab.label,
                            iconAsset: tab.iconAsset,
                            iconData: tab.iconData,
                            isSelected: isSelected,
                            badgeCount: tab.isCart ? cartItemCount : 0,
                            onTap: () => onTap(tab.branchIndex),
                          ),
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    left: notchCenterX - (_fabSize / 2),
                    top: 0,
                    child: GestureDetector(
                      onTap: () => onTap(activeTab.branchIndex),
                      child: Container(
                        width: _fabSize,
                        height: _fabSize,
                        decoration: BoxDecoration(
                          color: colors.navBarBg,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.shadowNav,
                        ),
                        alignment: Alignment.center,
                        child: _IconWithBadge(
                          iconAsset: activeTab.iconAsset,
                          iconData: activeTab.iconData,
                          color: AppColors.navTeal,
                          badgeCount: activeTab.isCart ? cartItemCount : 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _NavTabConfig {
  const _NavTabConfig({
    required this.branchIndex,
    required this.label,
    this.iconAsset,
    this.iconData,
    this.isCart = false,
  });

  final int branchIndex;
  final String label;
  final String? iconAsset;
  final IconData? iconData;
  final bool isCart;
}

class _CurvedNavBarPainter extends CustomPainter {
  const _CurvedNavBarPainter({
    required this.color,
    required this.notchCenterX,
  });

  final Color color;
  final double notchCenterX;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const notchHalfWidth = 44.0;
    const notchDepth = 34.0;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(notchCenterX - notchHalfWidth, 0)
      ..cubicTo(
        notchCenterX - notchHalfWidth * 0.55,
        0,
        notchCenterX - notchHalfWidth * 0.52,
        notchDepth,
        notchCenterX,
        notchDepth,
      )
      ..cubicTo(
        notchCenterX + notchHalfWidth * 0.52,
        notchDepth,
        notchCenterX + notchHalfWidth * 0.55,
        0,
        notchCenterX + notchHalfWidth,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedNavBarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.notchCenterX != notchCenterX;
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.iconAsset,
    this.iconData,
    this.badgeCount = 0,
  });

  final String label;
  final String? iconAsset;
  final IconData? iconData;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor = isSelected ? AppColors.navTeal : AppColors.onPrimary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusMd,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!isSelected)
              _IconWithBadge(
                iconAsset: iconAsset,
                iconData: iconData,
                color: AppColors.onPrimary,
                badgeCount: badgeCount,
              )
            else
              const SizedBox(height: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.overline.copyWith(
                color: labelColor,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                letterSpacing: 0,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({
    required this.color,
    this.iconAsset,
    this.iconData,
    this.badgeCount = 0,
  });

  final String? iconAsset;
  final IconData? iconData;
  final Color color;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (iconAsset != null)
          SvgPicture.asset(
            iconAsset!,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          )
        else
          Icon(iconData ?? Icons.circle, size: 24, color: color),
        if (badgeCount > 0)
          PositionedDirectional(
            end: -8,
            top: -4,
            child: Container(
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: const BoxDecoration(
                color: AppColors.accentAmber,
                borderRadius: AppRadii.radiusPill,
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: AppTypography.overline.copyWith(
                  color: AppColors.onPrimary,
                  height: 1.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
