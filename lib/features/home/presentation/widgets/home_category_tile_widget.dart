import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Interactive category grid tile that displays photography and crossfades to
/// the localized calligraphy label on hover or press/hold.
class CategoryHoverTileWidget extends StatefulWidget {
  const CategoryHoverTileWidget({
    required this.photoAsset,
    required this.labelAsset,
    required this.onTap,
    this.isPlainImage = false,
    super.key,
  });

  final String photoAsset;
  final String labelAsset;
  final VoidCallback onTap;
  final bool isPlainImage;

  @override
  State<CategoryHoverTileWidget> createState() =>
      _CategoryHoverTileWidgetState();
}

class _CategoryHoverTileWidgetState extends State<CategoryHoverTileWidget> {
  bool _showLabel = false;

  void _setShowLabel(bool value) {
    if (widget.isPlainImage || _showLabel == value) return;
    setState(() => _showLabel = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setShowLabel(true),
      onExit: (_) => _setShowLabel(false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _setShowLabel(true),
        onTapUp: (_) => _setShowLabel(false),
        onTapCancel: () => _setShowLabel(false),
        onLongPressStart: (_) => _setShowLabel(true),
        onLongPressEnd: (_) => _setShowLabel(false),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadii.radiusLg,
            border: context.isDarkMode
                ? Border.all(color: colors.border)
                : null,
            boxShadow: colors.xsShadow,
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: widget.isPlainImage
                  ? AppColors.surface
                  : colors.surfaceTint,
              borderRadius: AppRadii.radiusMd,
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.isPlainImage
                ? Image.asset(
                    widget.photoAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.local_offer_outlined,
                      color: colors.accentPrimary,
                    ),
                  )
                : AnimatedCrossFade(
                    duration: const Duration(milliseconds: 220),
                    firstCurve: Curves.easeOut,
                    secondCurve: Curves.easeIn,
                    crossFadeState: _showLabel
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    layoutBuilder: (topChild, topKey, bottomChild, bottomKey) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned.fill(key: bottomKey, child: bottomChild),
                          Positioned.fill(key: topKey, child: topChild),
                        ],
                      );
                    },
                    firstChild: Image.asset(
                      widget.photoAsset,
                      cacheWidth: 360,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.category_outlined,
                        color: colors.accentPrimary,
                      ),
                    ),
                    secondChild: Image.asset(
                      widget.labelAsset,
                      cacheWidth: 360,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.category_outlined,
                        color: colors.accentPrimary,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// "View More" / "عرض المزيد" tile shown in slot 7 of the consumer category grid.
class ExploreAllTileWidget extends StatelessWidget {
  const ExploreAllTileWidget({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surfaceTintStrong,
          borderRadius: AppRadii.radiusLg,
          boxShadow: colors.xsShadow,
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.radiusMd,
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  AppAssets.exploreGridDots,
                  width: 19,
                  height: 19,
                  colorFilter: context.isDarkMode
                      ? ColorFilter.mode(colors.accentPrimary, BlendMode.srcIn)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.strings.viewMore,
              style: AppTypography.overline.copyWith(
                color: colors.accentPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: AppSpacing.none,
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
