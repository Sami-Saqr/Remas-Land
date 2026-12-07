import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';

/// Unified brand header for Auth screens: cow mascot icon with Remas Land logo below.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    this.mascotSize = 132,
    this.logoHeight = 84,
    super.key,
  });

  final double mascotSize;
  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: mascotSize,
            height: mascotSize,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceTint : AppColors.primary,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(AppSpacing.compact),
            child: Image.asset(
              AppAssets.cowMascot,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Image.asset(
            AppAssets.remasLogoStacked,
            height: logoHeight,
            fit: BoxFit.contain,
            color: isDark ? AppColors.darkInkPrimary : null,
          ),
        ],
      ),
    );
  }
}
