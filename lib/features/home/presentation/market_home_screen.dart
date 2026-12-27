import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_cover_carousel_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_new_offers_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_popular_items_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';
import 'package:remas_land/features/home/presentation/widgets/market_wholesale_grid_widget.dart';

/// Market (wholesale / shops & bulk) Home feed body matching Figma node 344:2535.
class MarketHomeFeedBody extends StatelessWidget {
  const MarketHomeFeedBody({
    required this.feed,
    required this.allProducts,
    super.key,
  });

  final HomeFeedEntity feed;
  final List<ProductEntity> allProducts;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    void navigateToCategory(String slug) =>
        context.push(AppConstants.categoryPath(slug));
    void navigateToProduct(ProductEntity product) =>
        context.push(AppConstants.productPath(product.id));

    final wholesaleProducts = allProducts.isNotEmpty
        ? allProducts
        : [...feed.spotlightProducts, ...feed.specialOffers];
    final popularProducts =
        wholesaleProducts.where((product) => product.isPopular).toList();

    return ListView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      padding: EdgeInsets.zero,
      children: [
        // 1. Search Bar
        const Padding(
          padding: EdgeInsets.only(top: 10, bottom: 14),
          child: HomeSearchBar(),
        ),

        // 2. Discover Our New Products + Buy Now + Cover Carousel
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

        // 4. New Offers
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: HomeNewOffersSection(
            offerCards: feed.offerCardBanners,
            onBannerTap: (offer) => navigateToCategory(offer.targetCategoryId),
            onOfferTap: () => context.push(AppConstants.routeOffers),
            onSeeAll: () => context.push(AppConstants.routeOffers),
          ),
        ),

        // 5. Categories (3x3: Limited Offers + all 8 category photos)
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

        // 6. Wholesale Price List (2-column carton stepper grid)
        if (wholesaleProducts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: MarketWholesaleGridSection(
              products: wholesaleProducts,
              onProductTap: navigateToProduct,
              onSeeAll: () => navigateToCategory(AppConstants.categorySlugAll),
            ),
          ),

        // Bottom clearance for fixed glassy navbar
        const SizedBox(height: AppSpacing.navBarClearanceLg),
      ],
    );
  }
}
