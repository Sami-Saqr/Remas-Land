import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';

/// Figma Search Bar widget (node 165:3106) shared across Home, Offers, and
/// Top Rated screens.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    this.onTap,
    this.onFilterTap,
    this.horizontalPadding = AppSpacing.xxl,
    super.key,
  });

  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: InkWell(
        onTap: onTap ?? () => context.go(AppConstants.routeSearch),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? colors.authInputBg : AppColors.authGreen200Bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? colors.authInputBorder : AppColors.authGreen200,
              width: 0.7,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 22,
                color: isDark ? colors.inkSecondary : AppColors.authGreen300,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'search...',
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? colors.inkSecondary
                        : AppColors.authGreen300,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onFilterTap ??
                    () => context.go(
                          '${AppConstants.routeSearch}?filter=1',
                        ),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.filter_alt_outlined,
                    size: 22,
                    color: isDark
                        ? colors.inkSecondary
                        : AppColors.authGreen300,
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
