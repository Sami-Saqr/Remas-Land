import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Horizontal product rail for "Top Rated Items" matching Figma node 147:647 /
/// 221:5674 (card bg #E6EAEC, 100x100 image with favorite heart, title, desc,
/// price + circular #012E45 "+" button).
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
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: context.isDarkMode
                      ? colors.inkPrimary
                      : AppColors.authGreen300,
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
        SizedBox(
          height: 224,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            scrollCacheExtent: const ScrollCacheExtent.pixels(400),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];
              return RepaintBoundary(
                key: ValueKey(product.id),
                child: _FigmaRailProductCard(
                  product: product,
                  onTap: () => onProductTap(product),
                  onAddToCart: () {
                    context.read<CartBloc>().add(CartItemAdded(product.id));
                    AppTopToast.show(
                      context,
                      message: strings.addedToCartMessage(
                        product.localizedName(isArabic),
                      ),
                      icon: Icons.shopping_cart_checkout_rounded,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FigmaRailProductCard extends StatelessWidget {
  const _FigmaRailProductCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final isFav = context.select(
      (CatalogBloc bloc) => bloc.state.favoriteIds.contains(product.id),
    );
    final priceText =
        '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${context.strings.currencyCode}';
    final name = product.localizedName(isArabic);
    final desc = product.localizedDescription(isArabic);
    final imageKey = GlobalKey();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 165,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : AppColors.figmaCardBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  key: imageKey,
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: AppProductImage(
                      imagePath: product.imageAsset,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: GestureDetector(
                    onTap: () => context.read<CatalogBloc>().add(
                      CatalogFavoriteToggled(product.id),
                    ),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.authGreen500.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 14,
                        color: isFav
                            ? AppColors.authForgotRed
                            : AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 13,
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
              ),
            ),
            const SizedBox(height: 3),
            Expanded(
              child: Text(
                desc.isNotEmpty ? desc : product.localizedUnitLabel(isArabic),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.micro.copyWith(
                  fontSize: 8.5,
                  color: isDark ? colors.inkMuted : AppColors.authGreen500,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  priceText,
                  style: AppTypography.micro.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    FlyToCartAnimator.fly(
                      context,
                      imageAsset: product.imageAsset,
                      sourceKey: imageKey,
                    );
                    onAddToCart();
                  },
                  child: Container(
                    width: 25,
                    height: 25,
                    decoration: const BoxDecoration(
                      color: AppColors.authGreen500,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.add_rounded,
                      size: 15,
                      color: AppColors.authGreen50,
                    ),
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
