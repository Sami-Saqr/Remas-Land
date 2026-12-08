import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// "Most Sold" horizontal scrollable product cards with Remas images — Main.png.
class HomeMostSoldSection extends StatelessWidget {
  const HomeMostSoldSection({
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.mostSoldTitle,
                  style: AppTypography.sectionTitle.copyWith(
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
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: colors.inkSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenHorizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = products[index];
              return _MostSoldCard(
                product: product,
                onTap: () => onProductTap(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MostSoldCard extends StatelessWidget {
  const _MostSoldCard({required this.product, required this.onTap});

  final ProductEntity product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final priceEgp =
        (product.pricePiasters / AppConstants.piastersPerEgp).round();
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: context.isDarkMode ? Border.all(color: colors.border) : null,
          boxShadow: colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: AppRadii.radiusMd,
              child: Container(
                height: 98,
                width: double.infinity,
                color: colors.surfaceTint,
                child: Image.asset(
                  product.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.local_grocery_store_outlined,
                    color: colors.accentPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.localizedName(isArabic),
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 13,
                color: colors.inkPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    strings.startingLabel,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: colors.inkSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '$priceEgp ${strings.currencyCode}',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: AppSpacing.md,
                    color: colors.accentPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
