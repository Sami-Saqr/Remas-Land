/// Categories catalog screen displaying a horizontal category strip,
/// sub-filter chips, and a 2-column product grid.
///
/// State: [CatalogBloc] (categories & products), [CartBloc] (quick add).
/// Also reused by [CategoryProductsScreen] for `/category/:slug`.
library;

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
import 'package:remas_land/features/catalog/presentation/widgets/category_strip_widget.dart';

/// Categories screen matching Figma node 235:2883.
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

    final activeCatId =
        _selectedCategoryId ??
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
        final haystack = '${p.name} ${p.description} ${p.unitLabel}'
            .toLowerCase();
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
                      onRetry: () => context.read<CatalogBloc>().add(
                        const CatalogStarted(),
                      ),
                    );
                  }
                  if ((state.status == CatalogStatus.initial ||
                          state.status == CatalogStatus.loading) &&
                      state.categories.isEmpty) {
                    return const AppLoadingView();
                  }

                  final categories = state.categories;
                  final activeCategoryId =
                      _selectedCategoryId ??
                      (categories.isNotEmpty ? categories.first.id : null);
                  final products = _filterProducts(
                    state.allProducts,
                    categories,
                  );

                  return CustomScrollView(
                    scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                    slivers: [
                      if (categories.isNotEmpty)
                        SliverToBoxAdapter(
                          child: CategoryStripWidget(
                            categories: categories,
                            activeCategoryId: activeCategoryId,
                            onCategorySelected: (id) => setState(() {
                              _selectedCategoryId = id;
                              _selectedSubFilter = 'All';
                            }),
                          ),
                        ),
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
                      if (products.isEmpty)
                        const SliverFillRemaining(child: AppEmptyView())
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
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final product = products[index];
                              return RepaintBoundary(
                                key: ValueKey(product.id),
                                child: AppProductGridCard(
                                  product: product,
                                  onTap: () => context.push(
                                    AppConstants.productPath(product.id),
                                  ),
                                  onAddToCart: () {
                                    context.read<CartBloc>().add(
                                      CartItemAdded(product.id),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          strings.addedToCartMessage(
                                            product.localizedName(isArabic),
                                          ),
                                        ),
                                        duration:
                                            AppConstants.snackbarShortDuration,
                                      ),
                                    );
                                  },
                                ),
                              );
                            }, childCount: products.length),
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
