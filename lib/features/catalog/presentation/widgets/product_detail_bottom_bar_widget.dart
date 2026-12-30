import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Sticky bottom action bar for [ProductDetailScreen] with favorite toggle and
/// primary Add-to-Cart button.
class ProductDetailBottomBarWidget extends StatelessWidget {
  const ProductDetailBottomBarWidget({
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
    super.key,
  });

  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        10,
        24,
        MediaQuery.paddingOf(context).bottom + 14,
      ),
      color: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggleFavorite,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? colors.surface : AppColors.figmaCardBg,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 22,
                color: isFavorite
                    ? AppColors.authForgotRed
                    : (isDark ? colors.inkPrimary : AppColors.authGreen500),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onAddToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.authGreen500,
                  foregroundColor: AppColors.figmaBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.isArabic ? 'أضف للسلة' : 'Add To Cart',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 15,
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
