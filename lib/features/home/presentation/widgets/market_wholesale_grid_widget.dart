import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// "Wholesale price list" 2-column grid matching Figma Market Home node 344:2535.
///
/// Each card shows a favorite button overlay, product title/description, an
/// interactive carton quantity stepper pill synced with [CartBloc], and price.
class MarketWholesaleGridSection extends StatelessWidget {
  const MarketWholesaleGridSection({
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.wholesalePriceListTitle,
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
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.66,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return RepaintBoundary(
                key: ValueKey('wholesale_${product.id}'),
                child: _WholesaleProductCard(
                  product: product,
                  onTap: () => onProductTap(product),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WholesaleProductCard extends StatelessWidget {
  const _WholesaleProductCard({
    required this.product,
    required this.onTap,
  });

  final ProductEntity product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    final isFav = context.select(
      (CatalogBloc bloc) => bloc.state.favoriteIds.contains(product.id),
    );
    final cartQty = context.select((CartBloc bloc) {
      final items = bloc.state.summary?.items ?? const [];
      for (final item in items) {
        if (item.product.id == product.id) return item.quantity;
      }
      return 0;
    });

    final name = product.localizedName(isArabic);
    final desc = product.localizedDescription(isArabic);
    final priceText =
        '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${strings.currencyCode}';

    final borderColor = isDark ? colors.border : AppColors.authGreen300;
    final primaryText = isDark ? colors.inkPrimary : AppColors.authGreen500;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                    onTap: () => context
                        .read<CatalogBloc>()
                        .add(CatalogFavoriteToggled(product.id)),
                    child: Container(
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        color: AppColors.authGreen500.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 15,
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
                fontSize: 13.5,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 4),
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
            const SizedBox(height: 8),
            // Carton quantity stepper pill matching Figma 344:4516
            Container(
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  _StepperIconBtn(
                    icon: Icons.remove_rounded,
                    color: cartQty > 0 ? primaryText : colors.inkMuted,
                    onTap: cartQty > 0
                        ? () => context.read<CartBloc>().add(
                              CartItemQuantityUpdated(product.id, cartQty - 1),
                            )
                        : null,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: cartQty == 0
                          ? () => context
                              .read<CartBloc>()
                              .add(CartItemAdded(product.id))
                          : null,
                      behavior: HitTestBehavior.opaque,
                      child: Text(
                        strings.cartonsCountLabel(cartQty),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.micro.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                    ),
                  ),
                  _StepperIconBtn(
                    icon: Icons.add_rounded,
                    color: primaryText,
                    onTap: () => context
                        .read<CartBloc>()
                        .add(CartItemAdded(product.id)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                priceText,
                style: AppTypography.micro.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperIconBtn extends StatelessWidget {
  const _StepperIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}
