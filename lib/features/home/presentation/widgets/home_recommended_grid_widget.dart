import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// "Recommended For You" horizontal card list matching Figma node 2:550.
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
    final isArabic = context.isArabic;
    final items = products.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.recommendedForYouTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    fontSize: AppSpacing.lg,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.seeAll,
                      style: AppTypography.caption.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      Icons.chevron_right,
                      size: AppSpacing.iconSizeSm,
                      color: colors.inkMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListView.separated(
          padding: AppSpacing.screenHorizontal,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final product = items[index];
            final priceEgp =
                (product.pricePiasters / AppConstants.piastersPerEgp).round();

            return GestureDetector(
              onTap: () => onProductTap(product),
              child: Container(
                height: AppSpacing.recommendedCardHeight,
                padding: const EdgeInsets.all(AppSpacing.compact),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.radiusCompact,
                  border: context.isDarkMode
                      ? Border.all(color: colors.border)
                      : null,
                  boxShadow: context.isDarkMode
                      ? colors.cardShadow
                      : AppShadows.shadowRecommended,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.radiusCompact,
                      child: Container(
                        width: AppSpacing.productThumbLg,
                        height: AppSpacing.productThumbLg,
                        color: colors.surfaceTint,
                        child: AppProductImage(
                          imagePath: product.imageAsset,
                          width: AppSpacing.productThumbLg,
                          height: AppSpacing.productThumbLg,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.localizedName(isArabic),
                            style: AppTypography.cardTitle.copyWith(
                              color: colors.inkPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            product.localizedUnitLabel(isArabic),
                            style: AppTypography.caption.copyWith(
                              color: colors.inkMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$priceEgp.',
                            style: AppTypography.pageTitle.copyWith(
                              color: colors.accentPrimary,
                            ),
                          ),
                          TextSpan(
                            text: AppStrings.decimalZeroZero,
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.accentPrimary,
                            ),
                          ),
                          TextSpan(
                            text: strings.shortCurrencySuffix,
                            style: AppTypography.pageTitle.copyWith(
                              color: colors.accentPrimary,
                            ),
                          ),
                        ],
                      ),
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
