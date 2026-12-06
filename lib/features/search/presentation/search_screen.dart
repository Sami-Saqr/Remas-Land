import 'package:flutter/material.dart';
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

/// Search & Discover tab screen (route `/search`).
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.navNavy,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.navSearch),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: AppSearchField(
                  controller: _controller,
                  hintText: AppStrings.searchPlaceholder,
                  animatedHints: AppStrings.searchAnimatedHints,
                  onChanged: (value) => context
                      .read<SearchBloc>()
                      .add(SearchKeywordChanged(value)),
                  onClear: () {
                    _controller.clear();
                    context.read<SearchBloc>().add(const SearchKeywordChanged(''));
                  },
                ),
              ),
              Padding(
                padding: AppSpacing.screenHorizontal,
                child: Row(
                  children: [
                    const Text(
                      AppStrings.popularSearchesOverline,
                      style: AppTypography.overline,
                    ),
                    const Spacer(),
                    FilterChip(
                      label: const Text(AppStrings.filterOnSale),
                      selected: state.query.onSaleOnly,
                      selectedColor: AppColors.surfaceTintStrong,
                      onSelected: (selected) => context
                          .read<SearchBloc>()
                          .add(SearchOnSaleToggled(selected)),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: AppSpacing.categorySearchHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: AppSpacing.screenHorizontal,
                  itemCount: AppStrings.popularSearchTags.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final tag = AppStrings.popularSearchTags[index];
                    return ActionChip(
                      label: Text(tag),
                      backgroundColor: AppColors.surface,
                      onPressed: () {
                        _controller.text = tag;
                        context
                            .read<SearchBloc>()
                            .add(SearchKeywordChanged(tag));
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: switch (state.status) {
                  SearchStatus.initial || SearchStatus.loading =>
                    const AppLoadingView(),
                  SearchStatus.error => AppErrorView(
                      onRetry: () => context
                          .read<SearchBloc>()
                          .add(const SearchStarted()),
                    ),
                  SearchStatus.loaded => state.results.isEmpty
                      ? AppEmptyView(
                          actionLabel: AppStrings.clear,
                          onAction: () {
                            _controller.clear();
                            context
                                .read<SearchBloc>()
                                .add(const SearchCleared());
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.navBarClearance,
                          ),
                          itemCount: state.results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final product = state.results[index];
                            return _SearchResultTile(
                              product: product,
                              onTap: () => context.push(
                                AppConstants.productPath(product.id),
                              ),
                              onAddToCart: () => context
                                  .read<CartBloc>()
                                  .add(CartItemAdded(product.id)),
                            );
                          },
                        ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadii.radiusMd,
            child: Container(
              width: AppSpacing.productThumbLg,
              height: AppSpacing.productThumbLg,
              color: AppColors.surfaceTint,
              child: AppProductImage(
                imagePath: product.imageAsset,
                width: AppSpacing.productThumbLg,
                height: AppSpacing.productThumbLg,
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
                  product.name,
                  style: AppTypography.bodySemiBold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppPriceText(
                  pricePiasters: product.pricePiasters,
                  originalPricePiasters: product.originalPricePiasters,
                  fontSize: 13,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AddToCartButton(
            onTap: onAddToCart,
            feedbackLabel: 'Added ${product.name} to cart',
          ),
        ],
      ),
    );
  }
}
