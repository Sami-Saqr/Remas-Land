import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';

/// Top Rated Items screen matching Figma node 165:2734.
class TopRatedScreen extends StatelessWidget {
  const TopRatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final strings = context.strings;
    final isArabic = context.isArabic;

    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final sorted = [...allProducts]
      ..sort((a, b) => (b.rating ?? -1).compareTo(a.rating ?? -1));

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(500),
          slivers: [
            const SliverToBoxAdapter(
              child: AppBrandHeader(showBackButton: true),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 10, bottom: 12),
                child: HomeSearchBar(),
              ),
            ),
            if (sorted.isEmpty)
              SliverFillRemaining(
                child: AppEmptyView(
                  icon: Icons.star_outline_rounded,
                  title: isArabic
                      ? 'لا توجد منتجات أعلى تقييماً بعد'
                      : 'No top rated items yet',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = sorted[index];
                    return RepaintBoundary(
                      key: ValueKey(product.id),
                      child: _TopRatedProductCard(
                        product: product,
                        onTap: () =>
                            context.push(AppConstants.productPath(product.id)),
                        onAddToCart: () {
                          context.read<CartBloc>().add(
                            CartItemAdded(product.id),
                          );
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
                  }, childCount: sorted.length),
                ),
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.navBarClearanceLg),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopRatedProductCard extends StatelessWidget {
  const _TopRatedProductCard({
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
    final priceText =
        '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${context.strings.currencyCode}';
    final desc = product.localizedDescription(isArabic);
    final imageKey = GlobalKey();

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
            const SizedBox(height: 8),
            Text(
              product.localizedName(isArabic),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 14,
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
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
