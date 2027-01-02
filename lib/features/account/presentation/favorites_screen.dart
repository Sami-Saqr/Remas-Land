import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Favorites screen matching Figma nodes 221:5525 (filled 2-col grid) and
/// 221:5777 (empty heart state).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            Expanded(
              child: BlocBuilder<CatalogBloc, CatalogState>(
                builder: (context, state) {
                  if (state.status == CatalogStatus.error &&
                      state.favoriteProducts.isEmpty) {
                    return AppErrorView(
                      onRetry: () => context.read<CatalogBloc>().add(
                        const CatalogStarted(),
                      ),
                    );
                  }
                  if ((state.status == CatalogStatus.initial ||
                          state.status == CatalogStatus.loading) &&
                      state.favoriteProducts.isEmpty) {
                    return const AppLoadingView();
                  }

                  final products = state.favoriteProducts;
                  if (products.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                size: 84,
                                color: isDark
                                    ? colors.surfaceTint
                                    : AppColors.emptyFavoriteHeart,
                              ),
                              PositionedDirectional(
                                end: -2,
                                top: 2,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: AppColors.emptyFavoritePlus,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isArabic ? 'فارغة' : 'Empty',
                            style: AppTypography.sectionTitle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.inkPureBlack,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isArabic
                                ? 'لم تقم بإضافة أي منتجات إلى المفضلة بعد'
                                : "You didn't add any favorite items",
                            style: AppTypography.caption.copyWith(
                              fontSize: 12,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen300,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () =>
                                  context.go(AppConstants.routeHome),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.authGreen500,
                                foregroundColor: AppColors.figmaBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                strings.exploreProductsCta,
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 14,
                                  color: AppColors.figmaBg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 36),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final name = product.localizedName(isArabic);
                      final desc = product.localizedDescription(isArabic);
                      final priceText =
                          '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${strings.currencyCode}';

                      return RepaintBoundary(
                        key: ValueKey(product.id),
                        child: GestureDetector(
                          onTap: () => context.push(
                            AppConstants.productPath(product.id),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.surface
                                  : AppColors.figmaCardBg,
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
                                        onTap: () =>
                                            context.read<CatalogBloc>().add(
                                              CatalogFavoriteToggled(
                                                product.id,
                                              ),
                                            ),
                                        child: Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: AppColors.authGreen500
                                                .withValues(alpha: 0.25),
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            Icons.favorite_rounded,
                                            size: 14,
                                            color: AppColors.authForgotRed,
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
                                    fontSize: 14,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.authGreen500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Expanded(
                                  child: Text(
                                    desc.isNotEmpty
                                        ? desc
                                        : product.localizedUnitLabel(isArabic),
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.micro.copyWith(
                                      fontSize: 8.5,
                                      color: isDark
                                          ? colors.inkMuted
                                          : AppColors.authGreen500,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                    GestureDetector(
                                      onTap: () {
                                        FlyToCartAnimator.fly(
                                          context,
                                          imageAsset: product.imageAsset,
                                        );
                                        context.read<CartBloc>().add(
                                          CartItemAdded(product.id),
                                        );
                                        AppTopToast.show(
                                          context,
                                          message: strings.addedToCartMessage(
                                            name,
                                          ),
                                          icon: Icons
                                              .shopping_cart_checkout_rounded,
                                        );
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
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
