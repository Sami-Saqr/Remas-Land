import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/product_detail_bloc.dart';

/// Product detail screen with image, description, favorite/share,
/// weight selector, count stepper, pairing suggestions, and Add to Cart.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          ProductDetailBloc(ctx.read<CatalogRepository>())
            ..add(ProductDetailStarted(productId)),
      child: _ProductDetailView(productId: productId),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.productId});

  final String productId;

  static const List<({String label, double factor})> _weights = [
    (label: '250g', factor: 0.5),
    (label: '500g', factor: 1.0),
    (label: '1kg', factor: 1.85),
    (label: '2kg', factor: 3.5),
  ];

  void _addToCart(
    BuildContext context,
    ProductEntity product,
    int count,
    int selectedWeightIndex,
  ) {
    context.read<CartBloc>().add(CartItemAdded(product.id, quantity: count));
    final weightLabel = _weights[selectedWeightIndex].label;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added $count × ${product.name} ($weightLabel) to cart',
        ),
      ),
    );
  }

  void _shareProduct(BuildContext context, ProductEntity product) {
    final priceEgp =
        (product.pricePiasters / AppConstants.piastersPerEgp).round();
    Clipboard.setData(
      ClipboardData(
        text:
            'Check out ${product.name} ($priceEgp ${AppStrings.currencyCode}) on ${AppStrings.brandName}!',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Link for ${product.name} copied to share!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final favoriteIds = context.select(
      (CatalogBloc bloc) => bloc.state.favoriteIds,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            title: const Text(AppStrings.productDetailsTitle),
            actions: [
              if (product != null) ...[
                IconButton(
                  icon: Icon(
                    favoriteIds.contains(productId)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: favoriteIds.contains(productId)
                        ? AppColors.error
                        : AppColors.onPrimary,
                  ),
                  onPressed: () => context
                      .read<CatalogBloc>()
                      .add(CatalogFavoriteToggled(productId)),
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _shareProduct(context, product),
                ),
              ],
            ],
          ),
          body: switch (state.status) {
            ProductDetailStatus.initial || ProductDetailStatus.loading =>
              const AppLoadingView(),
            ProductDetailStatus.error => AppErrorView(
                onRetry: () => context
                    .read<ProductDetailBloc>()
                    .add(ProductDetailStarted(productId)),
              ),
            ProductDetailStatus.loaded => product == null
                ? const AppEmptyView(
                    title: AppStrings.productNotFoundTitle,
                    message: AppStrings.productNotFoundMessage,
                  )
                : _buildProductContent(
                    context: context,
                    product: product,
                    state: state,
                    allProducts: allProducts,
                    isDark: isDark,
                  ),
          },
        );
      },
    );
  }

  Widget _buildProductContent({
    required BuildContext context,
    required ProductEntity product,
    required ProductDetailState state,
    required List<ProductEntity> allProducts,
    required bool isDark,
  }) {
    final weightFactor = _weights[state.selectedWeightIndex].factor;
    final unitPriceEgp =
        ((product.pricePiasters / AppConstants.piastersPerEgp) * weightFactor)
            .round();
    final totalEgp = unitPriceEgp * state.count;
    final pairings = allProducts
        .where(
          (candidate) =>
              candidate.id != product.id && candidate.isPairingSuggestion,
        )
        .take(6)
        .toList();
    final fallbackPairings = pairings.isNotEmpty
        ? pairings
        : allProducts
            .where((candidate) => candidate.id != product.id)
            .take(6)
            .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: AppSpacing.cardPaddingLg,
            children: [
              ClipRRect(
                borderRadius: AppRadii.radiusXl,
                child: Container(
                  height: AppSpacing.productDetailHeroHeight,
                  width: double.infinity,
                  color: isDark
                      ? AppColors.darkSurfaceTint
                      : AppColors.surfaceTint,
                  child: AppProductImage(
                    imagePath: product.imageAsset,
                    fit: BoxFit.cover,
                    fallbackIconSize: 56,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: AppTypography.pageTitle),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${product.farmLabel} • ${product.unitLabel}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$unitPriceEgp ${AppStrings.currencyCode}',
                        style: AppTypography.pageTitle.copyWith(
                          color: isDark
                              ? AppColors.navTeal
                              : AppColors.primary,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: AppSpacing.iconSizeSm,
                            color: AppColors.accentAmber,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text(
                AppStrings.descriptionLabel,
                style: AppTypography.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                product.description.isNotEmpty
                    ? product.description
                    : product.subtitle,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.inkSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              const Text(
                AppStrings.selectWeightLabel,
                style: AppTypography.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: List.generate(_weights.length, (weightIndex) {
                  final selected = weightIndex == state.selectedWeightIndex;
                  return ChoiceChip(
                    label: Text(_weights[weightIndex].label),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: AppTypography.bodyCompact.copyWith(
                      color: selected
                          ? AppColors.onPrimary
                          : AppColors.inkPrimary,
                    ),
                    onSelected: (_) => context
                        .read<ProductDetailBloc>()
                        .add(ProductDetailWeightSelected(weightIndex)),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    AppStrings.quantityCountLabel,
                    style: AppTypography.sectionTitle,
                  ),
                  AppQuantityStepper(
                    quantity: state.count,
                    onDecrement: () => context
                        .read<ProductDetailBloc>()
                        .add(const ProductDetailCountDecremented()),
                    onIncrement: () => context
                        .read<ProductDetailBloc>()
                        .add(const ProductDetailCountIncremented()),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              if (fallbackPairings.isNotEmpty) ...[
                const Text(
                  AppStrings.frequentlyBoughtTogether,
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 164,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: fallbackPairings.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = fallbackPairings[index];
                      final itemPriceEgp =
                          (item.pricePiasters / AppConstants.piastersPerEgp)
                              .round();
                      return GestureDetector(
                        onTap: () => context.push(
                          AppConstants.productPath(item.id),
                        ),
                        child: Container(
                          width: 136,
                          padding: AppSpacing.cardPaddingSm,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.surface,
                            borderRadius: AppRadii.radiusLg,
                            boxShadow: AppShadows.shadowCard,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: AppRadii.radiusMd,
                                child: AppProductImage(
                                  imagePath: item.imageAsset,
                                  height: 82,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                item.name,
                                style: AppTypography.bodySemiBold
                                    .copyWith(fontSize: AppSpacing.md),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$itemPriceEgp ${AppStrings.currencyCode}',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  AddToCartButton(
                                    size: AppSpacing.stepperButtonSm,
                                    onTap: () {
                                      context
                                          .read<CartBloc>()
                                          .add(CartItemAdded(item.id));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${item.name} added to cart',
                                          ),
                                          duration:
                                              AppConstants.snackbarShortDuration,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            MediaQuery.paddingOf(context).bottom + AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            boxShadow: AppShadows.shadowHeader,
          ),
          child: SizedBox(
            height: AppSpacing.buttonHeightPrimary,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _addToCart(
                context,
                product,
                state.count,
                state.selectedWeightIndex,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.radiusButton,
                ),
              ),
              child: Text(
                'ADD TO CART • $totalEgp ${AppStrings.currencyCode}',
                style: AppTypography.primaryButton,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
