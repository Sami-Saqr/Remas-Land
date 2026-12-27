import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Categories screen matching Figma node 235:2883.
///
/// Displays horizontal category image strip, sub-filter chips, and 2-column
/// product grid. Also reused by [CategoryProductsScreen] for `/category/:slug`.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({this.initialCategoryId, super.key});

  final String? initialCategoryId;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  static const List<String> _subFilters = [
    'All',
    'Full Fat',
    'Low fat',
    'Flavored',
    'Rayeb',
  ];

  String? _selectedCategoryId;
  String _selectedSubFilter = 'All';

  @override
  void initState() {
    super.initState();
    final initId = widget.initialCategoryId;
    if (initId != null &&
        initId.isNotEmpty &&
        initId != AppConstants.categorySlugAll &&
        initId != AppConstants.categorySlugOffers) {
      _selectedCategoryId = initId;
    }
  }

  List<ProductEntity> _filterProducts(
    List<ProductEntity> allProducts,
    List<CategoryEntity> categories,
  ) {
    var list = allProducts;

    final activeCatId = _selectedCategoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
    if (activeCatId != null &&
        widget.initialCategoryId != AppConstants.categorySlugAll) {
      final byCat = list.where((p) => p.categoryId == activeCatId).toList();
      if (byCat.isNotEmpty) {
        list = byCat;
      }
    }

    if (_selectedSubFilter != 'All') {
      final needle = _selectedSubFilter.toLowerCase();
      final refined = list.where((p) {
        final haystack =
            '${p.name} ${p.description} ${p.unitLabel}'.toLowerCase();
        return haystack.contains(needle);
      }).toList();
      if (refined.isNotEmpty) {
        list = refined;
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final strings = context.strings;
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
                      state.categories.isEmpty) {
                    return AppErrorView(
                      onRetry: () => context
                          .read<CatalogBloc>()
                          .add(const CatalogStarted()),
                    );
                  }
                  if ((state.status == CatalogStatus.initial ||
                          state.status == CatalogStatus.loading) &&
                      state.categories.isEmpty) {
                    return const AppLoadingView();
                  }

                  final categories = state.categories;
                  final activeCategoryId = _selectedCategoryId ??
                      (categories.isNotEmpty ? categories.first.id : null);
                  final products =
                      _filterProducts(state.allProducts, categories);

                  return CustomScrollView(
                    scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                    slivers: [
                      // Horizontal category image strip
                      if (categories.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              SizedBox(
                                height: 92,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 8,
                                  ),
                                  itemCount: categories.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 14),
                                  itemBuilder: (context, index) {
                                    final cat = categories[index];
                                    final isSelected =
                                        cat.id == activeCategoryId;
                                    return GestureDetector(
                                      onTap: () => setState(() {
                                        _selectedCategoryId = cat.id;
                                        _selectedSubFilter = 'All';
                                      }),
                                      child: SizedBox(
                                        width: 68,
                                        child: Column(
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? AppColors.authGreen500
                                                      : Colors.transparent,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Opacity(
                                                opacity:
                                                    isSelected ? 1.0 : 0.65,
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                  child: SizedBox(
                                                    width: 50,
                                                    height: 50,
                                                    child: AppProductImage(
                                                      imagePath: cat.imageAsset,
                                                      width: 50,
                                                      height: 50,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              cat.localizedName(isArabic),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: AppTypography.micro
                                                  .copyWith(
                                                fontSize: 9.5,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w400,
                                                color: isSelected
                                                    ? (isDark
                                                        ? colors.inkPrimary
                                                        : AppColors
                                                            .inkPureBlack)
                                                    : AppColors.authGreen300,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Divider(
                                height: 1,
                                color: AppColors.authGreen200
                                    .withValues(alpha: 0.4),
                              ),
                            ],
                          ),
                        ),

                      // Horizontal sub-filter chips
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 54,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 10,
                            ),
                            itemCount: _subFilters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final label = _subFilters[index];
                              final selected = _selectedSubFilter == label;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedSubFilter = label),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.authGreen500
                                        : (isDark
                                            ? colors.surface
                                            : AppColors.figmaCardBg),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    label,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: selected
                                          ? AppColors.figmaBg
                                          : (isDark
                                              ? colors.inkPrimary
                                              : AppColors.authGreen500),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // 2-column product grid
                      if (products.isEmpty)
                        const SliverFillRemaining(
                          child: AppEmptyView(),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.72,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = products[index];
                                return RepaintBoundary(
                                  key: ValueKey(product.id),
                                  child: _CategoryProductCard(
                                    product: product,
                                    onTap: () => context.push(
                                      AppConstants.productPath(product.id),
                                    ),
                                    onAddToCart: () {
                                      context
                                          .read<CartBloc>()
                                          .add(CartItemAdded(product.id));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            strings.addedToCartMessage(
                                              product.localizedName(isArabic),
                                            ),
                                          ),
                                          duration: AppConstants
                                              .snackbarShortDuration,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                              childCount: products.length,
                            ),
                          ),
                        ),

                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.navBarClearanceLg),
                      ),
                    ],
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

class _CategoryProductCard extends StatelessWidget {
  const _CategoryProductCard({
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
                  onTap: onAddToCart,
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
