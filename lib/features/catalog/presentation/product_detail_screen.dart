import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
  static List<({String label, double multiplier})> _defaultSizesForProduct(
    ProductEntity product,
    bool isAr,
  ) {
    final cat = product.categoryId.toLowerCase();
    final text =
        '${product.name} ${product.nameAr} ${product.unitLabel} ${product.unitLabelAr}'
            .toLowerCase();

    final isLiquidDrink =
        cat == 'milk' ||
        text.contains('rayeb') ||
        text.contains('رايب') ||
        text.contains('milk') ||
        text.contains('حليب') ||
        text.contains('ml') ||
        text.contains('مل') ||
        text.contains('bottle') ||
        text.contains('زجاجة');

    if (isLiquidDrink) {
      if (text.contains('250') || text.contains('mini') || text.contains('ميني')) {
        return [
          (label: isAr ? '٢٥٠ مل' : '250 ml', multiplier: 1.0),
          (label: isAr ? '٥٠٠ مل' : '500 ml', multiplier: 1.8),
          (label: isAr ? '١ لتر' : '1L', multiplier: 3.2),
        ];
      }
      return [
        (label: isAr ? '٥٠٠ مل' : '500 ml', multiplier: 0.6),
        (label: isAr ? '١ لتر' : '1L', multiplier: 1.0),
        (label: isAr ? '٢ لتر' : '2L', multiplier: 1.85),
      ];
    }

    if (cat == 'yogurt') {
      return [
        (label: isAr ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
        (label: isAr ? 'عبوة ٤ أكواب' : '4-Pack', multiplier: 3.8),
        (label: isAr ? 'عبوة ٦ أكواب' : '6-Pack', multiplier: 5.5),
      ];
    }

    if (cat == 'desserts' || cat == 'ice-cream') {
      if (text.contains('jar') || text.contains('برطمان')) {
        return [
          (label: isAr ? '٣٥٠ جم' : '350g', multiplier: 1.0),
          (label: isAr ? '٥٠٠ جم' : '500g', multiplier: 1.35),
          (label: isAr ? '١ كجم' : '1 kg', multiplier: 2.5),
        ];
      }
      return [
        (label: isAr ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
        (label: isAr ? 'عبوتان' : '2-Pack', multiplier: 1.9),
        (label: isAr ? 'علبة عائلية' : 'Family Box', multiplier: 3.4),
      ];
    }

    // Cheese, butter, qishta, morta, spreads, salads, sauces -> weight units
    return [
      (label: isAr ? '٢٥٠ جم' : '250g', multiplier: 1.0),
      (label: isAr ? '٥٠٠ جم' : '500g', multiplier: 1.85),
      (label: isAr ? '١ كجم' : '1 kg', multiplier: 3.4),
    ];
  }

  int _selectedSizeIndex = 0;
  int _quantity = 1;

  void _addToCart(BuildContext context, ProductEntity product) {
    final strings = context.strings;
    final isArabic = context.isArabic;
    context
        .read<CartBloc>()
        .add(CartItemAdded(product.id, quantity: _quantity));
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
                    ProductDetailStatus.initial ||
                    ProductDetailStatus.loading when product == null =>
                      const AppLoadingView(),
                    ProductDetailStatus.error when product == null =>
                      AppErrorView(
                        onRetry: () => context
                            .read<ProductDetailBloc>()
                            .add(ProductDetailStarted(widget.productId)),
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
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      10,
                      24,
                      MediaQuery.paddingOf(context).bottom + 14,
                    ),
                    color: isDark ? colors.scaffoldBg : AppColors.figmaBg,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context
                              .read<CatalogBloc>()
                              .add(CatalogFavoriteToggled(widget.productId)),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.surface
                                  : AppColors.figmaCardBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 22,
                              color: isFavorite
                                  ? AppColors.authForgotRed
                                  : (isDark
                                      ? colors.inkPrimary
                                      : AppColors.authGreen500),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => _addToCart(context, product),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.authGreen500,
                                foregroundColor: AppColors.figmaBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                context.isArabic ? 'أضف للسلة' : 'Add To Cart',
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 15,
                                  color: AppColors.figmaBg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

    final defaultSizes = _defaultSizesForProduct(product, isArabic);
    final sizeLabels = variants.length > 1
        ? variants.map((v) => v.label).toList()
        : defaultSizes.map((s) => s.label).toList();
    final safeIdx = _selectedSizeIndex.clamp(0, sizeLabels.length - 1);

    final unitPiasters = variants.length > 1
        ? variants[safeIdx].pricePiasters
        : (product.pricePiasters * defaultSizes[safeIdx].multiplier).round();
    final currency = context.strings.currencyCode;
    final priceText =
        '${(unitPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} $currency';
    final desc = product.localizedDescription(isArabic);
    final recommended = allProducts
        .where((p) => p.id != product.id)
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
      children: [
        // Hero image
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
          desc.isNotEmpty
              ? desc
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
        // Price + Quantity stepper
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
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.authGreen300,
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_quantity > 1) setState(() => _quantity--);
                    },
                    child: Icon(
                      Icons.remove_rounded,
                      size: 16,
                      color:
                          isDark ? colors.inkPrimary : AppColors.authGreen500,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$_quantity',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color:
                            isDark ? colors.inkPrimary : AppColors.authGreen500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _quantity++),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color:
                          isDark ? colors.inkPrimary : AppColors.authGreen500,
                    ),
                  ),
                ],
              ),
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
        _ProductFactsCard(isArabic: isArabic),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.strings.recommendedForYouTitle,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen300,
                ),
              ),
              GestureDetector(
                onTap: () => context.push(AppConstants.routeTopRated),
                child: Text(
                  context.strings.seeAll,
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.authGreen200,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final rec in recommended) ...[
            GestureDetector(
              onTap: () => context.push(AppConstants.productPath(rec.id)),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? colors.surface : AppColors.figmaCardBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: AppProductImage(
                          imagePath: rec.imageAsset,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rec.localizedName(isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySemiBold.copyWith(
                              fontSize: 13.5,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rec.localizedDescription(isArabic).isNotEmpty
                                ? rec.localizedDescription(isArabic)
                                : rec.localizedUnitLabel(isArabic),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.micro.copyWith(
                              fontSize: 8.5,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(rec.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} $currency',
                          style: AppTypography.micro.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.figmaPriceInk,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: isDark
                              ? colors.inkSecondary
                              : AppColors.authGreen500,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _ProductFactsCard extends StatelessWidget {
  const _ProductFactsCard({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final borderColor = isDark ? colors.border : AppColors.authGreen200;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'الدهون' : 'Fat',
                  value: isArabic ? '٣٫٥٪' : '3.5%',
                  dividerColor: borderColor,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'البروتين' : 'Protein',
                  value: isArabic ? '٣٫٢٪' : '3.2%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'التخزين' : 'Storage',
                  value: isArabic ? '٢–٦°م' : '2 - 6 °c',
                  dividerColor: borderColor,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'المنشأ' : 'Origin',
                  value: isArabic ? 'مصر' : 'Egypt',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactCell extends StatelessWidget {
  const _FactCell({
    required this.label,
    required this.value,
    this.dividerColor,
  });

  final String label;
  final String value;
  final Color? dividerColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      padding: dividerColor != null
          ? const EdgeInsetsDirectional.only(end: 12)
          : EdgeInsets.zero,
      decoration: dividerColor != null
          ? BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: dividerColor!, width: 0.5),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.micro.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w400,
              color: isDark ? colors.inkMuted : AppColors.authGreen500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.bodySemiBold.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
            ),
          ),
        ],
      ),
    );
  }
}
