import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/domain/search_repository.dart';
import 'package:remas_land/features/search/presentation/bloc/search_bloc.dart';
import 'package:remas_land/features/search/presentation/widgets/search_filter_sheet.dart';

/// Search screen matching Figma nodes 250:2625 (empty/history), 165:2822
/// (results grid + chips), and 250:2753 (filter bottom sheet).
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          SearchBloc(ctx.read<SearchRepository>())..add(const SearchStarted()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();
  final List<String> _history = ['زبادي', 'جبنة'];
  String _selectedChip = 'All';
  SearchFilterOptions _filter = const SearchFilterOptions();

  static const List<String> _quickChips = [
    'All',
    'Milk',
    'Rayeb',
    'Cheese',
    'Yogurt',
  ];

  String _chipLabel(String key, bool isAr) {
    if (!isAr) return key;
    return switch (key) {
      'All' => 'الكل',
      'Milk' => 'حليب',
      'Cheese' => 'أجبان',
      'Yogurt' => 'زبادي',
      'Rayeb' => 'رايب',
      _ => key,
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ProductEntity> _applyFilters(
    List<ProductEntity> raw,
    SearchFilterOptions opts,
  ) {
    var list = List<ProductEntity>.from(raw);
    final activeCat = opts.category ?? (_selectedChip == 'All' ? null : _selectedChip);
    if (activeCat != null) {
      final needle = activeCat.toLowerCase();
      list = list.where((p) {
        return p.name.toLowerCase().contains(needle) ||
            p.categoryId.toLowerCase().contains(needle) ||
            p.description.toLowerCase().contains(needle);
      }).toList();
    }
    if (opts.minPriceEgp != null) {
      final minPiasters = (opts.minPriceEgp! * AppConstants.piastersPerEgp).round();
      list = list.where((p) => p.pricePiasters >= minPiasters).toList();
    }
    if (opts.maxPriceEgp != null) {
      final maxPiasters = (opts.maxPriceEgp! * AppConstants.piastersPerEgp).round();
      list = list.where((p) => p.pricePiasters <= maxPiasters).toList();
    }
    switch (opts.sortBy) {
      case SearchSortOption.popular:
        list.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
      case SearchSortOption.priceLowToHigh:
        list.sort((a, b) => a.pricePiasters.compareTo(b.pricePiasters));
      case SearchSortOption.newest:
        list = list.reversed.toList();
    }
    return list;
  }

  Future<void> _openFilterSheet(List<ProductEntity> baseResults) async {
    FocusScope.of(context).unfocus();
    final updated = await showModalBottomSheet<SearchFilterOptions>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SearchFilterSheet(
        initial: _filter,
        resultCountCalculator: (opts) => _applyFilters(baseResults, opts).length,
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _filter = updated;
        if (updated.category != null) {
          _selectedChip = updated.category!;
        } else {
          _selectedChip = 'All';
        }
      });
    }
  }

  void _runSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    if (query.trim().isNotEmpty && !_history.contains(query.trim())) {
      setState(() => _history.insert(0, query.trim()));
    }
    context.read<SearchBloc>().add(SearchKeywordChanged(query));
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
        child: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) {
            final hasQuery =
                _controller.text.trim().isNotEmpty ||
                _filter.isActive ||
                _selectedChip != 'All';
            final filtered = _applyFilters(state.results, _filter);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppBrandHeader(),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.authInputBg
                          : AppColors.authGreen200Bg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? colors.authInputBorder
                            : AppColors.authGreen200,
                        width: 0.7,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 22,
                          color: isDark
                              ? colors.inkSecondary
                              : AppColors.authGreen300,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            onChanged: (value) {
                              setState(() {});
                              context
                                  .read<SearchBloc>()
                                  .add(SearchKeywordChanged(value));
                            },
                            onSubmitted: _runSearch,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: isArabic ? 'ابحث...' : 'search...',
                              hintStyle: AppTypography.caption.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? colors.inkSecondary
                                    : AppColors.authGreen300,
                              ),
                            ),
                          ),
                        ),
                        if (_controller.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _controller.clear();
                              setState(() {
                                _selectedChip = 'All';
                                _filter = const SearchFilterOptions();
                              });
                              context
                                  .read<SearchBloc>()
                                  .add(const SearchCleared());
                            },
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: isDark
                                    ? colors.inkMuted
                                    : AppColors.authGreen300,
                              ),
                            ),
                          ),
                        GestureDetector(
                          onTap: () => _openFilterSheet(state.results),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.filter_alt_outlined,
                              size: 22,
                              color: _filter.isActive
                                  ? AppColors.authGreen500
                                  : (isDark
                                      ? colors.inkSecondary
                                      : AppColors.authGreen300),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!hasQuery)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        24,
                        0,
                        24,
                        AppSpacing.navBarClearanceLg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_history.isNotEmpty) ...[
                            Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  size: 16,
                                  color: isDark
                                      ? colors.inkSecondary
                                      : AppColors.authGreen300,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isArabic ? 'سجل البحث' : 'History',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? colors.inkSecondary
                                        : AppColors.authGreen300,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final item in _history)
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.authGreen200
                                          .withValues(alpha: 0.6),
                                      width: 0.7,
                                    ),
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  onTap: () => _runSearch(item),
                                  title: Text(
                                    item,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 13,
                                      color: isDark
                                          ? colors.inkPrimary
                                          : AppColors.authGreen500,
                                    ),
                                  ),
                                  trailing: GestureDetector(
                                    onTap: () =>
                                        setState(() => _history.remove(item)),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: isDark
                                          ? colors.inkMuted
                                          : AppColors.authGreen500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                          const SizedBox(height: 24),
                          Center(
                            child: Image.asset(
                              AppAssets.searchEmptyIllustration,
                              height: 230,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: SizedBox(
                              width: 210,
                              height: 46,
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
                                    fontSize: 13,
                                    color: AppColors.figmaBg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _quickChips.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final label = _quickChips[index];
                        final selected = _selectedChip == label;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _selectedChip = label;
                            _filter = _filter.copyWith(
                              category: label == 'All' ? null : label,
                              clearCategory: label == 'All',
                            );
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                              _chipLabel(label, isArabic),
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
                  const SizedBox(height: 12),
                  Expanded(
                    child: switch (state.status) {
                      SearchStatus.initial || SearchStatus.loading =>
                        const AppLoadingView(),
                      SearchStatus.error => AppErrorView(
                          onRetry: () => context
                              .read<SearchBloc>()
                              .add(const SearchStarted()),
                        ),
                      SearchStatus.loaded => filtered.isEmpty
                          ? AppEmptyView(
                              actionLabel: strings.clear,
                              onAction: () {
                                _controller.clear();
                                setState(() {
                                  _selectedChip = 'All';
                                  _filter = const SearchFilterOptions();
                                });
                                context
                                    .read<SearchBloc>()
                                    .add(const SearchCleared());
                              },
                            )
                          : GridView.builder(
                              scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                0,
                                24,
                                AppSpacing.navBarClearanceLg,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.72,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final product = filtered[index];
                                return RepaintBoundary(
                                  key: ValueKey(product.id),
                                  child: _SearchGridCard(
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
                            ),
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SearchGridCard extends StatelessWidget {
  const _SearchGridCard({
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
