import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_state_views.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/presentation/bloc/home_bloc.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_cover_carousel_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_header_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_new_offers_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_popular_items_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_product_rail_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_recommended_grid_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';

/// Home screen following the exact Figma Home Page layout (node 2:540).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.error && state.feed == null) {
            return _withHeader(
              topPadding: topPadding,
              child: SliverFillRemaining(
                child: AppErrorView(
                  onRetry: () =>
                      context.read<HomeBloc>().add(const HomeStarted()),
                ),
              ),
            );
          }

          final feed = state.feed;
          if (feed == null) {
            return _withHeader(
              topPadding: topPadding,
              child: const SliverFillRemaining(child: AppLoadingView()),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final completer = Completer<void>();
              context.read<HomeBloc>().add(HomeRefreshed(completer));
              await completer.future;
            },
            child: _HomeFeedBody(
              feed: feed,
              allProducts: allProducts,
              supabaseProducts: state.supabaseProducts,
              topPadding: topPadding,
            ),
          );
        },
      ),
    );
  }

  Widget _withHeader({required double topPadding, required Widget child}) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: HomeHeaderDelegate(topPadding: topPadding),
        ),
        child,
      ],
    );
  }
}

class _HomeFeedBody extends StatelessWidget {
  const _HomeFeedBody({
    required this.feed,
    required this.allProducts,
    required this.supabaseProducts,
    required this.topPadding,
  });

  final HomeFeedEntity feed;
  final List<ProductEntity> allProducts;
  final List<ProductEntity> supabaseProducts;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    void navigateToCategory(String slug) =>
        context.push(AppConstants.categoryPath(slug));
    void navigateToProduct(ProductEntity product) =>
        context.push(AppConstants.productPath(product.id));

    final combinedBase = allProducts.isNotEmpty
        ? allProducts
        : [...feed.spotlightProducts, ...feed.specialOffers];

    final topRatedItems = [...combinedBase]
      ..sort((first, second) => second.rating.compareTo(first.rating));
    final recommendedItems = combinedBase.reversed.toList();

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: HomeHeaderDelegate(topPadding: topPadding),
        ),

        // 1. Search Bar
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.lg),
            child: HomeSearchBar(),
          ),
        ),

        // 2. Discover Our New Products (tinted — warm cheese cream)
        SliverToBoxAdapter(
          child: _HomeSectionBand(
            backgroundColor: isDark
                ? AppColors.darkHomeSectionDiscoverBg
                : AppColors.homeSectionDiscoverBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: AppSpacing.screenHorizontal,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.discoverNewProductsTitle,
                              style: AppTypography.sectionTitle.copyWith(
                                fontSize: AppSpacing.lg,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkInkPrimary
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              AppStrings.discoverTagline,
                              style: AppTypography.micro.copyWith(
                                fontSize: 9,
                                color: isDark
                                    ? AppColors.darkInkSecondary
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            navigateToCategory(AppConstants.categorySlugAll),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.tight,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: AppRadii.radiusBadgePill,
                          ),
                          child: Text(
                            AppStrings.buyNow,
                            style: AppTypography.microBold.copyWith(
                              fontSize: 9,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                HomeCoverCarousel(
                  onBannerTap: () =>
                      navigateToCategory(AppConstants.categorySlugAll),
                ),
              ],
            ),
          ),
        ),

        // 3. Popular ITEMS (normal scaffold background)
        SliverToBoxAdapter(
          child: _HomeSectionBand(
            child: HomePopularItemsSection(
              onItemTap: (_) =>
                  navigateToCategory(AppConstants.categorySlugAll),
              onSeeAll: () => navigateToCategory(AppConstants.categorySlugAll),
            ),
          ),
        ),

        // 3b. Live Products from Supabase Store
        if (supabaseProducts.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              backgroundColor: isDark
                  ? AppColors.darkHomeSectionTopRatedBg
                  : AppColors.homeSectionTopRatedBg,
              child: HomeProductRailSection(
                title: AppStrings.newFromStoreTitle,
                products: supabaseProducts,
                showRating: true,
                onProductTap: navigateToProduct,
                onSeeAll: () =>
                    navigateToCategory(AppConstants.categorySlugAll),
              ),
            ),
          ),

        // 4. New Offers (tinted — warm promo peach)
        SliverToBoxAdapter(
          child: _HomeSectionBand(
            backgroundColor: isDark
                ? AppColors.darkHomeSectionOffersBg
                : AppColors.homeSectionOffersBg,
            child: HomeNewOffersSection(
              onOfferTap: () =>
                  navigateToCategory(AppConstants.categorySlugOffers),
              onSeeAll: () =>
                  navigateToCategory(AppConstants.categorySlugOffers),
            ),
          ),
        ),

        // 5. Categories (normal scaffold background)
        if (feed.allCategories.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              child: HomeCategoryIndex(
                categories: feed.allCategories,
                onCategoryTap: (category) => navigateToCategory(category.id),
                onViewAll: () =>
                    navigateToCategory(AppConstants.categorySlugAll),
                onOffersTap: () =>
                    navigateToCategory(AppConstants.categorySlugOffers),
              ),
            ),
          ),

        // 6. Top Rated Items (tinted — fresh dairy aqua)
        if (topRatedItems.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              backgroundColor: isDark
                  ? AppColors.darkHomeSectionTopRatedBg
                  : AppColors.homeSectionTopRatedBg,
              child: HomeProductRailSection(
                title: AppStrings.topRatedItemsTitle,
                products: topRatedItems.take(8).toList(),
                showRating: true,
                onProductTap: navigateToProduct,
                onSeeAll: () =>
                    navigateToCategory(AppConstants.categorySlugAll),
              ),
            ),
          ),

        // 7. Recommended For You (normal scaffold background)
        if (recommendedItems.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              child: HomeRecommendedGridSection(
                products: recommendedItems,
                onProductTap: navigateToProduct,
                onSeeAll: () =>
                    navigateToCategory(AppConstants.categorySlugAll),
              ),
            ),
          ),

        // Bottom safe area padding for curved bottom navbar
        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.navBarClearanceLg),
        ),
      ],
    );
  }
}

class _HomeSectionBand extends StatelessWidget {
  const _HomeSectionBand({
    required this.child,
    this.backgroundColor,
  });

  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: child,
    );
  }
}
