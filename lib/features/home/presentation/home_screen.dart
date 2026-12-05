import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/supabase/supabase_provider.dart';
import 'package:remas_land/core/widgets/app_state_views.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/catalog_provider.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/presentation/home_provider.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_cover_carousel_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_header_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_new_offers_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_popular_items_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_product_rail_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_recommended_grid_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';

/// Home screen following the exact Figma Home Page layout (node 2:540).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(homeFeedProvider);
    final allProducts = ref.watch(allProductsProvider).value ?? const [];
    final supabaseProducts =
        ref.watch(supabaseProductsProvider).value ?? const [];
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: feedAsync.when(
        loading: () => _withHeader(
          topPadding: topPadding,
          child: const SliverFillRemaining(child: AppLoadingView()),
        ),
        error: (err, _) => _withHeader(
          topPadding: topPadding,
          child: SliverFillRemaining(
            child: AppErrorView(
              onRetry: () => ref.invalidate(homeFeedProvider),
            ),
          ),
        ),
        data: (feed) => RefreshIndicator(
          onRefresh: () async {
            await ref.read(supabaseSyncServiceProvider).syncAll();
            ref.invalidate(supabaseProductsProvider);
          },
          child: _HomeFeedBody(
            feed: feed,
            allProducts: allProducts,
            supabaseProducts: supabaseProducts,
            topPadding: topPadding,
          ),
        ),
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

    void goCategory(String slug) =>
        context.push(AppConstants.categoryPath(slug));
    void goProduct(ProductEntity p) =>
        context.push(AppConstants.productPath(p.id));

    final combinedBase = allProducts.isNotEmpty
        ? allProducts
        : [...feed.spotlightProducts, ...feed.specialOffers];

    final topRatedItems = [...combinedBase]
      ..sort((a, b) => b.rating.compareTo(a.rating));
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
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkInkPrimary
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'We are here with the best Cheese in town.',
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
                        onTap: () => goCategory('all'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            'Buy Now',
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
                HomeCoverCarousel(onBannerTap: () => goCategory('all')),
              ],
            ),
          ),
        ),

        // 3. Popular ITEMS (normal scaffold background)
        SliverToBoxAdapter(
          child: _HomeSectionBand(
            child: HomePopularItemsSection(
              onItemTap: (_) => goCategory('all'),
              onSeeAll: () => goCategory('all'),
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
                title: 'New From Remas Store',
                products: supabaseProducts,
                showRating: true,
                onProductTap: goProduct,
                onSeeAll: () => goCategory('all'),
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
              onOfferTap: () => goCategory('offers'),
              onSeeAll: () => goCategory('offers'),
            ),
          ),
        ),

        // 5. Categories (normal scaffold background)
        if (feed.allCategories.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              child: HomeCategoryIndex(
                categories: feed.allCategories,
                onCategoryTap: (cat) => goCategory(cat.id),
                onViewAll: () => goCategory('all'),
                onOffersTap: () => goCategory('offers'),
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
                onProductTap: goProduct,
                onSeeAll: () => goCategory('all'),
              ),
            ),
          ),

        // 7. Recommended For You (normal scaffold background)
        if (recommendedItems.isNotEmpty)
          SliverToBoxAdapter(
            child: _HomeSectionBand(
              child: HomeRecommendedGridSection(
                products: recommendedItems,
                onProductTap: goProduct,
                onSeeAll: () => goCategory('all'),
              ),
            ),
          ),

        // Bottom safe area padding for curved bottom navbar
        const SliverToBoxAdapter(child: SizedBox(height: 112)),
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
