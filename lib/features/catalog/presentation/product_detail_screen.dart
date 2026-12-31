/// Product detail screen for viewing a single item's photos, sizes/variants,
/// nutrition facts, and recommended pairings, and adding it to the cart.
///
/// State: [ProductDetailBloc] (scoped per screen), [CatalogBloc] (favorites &
/// recommendations), [CartBloc] (add-to-cart).
/// Edit size logic in `product_size_resolver.dart` and sub-sections in
/// `features/catalog/presentation/widgets/`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/domain/product_variant_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/product_detail_bloc.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_detail_bottom_bar_widget.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_facts_card_widget.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_recommended_list_widget.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_size_resolver.dart';

/// Product detail screen matching Figma node 264:3272.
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

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.productId});

  final String productId;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  int? _selectedSizeIndex;
  int _quantity = 1;

  void _addToCart(BuildContext context, ProductEntity product) {
    final strings = context.strings;
    final isArabic = context.isArabic;
    context.read<CartBloc>().add(
      CartItemAdded(product.id, quantity: _quantity),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.addedToCartMessage(product.localizedName(isArabic)),
        ),
        duration: AppConstants.snackbarShortDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final isFavorite = context.select(
      (CatalogBloc bloc) => bloc.state.favoriteIds.contains(widget.productId),
    );

    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;

        return Scaffold(
          backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const AppBrandHeader(showBackButton: true),
                Expanded(
                  child: switch (state.status) {
                    ProductDetailStatus.initial || ProductDetailStatus.loading
                        when product == null =>
                      const AppLoadingView(),
                    ProductDetailStatus.error when product == null =>
                      AppErrorView(
                        onRetry: () => context.read<ProductDetailBloc>().add(
                          ProductDetailStarted(widget.productId),
                        ),
                      ),
                    _ when product == null => const AppEmptyView(),
                    _ => _buildBody(
                      context,
                      product: product,
                      variants: state.variants,
                      allProducts: allProducts,
                      isArabic: isArabic,
                    ),
                  },
                ),
                if (product != null)
                  ProductDetailBottomBarWidget(
                    isFavorite: isFavorite,
                    onToggleFavorite: () => context.read<CatalogBloc>().add(
                      CatalogFavoriteToggled(widget.productId),
                    ),
                    onAddToCart: () => _addToCart(context, product),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required ProductEntity product,
    required List<ProductVariantEntity> variants,
    required List<ProductEntity> allProducts,
    required bool isArabic,
  }) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final resolvedSizes = resolveProductSizes(product, isArabic: isArabic);
    final defaultSizes = resolvedSizes.options;
    final sizeLabels = variants.length > 1
        ? variants.map((v) => v.label).toList()
        : defaultSizes.map((s) => s.label).toList();
    final initialIdx = variants.length > 1 ? 0 : resolvedSizes.defaultIndex;
    final safeIdx = (_selectedSizeIndex ?? initialIdx).clamp(
      0,
      sizeLabels.length - 1,
    );

    final unitPiasters = variants.length > 1
        ? variants[safeIdx].pricePiasters
        : (product.pricePiasters * defaultSizes[safeIdx].multiplier).round();
    final totalPiasters = calculateDisplayedProductTotalPiasters(
      unitPricePiasters: unitPiasters,
      quantity: _quantity,
    );
    final currency = context.strings.currencyCode;
    final priceText =
        '${(totalPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} $currency';
    final description = product.localizedDescription(isArabic);
    final recommended = allProducts
        .where((p) => p.id != product.id)
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 175,
            width: double.infinity,
            child: AppProductImage(
              imagePath: product.imageAsset,
              height: 175,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          product.localizedName(isArabic),
          style: AppTypography.sectionTitle.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description.isNotEmpty
              ? description
              : (isArabic
                    ? 'استمتع بمنتجات ألبان طازجة عالية الجودة بطعم طبيعي لذيذ. مثالية لاحتياجاتك اليومية من الإفطار حتى أشهى وصفاتك.'
                    : 'Enjoy fresh, high-quality dairy with a naturally delicious taste. Perfect for your daily needs, from breakfast to your favorite recipes.'),
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            height: 1.45,
            color: isDark ? colors.inkSecondary : AppColors.authGreen300,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              priceText,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 14,
                color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
              ),
            ),
            _QuantityControl(
              quantity: _quantity,
              onDecrement: () {
                if (_quantity > 1) setState(() => _quantity--);
              },
              onIncrement: () => setState(() => _quantity++),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          isArabic ? 'الحجم' : 'Size',
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark ? colors.inkMuted : AppColors.authGreen400,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < sizeLabels.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _selectedSizeIndex = i),
                  child: Container(
                    height: 32,
                    constraints: const BoxConstraints(minWidth: 60),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: i == safeIdx
                          ? AppColors.authGreen500
                          : (isDark ? colors.surface : AppColors.figmaCardBg),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        sizeLabels[i],
                        maxLines: 1,
                        softWrap: false,
                        style: AppTypography.micro.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: i == safeIdx
                              ? AppColors.figmaCardBg
                              : (isDark
                                    ? colors.inkPrimary
                                    : AppColors.authGreen400),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          isArabic ? 'معلومات المنتج' : 'Product Facts',
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark ? colors.inkMuted : AppColors.authGreen400,
          ),
        ),
        const SizedBox(height: 6),
        ProductFactsCardWidget(isArabic: isArabic),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic
                  ? 'الإنتاج / يُفضّل استهلاكه قبل'
                  : 'Production / best before',
              style: AppTypography.micro.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: isDark ? colors.inkMuted : AppColors.authGreen200,
              ),
            ),
            Text(
              isArabic ? '٢٠–٢٧ ديسمبر ٢٠٢٦' : '20-27 Dec 2026',
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
              ),
            ),
          ],
        ),
        if (recommended.isNotEmpty) ...[
          const SizedBox(height: 18),
          ProductRecommendedListWidget(
            products: recommended,
            isArabic: isArabic,
          ),
        ],
      ],
    );
  }
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final iconColor = isDark ? colors.inkPrimary : AppColors.authGreen500;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.authGreen300, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: Icon(Icons.remove_rounded, size: 16, color: iconColor),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              '$quantity',
              style: AppTypography.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            child: Icon(Icons.add_rounded, size: 16, color: iconColor),
          ),
        ],
      ),
    );
  }
}
