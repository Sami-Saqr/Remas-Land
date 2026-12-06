import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/category_products_bloc.dart';

/// Category & Brand Products storefront screen (route `/category/:slug`).
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          CategoryProductsBloc(ctx.read<CatalogRepository>())
            ..add(CategoryProductsStarted(slug)),
      child: _CategoryProductsView(slug: slug),
    );
  }
}

class _CategoryProductsView extends StatefulWidget {
  const _CategoryProductsView({required this.slug});

  final String slug;

  @override
  State<_CategoryProductsView> createState() => _CategoryProductsViewState();
}

class _CategoryProductsViewState extends State<_CategoryProductsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTitle(String slug) {
    if (slug == AppConstants.categorySlugAll) {
      return AppStrings.allProductsTitle;
    }
    if (slug == AppConstants.categorySlugOffers) {
      return AppStrings.specialOffersTitle;
    }
    final cleanTitle = slug.replaceFirst('brand-', '').replaceAll('-', ' ');
    if (cleanTitle.isEmpty) return AppStrings.productsTitle;
    return cleanTitle
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? ''
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final favIds = context.select((CatalogBloc bloc) => bloc.state.favoriteIds);
    final cartItems = context.select(
      (CartBloc bloc) => bloc.state.summary?.items ?? const [],
    );
    final qtyById = {
      for (final item in cartItems) item.product.id: item.quantity,
    };

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.navNavy,
        foregroundColor: AppColors.onPrimary,
        title: Text(_formatTitle(widget.slug)),
        actions: [
          IconButton(
            onPressed: () => context.go(AppConstants.routeCart),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: BlocBuilder<CategoryProductsBloc, CategoryProductsState>(
        builder: (context, state) {
          if (state.status == CategoryProductsStatus.error) {
            return AppErrorView(
              onRetry: () => context
                  .read<CategoryProductsBloc>()
                  .add(CategoryProductsStarted(widget.slug)),
            );
          }
          if (state.status == CategoryProductsStatus.initial ||
              state.status == CategoryProductsStatus.loading) {
            return const AppLoadingView();
          }

          final filtered = state.filteredProducts;
          return Column(
            children: [
              const _RemasDairyInfoBanner(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: AppSearchField(
                  controller: _searchController,
                  hintText: AppStrings.searchInCategoryPlaceholder,
                  onChanged: (value) => context
                      .read<CategoryProductsBloc>()
                      .add(CategoryProductsSearchChanged(value)),
                  onClear: () {
                    _searchController.clear();
                    context
                        .read<CategoryProductsBloc>()
                        .add(const CategoryProductsSearchChanged(''));
                  },
                ),
              ),
              SizedBox(
                height: AppSpacing.chipBarHeight,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: AppSpacing.screenHorizontal,
                  children: const [
                    AppStrings.filterAll,
                    AppStrings.filterOnSale,
                    AppStrings.filterPopular,
                  ].map((chip) {
                    final selected = state.selectedFilter == chip;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(chip),
                        selected: selected,
                        selectedColor: AppColors.navNavy,
                        labelStyle: AppTypography.caption.copyWith(
                          color: selected
                              ? AppColors.onPrimary
                              : AppColors.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => context
                            .read<CategoryProductsBloc>()
                            .add(CategoryProductsFilterChanged(chip)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: filtered.isEmpty
                    ? AppEmptyView(
                        actionLabel: AppStrings.clear,
                        onAction: () {
                          _searchController.clear();
                          context
                              .read<CategoryProductsBloc>()
                              .add(const CategoryProductsFiltersCleared());
                        },
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          AppSpacing.navBarClearance,
                        ),
                        itemCount: filtered.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: AppSpacing.md,
                              mainAxisSpacing: AppSpacing.md,
                              childAspectRatio: 0.72,
                            ),
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          final isFavorite = favIds.contains(product.id);
                          final cartQuantity = qtyById[product.id] ?? 0;
                          return _ProductGridCard(
                            product: product,
                            isFavorite: isFavorite,
                            cartQuantity: cartQuantity,
                            onTap: () => context.push(
                              AppConstants.productPath(product.id),
                            ),
                            onToggleFav: () => context
                                .read<CatalogBloc>()
                                .add(CatalogFavoriteToggled(product.id)),
                            onAddToCart: () => context
                                .read<CartBloc>()
                                .add(CartItemAdded(product.id)),
                            onDecrement: () => context.read<CartBloc>().add(
                                  CartItemQuantityUpdated(
                                    product.id,
                                    cartQuantity - 1,
                                  ),
                                ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RemasDairyInfoBanner extends StatelessWidget {
  const _RemasDairyInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadii.radiusLg,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.categoryBannerGradientEnd],
        ),
        boxShadow: AppShadows.shadowCard,
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.productThumbMd,
            height: AppSpacing.productThumbMd,
            padding: const EdgeInsets.all(AppSpacing.tight),
            decoration: const BoxDecoration(
              color: AppColors.overlayWhite15,
              borderRadius: AppRadii.radiusMd,
            ),
            child: Image.asset(AppAssets.cowMascot, fit: BoxFit.contain),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.dairyTagline,
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppStrings.dairyDescriptionBanner,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.onPrimaryMuted,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({
    required this.product,
    required this.isFavorite,
    required this.cartQuantity,
    required this.onTap,
    required this.onToggleFav,
    required this.onAddToCart,
    required this.onDecrement,
  });

  final ProductEntity product;
  final bool isFavorite;
  final int cartQuantity;
  final VoidCallback onTap;
  final VoidCallback onToggleFav;
  final VoidCallback onAddToCart;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.radiusLg,
          boxShadow: AppShadows.shadowCard,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: AppRadii.radiusMd,
                    child: Container(
                      width: double.infinity,
                      color: AppColors.surfaceTint,
                      child: AppProductImage(
                        imagePath: product.imageAsset,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (product.badgeText != null)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: AppBadge(label: product.badgeText!, pill: true),
                    ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onToggleFav,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.surface,
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isFavorite
                              ? AppColors.error
                              : AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.name,
              style: AppTypography.bodyCompact,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppPriceText(
                    pricePiasters: product.pricePiasters,
                    originalPricePiasters: product.originalPricePiasters,
                    fontSize: 13,
                  ),
                ),
                if (cartQuantity > 0)
                  AppQuantityStepper(
                    quantity: cartQuantity,
                    onDecrement: onDecrement,
                    onIncrement: onAddToCart,
                  )
                else
                  AddToCartButton(
                    onTap: onAddToCart,
                    feedbackLabel: 'Added ${product.name} to cart',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
