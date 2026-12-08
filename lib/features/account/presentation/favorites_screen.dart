import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Displays all products the user has marked as favorite.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.favoritesTitle),
      ),
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          if (state.status == CatalogStatus.error &&
              state.favoriteProducts.isEmpty) {
            return AppErrorView(
              onRetry: () =>
                  context.read<CatalogBloc>().add(const CatalogStarted()),
            );
          }
          if ((state.status == CatalogStatus.initial ||
                  state.status == CatalogStatus.loading) &&
              state.favoriteProducts.isEmpty) {
            return const AppLoadingView();
          }

          final products = state.favoriteProducts;
          if (products.isEmpty) {
            return AppEmptyView(
              title: strings.noFavoritesTitle,
              message: strings.noFavoritesMessage,
              actionLabel: strings.browseProductsCta,
              onAction: () => context.go(AppConstants.routeHome),
            );
          }

          return ListView.separated(
            padding: AppSpacing.cardPaddingLg,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = products[index];
              final name = product.localizedName(isArabic);
              final priceEgp =
                  (product.pricePiasters / AppConstants.piastersPerEgp).round();

              return AppCard(
                onTap: () => context.push(AppConstants.productPath(product.id)),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.radiusMd,
                      child: Container(
                        width: AppSpacing.productThumbXl,
                        height: AppSpacing.productThumbXl,
                        color: colors.surfaceTint,
                        child: AppProductImage(
                          imagePath: product.imageAsset,
                          width: AppSpacing.productThumbXl,
                          height: AppSpacing.productThumbXl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTypography.bodySemiBold.copyWith(
                              color: colors.inkPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            '${product.localizedFarmLabel(isArabic)} • ${product.localizedUnitLabel(isArabic)}',
                            style: AppTypography.caption.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$priceEgp ${strings.currencyCode}',
                            style: AppTypography.bodySemiBold.copyWith(
                              color: colors.accentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.favorite,
                            color: colors.error,
                          ),
                          onPressed: () => context
                              .read<CatalogBloc>()
                              .add(CatalogFavoriteToggled(product.id)),
                        ),
                        AddToCartButton(
                          size: 30,
                          onTap: () {
                            context
                                .read<CartBloc>()
                                .add(CartItemAdded(product.id));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.addedToCartMessage(name)),
                                duration: AppConstants.snackbarShortDuration,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
