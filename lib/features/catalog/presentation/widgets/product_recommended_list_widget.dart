import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// "Recommended for you" vertical product list shown at the bottom of
/// [ProductDetailScreen].
class ProductRecommendedListWidget extends StatelessWidget {
  const ProductRecommendedListWidget({
    required this.products,
    required this.isArabic,
    super.key,
  });

  final List<ProductEntity> products;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final isDark = context.isDarkMode;
    final currency = context.strings.currencyCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.strings.recommendedForYouTitle,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 14,
                color: isDark ? colors.inkPrimary : AppColors.authGreen300,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(AppConstants.routeTopRated),
              child: Text(
                context.strings.seeAll,
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.authGreen200,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final product in products)
          GestureDetector(
            onTap: () => context.push(AppConstants.productPath(product.id)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? colors.surface : AppColors.figmaCardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: AppProductImage(
                        imagePath: product.imageAsset,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.localizedName(isArabic),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 13.5,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.authGreen500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          product.localizedDescription(isArabic).isNotEmpty
                              ? product.localizedDescription(isArabic)
                              : product.localizedUnitLabel(isArabic),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.micro.copyWith(
                            fontSize: 8.5,
                            color: isDark
                                ? colors.inkMuted
                                : AppColors.authGreen500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} $currency',
                        style: AppTypography.micro.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.figmaPriceInk,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: isDark
                            ? colors.inkSecondary
                            : AppColors.authGreen500,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
