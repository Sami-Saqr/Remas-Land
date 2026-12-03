import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_search_field.dart';

/// Pill-shaped Home search bar styled identically to [AppSearchField].
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: AppSpacing.screenHorizontal,
      child: InkWell(
        onTap: () => context.push(AppConstants.routeSearch),
        borderRadius: AppRadii.radiusPill,
        child: Container(
          height: AppSpacing.searchBarHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceTint : AppColors.surfaceTint,
            borderRadius: AppRadii.radiusPill,
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                AppAssets.iconSearchInput,
                width: 16,
                height: 16,
                colorFilter: isDark
                    ? const ColorFilter.mode(
                        AppColors.darkInkSecondary,
                        BlendMode.srcIn,
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TypewriterHintText(
                  phrases: AppStrings.searchAnimatedHints,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkInkSecondary
                        : AppColors.inkMuted,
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
