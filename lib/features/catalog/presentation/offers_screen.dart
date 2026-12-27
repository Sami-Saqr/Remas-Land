import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/home/presentation/bloc/home_bloc.dart';
import 'package:remas_land/features/home/presentation/widgets/home_search_bar_widget.dart';

/// Offers screen matching Figma node 165:2450.
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  static List<_OfferGridItem> _defaultOffers(bool isAr) => [
        _OfferGridItem(
          title: isAr ? 'باقة اللايت والصحي!' : 'Light & Healthy Bundle!',
          imageAsset: AppAssets.offerHealthawiya,
          bullets: isAr
              ? const [
                  '٢٥٠ جم جبنة لايت قليلة الملح',
                  '¼ كجم جبنة قريش خالية الدسم',
                  '٨٥٠ مل حليب مبستر خالي الدسم',
                  '٢ زبادي كبير خالي الدسم',
                ]
              : const [
                  '250g Light Low-Salt Cheese',
                  '¼ kg Fat-Free Cottage Cheese',
                  '850ml Fat-Free Pasteurized Milk',
                  '2 Large Fat-Free Yogurts',
                ],
          rating: 4.5,
          targetSlug: AppConstants.categorySlugOffers,
        ),
        _OfferGridItem(
          title: isAr ? 'باقة جرس الفسحة!' : 'School Break Bundle!',
          imageAsset: AppAssets.offerGarasElfosha,
          bullets: isAr
              ? const [
                  '¼ كجم جبنة طبيعية قليلة الملح',
                  '¼ كجم جبنة قريش طبيعية كاملة الدسم',
                  '¼ كجم جبنة كريمي سبريد طبيعية',
                  '٨٥٠ مل حليب بقري مبستر كامل الدسم',
                ]
              : const [
                  '¼ kg Natural Low-Salt Cheese',
                  '¼ kg Natural Full-Fat Qareesh Cheese',
                  '¼ kg Natural Spread',
                  "850ml Full-Fat Pasteurized Cow's Milk",
                ],
          rating: 4.5,
          targetSlug: AppConstants.categorySlugOffers,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final defaults = _defaultOffers(isAr);
    final remoteOffers = context.select(
      (HomeBloc bloc) => bloc.state.feed?.offerCardBanners ?? const [],
    );

    final items = remoteOffers.length >= 2
        ? [
            ...remoteOffers.map(
              (b) => _OfferGridItem(
                title: b.localizedTitle(isAr).isNotEmpty
                    ? b.localizedTitle(isAr)
                    : defaults.first.title,
                imageAsset: b.imageAsset.isNotEmpty
                    ? b.imageAsset
                    : AppAssets.offerHealthawiya,
                bullets: defaults.first.bullets,
                rating: b.rating ?? 4.5,
                targetSlug: b.targetCategoryId.isNotEmpty
                    ? b.targetCategoryId
                    : AppConstants.categorySlugOffers,
              ),
            ),
            ...defaults,
          ]
        : [...defaults, ...defaults];

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: AppBrandHeader(showBackButton: true),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 10, bottom: 12),
                child: HomeSearchBar(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.66,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _OfferGridCard(
                    item: items[index],
                    onBuyNow: () => context.push(
                      AppConstants.categoryPath(items[index].targetSlug),
                    ),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.navBarClearanceLg),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferGridCard extends StatelessWidget {
  const _OfferGridCard({
    required this.item,
    required this.onBuyNow,
  });

  final _OfferGridItem item;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onBuyNow,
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
                height: 89,
                width: double.infinity,
                child: AppProductImage(
                  imagePath: item.imageAsset,
                  height: 89,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.microBold.copyWith(
                fontSize: 10.5,
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: item.bullets
                    .map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '• ',
                              style: AppTypography.micro.copyWith(
                                fontSize: 8.5,
                                color: isDark
                                    ? colors.inkSecondary
                                    : AppColors.figmaInkDeep,
                                height: 1.25,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                b,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.micro.copyWith(
                                  fontSize: 8.5,
                                  color: isDark
                                      ? colors.inkSecondary
                                      : AppColors.figmaInkDeep,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onBuyNow,
                  child: Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.authGreen500,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      context.strings.buyNow,
                      style: AppTypography.micro.copyWith(
                        fontSize: 8.5,
                        color: AppColors.figmaBg,
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.figmaStarYellow,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: AppTypography.micro.copyWith(
                        fontSize: 10,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.figmaInkDeep,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferGridItem {
  const _OfferGridItem({
    required this.title,
    required this.imageAsset,
    required this.bullets,
    required this.rating,
    required this.targetSlug,
  });

  final String title;
  final String imageAsset;
  final List<String> bullets;
  final double rating;
  final String targetSlug;
}
