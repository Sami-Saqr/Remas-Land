import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';

/// Unified Figma brand header for Auth screens: cow mascot, Arabic calligraphy logo,
/// and optional title/subtitle block.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    this.title,
    this.subtitle,
    this.subtitleFontSize = 10,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final double subtitleFontSize;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.cowMascot,
          width: AppSpacing.authMascotWidth,
          height: AppSpacing.authMascotHeight,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: AppSpacing.md),
        Image.asset(
          AppAssets.remasLogoAuth,
          width: AppSpacing.authLogoWidth,
          height: AppSpacing.authLogoHeight,
          fit: BoxFit.contain,
          color: isDark ? AppColors.darkInkPrimary : null,
        ),
        if (title != null) ...[
          const SizedBox(height: AppSpacing.xxl),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: AppTypography.authTitle.copyWith(
              color: colors.authHeading,
            ),
          ),
        ],
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTypography.authMicro.copyWith(
              fontSize: subtitleFontSize,
              height: subtitleFontSize >= 12 ? 14 / 12 : 1.3,
              color: colors.authHeading,
            ),
          ),
        ],
      ],
    );
  }
}
