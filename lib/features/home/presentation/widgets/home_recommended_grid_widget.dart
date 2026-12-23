import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// "Recommended For You" list matching Figma node 147:688:
/// #E6EAEC row card, 65x65 rounded image, title + short description,
/// price + chevron on right.
class HomeRecommendedGridSection extends StatelessWidget {
  const HomeRecommendedGridSection({
    required this.products,
    required this.onProductTap,
    required this.onSeeAll,
    super.key,
  });

  final List<ProductEntity> products;
  final void Function(ProductEntity) onProductTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final items = products.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.recommendedForYouTitle,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen300,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  strings.seeAll,
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.authGreen200,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final product = items[index];
            final priceText =
                '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${strings.currencyCode}';
            final desc = product.localizedDescription(isArabic);

            return GestureDetector(
              onTap: () => onProductTap(product),
              child: Container(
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
                        width: 65,
                        height: 65,
                        child: AppProductImage(
                          imagePath: product.imageAsset,
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.localizedName(isArabic),
                            style: AppTypography.bodySemiBold.copyWith(
                              fontSize: 14,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            desc.isNotEmpty
                                ? desc
                                : product.localizedUnitLabel(isArabic),
                            style: AppTypography.micro.copyWith(
                              fontSize: 9,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen500,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          priceText,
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
                          isArabic
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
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
            );
          },
        ),
      ],
    );
  }
}
