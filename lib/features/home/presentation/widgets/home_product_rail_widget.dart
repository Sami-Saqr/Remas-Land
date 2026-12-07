import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Horizontal product rail for "Top Rated Items" matching Figma node 2:706.
class HomeProductRailSection extends StatelessWidget {
  const HomeProductRailSection({
    required this.title,
    required this.products,
    required this.onProductTap,
    required this.onSeeAll,
    this.showOfferBadge = false,
    this.showRating = false,
    super.key,
  });

  final String title;
  final List<ProductEntity> products;
  final void Function(ProductEntity) onProductTap;
  final VoidCallback onSeeAll;
  final bool showOfferBadge;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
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
        SizedBox(
          height: AppSpacing.productRailHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenHorizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = products[index];
              return _RailProductCard(
                product: product,
                onTap: () => onProductTap(product),
                onAddToCart: () {
                  context.read<CartBloc>().add(CartItemAdded(product.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        strings.addedToCartMessage(
                          product.localizedName(isArabic),
                        ),
                      ),
                      duration: AppConstants.snackbarShortDuration,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RailProductCard extends StatelessWidget {
  const _RailProductCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final priceEgp =
        (product.pricePiasters / AppConstants.piastersPerEgp).round();
    final colors = context.colors;
    final strings = context.strings;
    final isArabic = context.isArabic;

    final name = product.localizedName(isArabic);
    final desc = product.localizedDescription(isArabic);
    final unit = product.localizedUnitLabel(isArabic);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.productRailCardWidth,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusCard,
          boxShadow: colors.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: AppSpacing.iconSizeSm,
                  color: AppColors.accentAmber,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: AppTypography.caption.copyWith(
                    color: colors.inkPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: SizedBox(
                height: 76,
                child: AppProductImage(
                  imagePath: product.imageAsset,
                  height: 76,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Center(
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.inkPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Center(
              child: Text(
                desc.isNotEmpty ? desc : unit,
                textAlign: TextAlign.center,
                style: AppTypography.micro.copyWith(
                  fontSize: AppSpacing.compact,
                  color: colors.inkMuted,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '$priceEgp.',
                        style: AppTypography.bodySemiBold.copyWith(
                          color: AppColors.navTeal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text:
                            '${AppStrings.decimalZeroZero}${strings.shortCurrencySuffix}',
                        style: AppTypography.micro.copyWith(
                          fontSize: AppSpacing.compact,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navTeal,
                        ),
                      ),
                    ],
                  ),
                ),
                AddToCartButton(
                  onTap: onAddToCart,
                  size: 26,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
