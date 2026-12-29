import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/presentation/bloc/home_bloc.dart';
import 'package:remas_land/features/home/presentation/market_home_screen.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_cover_carousel_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_new_offers_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_popular_items_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_product_rail_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_recommended_grid_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';

/// Home screen matching Figma node 45:4848.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allProducts = context.select(
      (CatalogBloc bloc) => bloc.state.allProducts,
    );
    final isMarket = context.select(
      (AuthCubit cubit) => cubit.state.isMarket,
    );
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(),
            Expanded(
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  if (state.status == HomeStatus.error && state.feed == null) {
                    return AppErrorView(
                      onRetry: () =>
                          context.read<HomeBloc>().add(const HomeStarted()),
                    );
                  }

                  final feed = state.feed;
                  if (feed == null) {
                    return const AppLoadingView();
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      final completer = Completer<void>();
                      context.read<HomeBloc>().add(HomeRefreshed(completer));
                      await completer.future;
                    },
                    child: isMarket
                        ? MarketHomeFeedBody(
                            feed: feed,
                            allProducts: allProducts,
                          )
                        : _HomeFeedBody(
                            feed: feed,
                            allProducts: allProducts,
                            supabaseProducts: state.supabaseProducts,
                          ),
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

class _HomeFeedBody extends StatelessWidget {
  const _HomeFeedBody({
    required this.feed,
    required this.allProducts,
    required this.supabaseProducts,
  });

  final HomeFeedEntity feed;
  final List<ProductEntity> allProducts;
  final List<ProductEntity> supabaseProducts;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    void navigateToCategory(String slug) =>
        context.push(AppConstants.categoryPath(slug));
    void navigateToProduct(ProductEntity product) =>
        context.push(AppConstants.productPath(product.id));

    final combinedBase = allProducts.isNotEmpty
        ? allProducts
        : [...feed.spotlightProducts, ...feed.specialOffers];

    final topRatedItems = [...combinedBase]
      ..sort(
        (first, second) => (second.rating ?? -1).compareTo(first.rating ?? -1),
      );
    final recommendedItems = combinedBase.reversed.toList();
    final popularProducts =
        combinedBase.where((product) => product.isPopular).toList();

    return ListView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      padding: EdgeInsets.zero,
      children: [
        // 1. Search Bar
        const Padding(
          padding: EdgeInsets.only(top: 10, bottom: 14),
          child: HomeSearchBar(),
        ),

        // 2. Discover Our New Products
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.discoverNewProductsTitle,
                            style: AppTypography.sectionTitle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.discoverTagline,
                            style: AppTypography.micro.copyWith(
                              fontSize: 10,
                              color: isDark
                                  ? colors.inkSecondary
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
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.authGreen500,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          strings.buyNow,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              HomeCoverCarousel(
                coverBanners: feed.coverBanners,
                onBannerTap: navigateToCategory,
              ),
            ],
          ),
        ),

        // 3. Popular ITEMS
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: HomePopularItemsSection(
            popularProducts: popularProducts,
            onProductTap: navigateToProduct,
            onItemTap: (_) => navigateToCategory(AppConstants.categorySlugAll),
            onSeeAll: () => navigateToCategory(AppConstants.categorySlugAll),
          ),
        ),

        // 3b. Live Products (only if present)
        if (supabaseProducts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: HomeProductRailSection(
              title: strings.newFromStoreTitle,
              products: supabaseProducts,
              showRating: true,
              onProductTap: navigateToProduct,
              onSeeAll: () => navigateToCategory(AppConstants.categorySlugAll),
            ),
          ),

        // 4. New Offers (asymmetric pink & blue bundle cards)
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: HomeNewOffersSection(
            offerCards: feed.offerCardBanners,
            onBannerTap: (offer) => navigateToCategory(offer.targetCategoryId),
            onOfferTap: () => context.push(AppConstants.routeOffers),
            onSeeAll: () => context.push(AppConstants.routeOffers),
          ),
        ),

        // 5. Categories (3x3: Limited Offers + all 8 category photos matching Figma 45:4848)
        if (feed.allCategories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: HomeCategoryIndex(
              categories: feed.allCategories,
              marketLayout: true,
              onCategoryTap: (category) => navigateToCategory(category.id),
              onViewAll: () => navigateToCategory(AppConstants.categorySlugAll),
              onOffersTap: () => context.push(AppConstants.routeOffers),
            ),
          ),

        // 6. Top Rated Items
        if (topRatedItems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: HomeProductRailSection(
              title: strings.topRatedItemsTitle,
              products: topRatedItems.take(8).toList(),
              showRating: true,
              onProductTap: navigateToProduct,
              onSeeAll: () => context.push(AppConstants.routeTopRated),
            ),
          ),

        // 7. Recommended For You
        if (recommendedItems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: HomeRecommendedGridSection(
              products: recommendedItems,
              onProductTap: navigateToProduct,
              onSeeAll: () => context.push(AppConstants.routeTopRated),
            ),
          ),

        // Bottom clearance for floating glassy navbar
        const SizedBox(height: AppSpacing.navBarClearanceLg),
      ],
    );
  }
}
