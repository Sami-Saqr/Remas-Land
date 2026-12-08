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

  static const List<double> _weightFactors = [0.5, 1.0, 1.85, 3.5];

  void _addToCart(
    BuildContext context,
    ProductEntity product,
    int count,
    int selectedWeightIndex,
  ) {
    final strings = context.strings;
    final isArabic = context.isArabic;
    context.read<CartBloc>().add(CartItemAdded(product.id, quantity: count));
    final weightLabel = strings.weightLabels[selectedWeightIndex];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.addedCountWeightToCartMessage(
            count,
            product.localizedName(isArabic),
            weightLabel,
          ),
        ),
      ),
    );
  }

  void _shareProduct(BuildContext context, ProductEntity product) {
    final strings = context.strings;
    final isArabic = context.isArabic;
    final name = product.localizedName(isArabic);
    final priceEgp =
        (product.pricePiasters / AppConstants.piastersPerEgp).round();
    Clipboard.setData(
      ClipboardData(
        text: strings.shareProductMessage(
          name,
          '$priceEgp ${strings.currencyCode}',
        ),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.shareProductCopied(name))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final favoriteIds = context.select(
      (CatalogBloc bloc) => bloc.state.favoriteIds,
    );

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: colors.navBarBg,
            foregroundColor: AppColors.onPrimary,
            title: Text(strings.productDetailsTitle),
            actions: [
              if (product != null) ...[
                IconButton(
                  icon: Icon(
                    favoriteIds.contains(productId)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: favoriteIds.contains(productId)
                        ? colors.error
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
                ? AppEmptyView(
                    title: strings.productNotFoundTitle,
                    message: strings.productNotFoundMessage,
                  )
                : _buildProductContent(
                    context: context,
                    product: product,
                    state: state,
                    allProducts: allProducts,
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
  }) {
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;
    final weights = strings.weightLabels;

    final weightFactor = _weightFactors[state.selectedWeightIndex];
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

    final description = product.localizedDescription(isArabic);
    final subtitle = product.localizedSubtitle(isArabic);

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
                  color: colors.surfaceTint,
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
                        Text(
                          product.localizedName(isArabic),
                          style: AppTypography.pageTitle.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${product.localizedFarmLabel(isArabic)} • ${product.localizedUnitLabel(isArabic)}',
                          style: AppTypography.caption.copyWith(
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$unitPriceEgp ${strings.currencyCode}',
                        style: AppTypography.pageTitle.copyWith(
                          color: colors.accentPrimary,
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
                            style: AppTypography.caption.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                strings.descriptionLabel,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                description.isNotEmpty ? description : subtitle,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.inkSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Text(
                strings.selectWeightLabel,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: List.generate(weights.length, (weightIndex) {
                  final selected = weightIndex == state.selectedWeightIndex;
                  return ChoiceChip(
                    label: Text(weights[weightIndex]),
                    selected: selected,
                    selectedColor: colors.brandPrimary,
                    backgroundColor: colors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.transparent : colors.border,
                    ),
                    labelStyle: AppTypography.bodyCompact.copyWith(
                      color: selected ? AppColors.onPrimary : colors.inkPrimary,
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
                  Text(
                    strings.quantityCountLabel,
                    style: AppTypography.sectionTitle.copyWith(
                      color: colors.inkPrimary,
                    ),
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
                Text(
                  strings.frequentlyBoughtTogether,
                  style: AppTypography.sectionTitle.copyWith(
                    color: colors.inkPrimary,
                  ),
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
                      final itemName = item.localizedName(isArabic);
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
                            color: colors.surface,
                            borderRadius: AppRadii.radiusLg,
                            border: context.isDarkMode
                                ? Border.all(color: colors.border)
                                : null,
                            boxShadow: colors.cardShadow,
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
                                itemName,
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: AppSpacing.md,
                                  color: colors.inkPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$itemPriceEgp ${strings.currencyCode}',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.accentPrimary,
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
                                            strings.addedToCartMessage(itemName),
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
            color: colors.surface,
            border: context.isDarkMode
                ? Border(top: BorderSide(color: colors.border))
                : null,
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
                backgroundColor: colors.brandPrimary,
                foregroundColor: AppColors.onPrimary,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.radiusButton,
                ),
              ),
              child: Text(
                strings.addToCartWithPrice('$totalEgp ${strings.currencyCode}'),
                style: AppTypography.primaryButton,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
