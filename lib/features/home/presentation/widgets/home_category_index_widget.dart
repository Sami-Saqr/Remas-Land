// "الاقسام" 3-col category photo grid — shows photography from assets/images/categories/
// and crossfades to the calligraphy name image on hover or press/hold.

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_tile_widget.dart';

class _CategoryTileSpec {
  const _CategoryTileSpec({
    required this.photoAsset,
    required this.labelAssetAr,
    required this.labelAssetEn,
    required this.categoryId,
    this.isOffers = false,
  });

  final String photoAsset;
  final String labelAssetAr;
  final String labelAssetEn;
  final String categoryId;
  final bool isOffers;
}

/// Section header + 3-column category photo grid displayed on the Home screen.
class HomeCategoryIndex extends StatelessWidget {
  const HomeCategoryIndex({
    required this.categories,
    required this.onCategoryTap,
    this.onViewAll,
    this.onOffersTap,
    this.marketLayout = false,
    super.key,
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity) onCategoryTap;
  final VoidCallback? onViewAll;
  final VoidCallback? onOffersTap;
  final bool marketLayout;

  // Each slot pairs the photo from assets/images/categories/ with its exact
  // matching Arabic & English name image shown on hover/press.
  static const List<_CategoryTileSpec?> _tileSpecs = [
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoFreshNatural,
      labelAssetAr: AppAssets.catAr5,
      labelAssetEn: AppAssets.catEn5,
      categoryId: 'fresh-natural',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoMilkRayeb,
      labelAssetAr: AppAssets.catAr3,
      labelAssetEn: AppAssets.catEn3,
      categoryId: 'milk',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.remasLimitedOffers,
      labelAssetAr: AppAssets.remasLimitedOffers,
      labelAssetEn: AppAssets.remasLimitedOffers,
      categoryId: 'offers',
      isOffers: true,
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSpreads,
      labelAssetAr: AppAssets.catAr4,
      labelAssetEn: AppAssets.catEn4,
      categoryId: 'packaged-vegan',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoYogurt,
      labelAssetAr: AppAssets.catAr1,
      labelAssetEn: AppAssets.catEn1,
      categoryId: 'yogurt',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoPackagedNatural,
      labelAssetAr: AppAssets.catAr2,
      labelAssetEn: AppAssets.catEn2,
      categoryId: 'packaged-natural',
    ),
    null, // "عرض المزيد" / "View More" tile
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoDesserts,
      labelAssetAr: AppAssets.catAr7,
      labelAssetEn: AppAssets.catEn7,
      categoryId: 'desserts',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSalads,
      labelAssetAr: AppAssets.catAr6,
      labelAssetEn: AppAssets.catEn6,
      categoryId: 'salad',
    ),
  ];

  // Market Home (Figma node 344:2535): LIMITED OFFERS first + all 8 category photos.
  static const List<_CategoryTileSpec> _marketTileSpecs = [
    _CategoryTileSpec(
      photoAsset: AppAssets.remasLimitedOffers,
      labelAssetAr: AppAssets.remasLimitedOffers,
      labelAssetEn: AppAssets.remasLimitedOffers,
      categoryId: 'offers',
      isOffers: true,
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoMilkRayeb,
      labelAssetAr: AppAssets.catAr3,
      labelAssetEn: AppAssets.catEn3,
      categoryId: 'milk',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoFreshNatural,
      labelAssetAr: AppAssets.catAr5,
      labelAssetEn: AppAssets.catEn5,
      categoryId: 'fresh-natural',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSpreads,
      labelAssetAr: AppAssets.catAr4,
      labelAssetEn: AppAssets.catEn4,
      categoryId: 'cheese',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoYogurt,
      labelAssetAr: AppAssets.catAr1,
      labelAssetEn: AppAssets.catEn1,
      categoryId: 'yogurt',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSalads,
      labelAssetAr: AppAssets.catAr6,
      labelAssetEn: AppAssets.catEn6,
      categoryId: 'salad',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoDesserts,
      labelAssetAr: AppAssets.catAr7,
      labelAssetEn: AppAssets.catEn7,
      categoryId: 'desserts',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoPackagedNatural,
      labelAssetAr: AppAssets.catAr2,
      labelAssetEn: AppAssets.catEn2,
      categoryId: 'packaged-natural',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoPackagedVegan,
      labelAssetAr: AppAssets.catAr4,
      labelAssetEn: AppAssets.catEn4,
      categoryId: 'packaged-vegan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  strings.categoriesTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: onViewAll ?? () => onCategoryTap(categories.first),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.viewMore,
                      style: AppTypography.bodySemiBold.copyWith(
                        color: colors.accentPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.arrow_forward,
                      size: 14,
                      color: colors.accentPrimary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: HomeCategoryGrid(
            categories: categories,
            onCategoryTap: onCategoryTap,
            onViewAll: onViewAll,
            onOffersTap: onOffersTap,
            marketLayout: marketLayout,
          ),
        ),
      ],
    );
  }
}

/// Reusable 3-column category grid shared between Home and Category screens.
class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({
    required this.categories,
    required this.onCategoryTap,
    this.onViewAll,
    this.onOffersTap,
    this.showMoreTile = true,
    this.marketLayout = false,
    super.key,
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity) onCategoryTap;
  final VoidCallback? onViewAll;
  final VoidCallback? onOffersTap;
  final bool showMoreTile;
  final bool marketLayout;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final itemCount = marketLayout ? 9 : (showMoreTile ? 9 : 8);

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemBuilder: (context, index) {
        if (marketLayout) {
          final spec = HomeCategoryIndex._marketTileSpecs[index];
          final category = categories.firstWhere(
            (c) => c.id == spec.categoryId,
            orElse: () => categories[index % categories.length],
          );
          return CategoryHoverTileWidget(
            photoAsset: spec.photoAsset,
            labelAsset: isArabic ? spec.labelAssetAr : spec.labelAssetEn,
            isPlainImage: spec.isOffers,
            onTap: spec.isOffers
                ? (onOffersTap ?? () => onCategoryTap(category))
                : () => onCategoryTap(category),
          );
        }
        if (showMoreTile && index == 6) {
          return ExploreAllTileWidget(
            onTap: onViewAll ?? () => onCategoryTap(categories.first),
          );
        }
        final specIndex = (!showMoreTile && index >= 6) ? index + 1 : index;
        final spec = HomeCategoryIndex._tileSpecs[specIndex]!;
        final category = categories.firstWhere(
          (c) => c.id == spec.categoryId,
          orElse: () => categories[specIndex % categories.length],
        );
        return CategoryHoverTileWidget(
          photoAsset: spec.photoAsset,
          labelAsset: isArabic ? spec.labelAssetAr : spec.labelAssetEn,
          isPlainImage: spec.isOffers,
          onTap: spec.isOffers
              ? (onOffersTap ?? () => onCategoryTap(category))
              : () => onCategoryTap(category),
        );
      },
    );
  }
}
