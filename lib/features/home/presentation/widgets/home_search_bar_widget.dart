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
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: AppSpacing.screenHorizontal,
      child: InkWell(
        onTap: () => context.push(AppConstants.routeSearch),
        borderRadius: AppRadii.radiusPill,
        child: Container(
          height: AppSpacing.searchBarHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surfaceTint,
            borderRadius: AppRadii.radiusPill,
            border: isDark ? Border.all(color: colors.border) : null,
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                AppAssets.iconSearchInput,
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(
                  colors.inkMuted,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TypewriterHintText(
                  phrases: context.strings.searchAnimatedHints,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkMuted,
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
