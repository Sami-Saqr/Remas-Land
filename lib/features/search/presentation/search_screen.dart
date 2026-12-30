/// Bilingual product search screen with history, quick category chips,
/// filter bottom sheet, and 2-column results grid.
///
/// State: [SearchBloc] (debounced query execution), [CartBloc] (quick add).
/// Edit filter UI in `search_filter_sheet.dart` and input/history widgets in
/// `features/search/presentation/widgets/`.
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
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/domain/search_repository.dart';
import 'package:remas_land/features/search/presentation/bloc/search_bloc.dart';
import 'package:remas_land/features/search/presentation/widgets/search_filter_sheet.dart';
import 'package:remas_land/features/search/presentation/widgets/search_history_empty_view_widget.dart';
import 'package:remas_land/features/search/presentation/widgets/search_input_bar_widget.dart';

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

  String _chipLabel(String key, bool isArabic) {
    if (!isArabic) return key;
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
    SearchFilterOptions options,
  ) {
    var list = List<ProductEntity>.from(raw);
    final activeCategory =
        options.category ?? (_selectedChip == 'All' ? null : _selectedChip);
    if (activeCategory != null) {
      final needle = activeCategory.toLowerCase();
      list = list.where((p) {
        return p.name.toLowerCase().contains(needle) ||
            p.categoryId.toLowerCase().contains(needle) ||
            p.description.toLowerCase().contains(needle);
      }).toList();
    }
    if (options.minPriceEgp != null) {
      final minPiasters = (options.minPriceEgp! * AppConstants.piastersPerEgp)
          .round();
      list = list.where((p) => p.pricePiasters >= minPiasters).toList();
    }
    if (options.maxPriceEgp != null) {
      final maxPiasters = (options.maxPriceEgp! * AppConstants.piastersPerEgp)
          .round();
      list = list.where((p) => p.pricePiasters <= maxPiasters).toList();
    }
    switch (options.sortBy) {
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
        resultCountCalculator: (opts) =>
            _applyFilters(baseResults, opts).length,
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _filter = updated;
        _selectedChip = updated.category ?? 'All';
      });
    }
  }

  void _runSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    final trimmed = query.trim();
    if (trimmed.isNotEmpty && !_history.contains(trimmed)) {
      setState(() => _history.insert(0, trimmed));
    }
    context.read<SearchBloc>().add(SearchKeywordChanged(query));
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _selectedChip = 'All';
      _filter = const SearchFilterOptions();
    });
    context.read<SearchBloc>().add(const SearchCleared());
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
                SearchInputBarWidget(
                  controller: _controller,
                  hasActiveFilters: _filter.isActive,
                  onChanged: (value) {
                    setState(() {});
                    context.read<SearchBloc>().add(SearchKeywordChanged(value));
                  },
                  onSubmitted: _runSearch,
                  onClear: _clearSearch,
                  onOpenFilters: () => _openFilterSheet(state.results),
                ),
                const SizedBox(height: 12),
                if (!hasQuery)
                  Expanded(
                    child: SearchHistoryEmptyViewWidget(
                      history: _history,
                      onSelectTerm: _runSearch,
                      onRemoveTerm: (term) =>
                          setState(() => _history.remove(term)),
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
                      SearchStatus.initial ||
                      SearchStatus.loading => const AppLoadingView(),
                      SearchStatus.error => AppErrorView(
                        onRetry: () => context.read<SearchBloc>().add(
                          const SearchStarted(),
                        ),
                      ),
                      SearchStatus.loaded =>
                        filtered.isEmpty
                            ? AppEmptyView(
                                actionLabel: strings.clear,
                                onAction: _clearSearch,
                              )
                            : GridView.builder(
                                scrollCacheExtent:
                                    const ScrollCacheExtent.pixels(500),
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
                                    child: AppProductGridCard(
                                      product: product,
                                      onTap: () => context.push(
                                        AppConstants.productPath(product.id),
                                      ),
                                      onAddToCart: () {
                                        context.read<CartBloc>().add(
                                          CartItemAdded(product.id),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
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
