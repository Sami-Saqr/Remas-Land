import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Recent search history list and empty-state illustration shown on
/// [SearchScreen] before the user enters a query or selects a filter.
class SearchHistoryEmptyViewWidget extends StatelessWidget {
  const SearchHistoryEmptyViewWidget({
    required this.history,
    required this.onSelectTerm,
    required this.onRemoveTerm,
    super.key,
  });

  final List<String> history;
  final ValueChanged<String> onSelectTerm;
  final ValueChanged<String> onRemoveTerm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        24,
        0,
        24,
        AppSpacing.navBarClearanceLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (history.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 16,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
                const SizedBox(width: 6),
                Text(
                  isArabic ? 'سجل البحث' : 'History',
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? colors.inkSecondary
                        : AppColors.authGreen300,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in history)
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.authGreen200.withValues(alpha: 0.6),
                      width: 0.7,
                    ),
                  ),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => onSelectTerm(item),
                  title: Text(
                    item,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                  ),
                  trailing: GestureDetector(
                    onTap: () => onRemoveTerm(item),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: isDark ? colors.inkMuted : AppColors.authGreen500,
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          Center(
            child: Image.asset(
              AppAssets.searchEmptyIllustration,
              height: 230,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 210,
              height: 46,
              child: ElevatedButton(
                onPressed: () => context.go(AppConstants.routeHome),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.authGreen500,
                  foregroundColor: AppColors.figmaBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.strings.exploreProductsCta,
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 13,
                    color: AppColors.figmaBg,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
