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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                  AppStrings.recommendedForYouTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    fontSize: AppSpacing.lg,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkInkPrimary
                        : AppColors.inkPureBlack,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.seeAll,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkMuted50,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    const Icon(
                      Icons.chevron_right,
                      size: AppSpacing.iconSizeSm,
                      color: AppColors.inkMuted50,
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
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: AppRadii.radiusCompact,
                  boxShadow: AppShadows.shadowRecommended,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.radiusCompact,
                      child: Container(
                        width: AppSpacing.productThumbLg,
                        height: AppSpacing.productThumbLg,
                        color: AppColors.surfaceTint,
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
                            product.name,
                            style: AppTypography.cardTitle.copyWith(
                              color: isDark
                                  ? AppColors.darkInkPrimary
                                  : AppColors.inkPureBlack,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            product.unitLabel,
                            style: AppTypography.caption.copyWith(
                              color: isDark
                                  ? AppColors.darkInkSecondary
                                  : AppColors.inkMuted30,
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
                              color: isDark
                                  ? AppColors.navTeal
                                  : AppColors.primary,
                            ),
                          ),
                          TextSpan(
                            text: AppStrings.decimalZeroZero,
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.navTeal
                                  : AppColors.primary,
                            ),
                          ),
                          TextSpan(
                            text: AppStrings.shortCurrencySuffix,
                            style: AppTypography.pageTitle.copyWith(
                              color: isDark
                                  ? AppColors.navTeal
                                  : AppColors.primary,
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
