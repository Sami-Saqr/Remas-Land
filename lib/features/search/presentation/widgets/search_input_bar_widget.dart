import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Rounded search input bar with clear and filter triggers used on
/// [SearchScreen].
class SearchInputBarWidget extends StatelessWidget {
  const SearchInputBarWidget({
    required this.controller,
    required this.hasActiveFilters,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onOpenFilters,
    super.key,
  });

  final TextEditingController controller;
  final bool hasActiveFilters;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: isArabic ? 'ابحث...' : 'search...',
                  hintStyle: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? colors.inkSecondary
                        : AppColors.authGreen300,
                  ),
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: isDark ? colors.inkMuted : AppColors.authGreen300,
                  ),
                ),
              ),
            GestureDetector(
              onTap: onOpenFilters,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.filter_alt_outlined,
                  size: 22,
                  color: hasActiveFilters
                      ? AppColors.authGreen500
                      : (isDark ? colors.inkSecondary : AppColors.authGreen300),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
