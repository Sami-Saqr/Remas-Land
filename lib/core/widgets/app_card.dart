import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Shared elevated surface card with consistent corners and Figma shadows.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = AppSpacing.cardPaddingMd,
    this.borderRadius = AppRadii.radiusLg,
    this.color,
    this.shadows,
    this.border,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? color;
  final List<BoxShadow>? shadows;
  final BoxBorder? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final content = Padding(padding: padding, child: child);
    final effectiveBorder = border ??
        (context.isDarkMode ? Border.all(color: colors.border) : null);

    Widget surface = Material(
      color: color ?? colors.surface,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: content,
            ),
    );

    if (effectiveBorder != null) {
      surface = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: effectiveBorder,
        ),
        child: surface,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows ?? colors.cardShadow,
      ),
      child: surface,
    );
  }
}
