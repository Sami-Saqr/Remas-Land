// "الاقسام" 3-col category photo grid — shows photography from assets/images/categories/
// and crossfades to the calligraphy name image on hover or press/hold.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';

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
      labelAssetAr: AppAssets.catAr5, // فريش طبيعي
      labelAssetEn: AppAssets.catEn5, // FRESH NATURAL
      categoryId: 'cheese',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoMilkRayeb,
      labelAssetAr: AppAssets.catAr3, // حليب ورايب
      labelAssetEn: AppAssets.catEn3, // MILK & RAYEB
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
      labelAssetAr: AppAssets.catAr4, // معلب نباتي
      labelAssetEn: AppAssets.catEn4, // PACKAGED VEGAN
      categoryId: 'bakery',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoYogurt,
      labelAssetAr: AppAssets.catAr1, // زبادي
      labelAssetEn: AppAssets.catEn1, // YOGURT
      categoryId: 'yogurt',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoPackagedNatural,
      labelAssetAr: AppAssets.catAr2, // معلب طبيعي
      labelAssetEn: AppAssets.catEn2, // PACKAGED NATURAL
      categoryId: 'fresh-dairy',
    ),
    null, // "عرض المزيد" / "View More" tile
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoDesserts,
      labelAssetAr: AppAssets.catAr7, // حلويات
      labelAssetEn: AppAssets.catEn7, // DESSERTS
      categoryId: 'desserts',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSalads,
      labelAssetAr: AppAssets.catAr6, // سلطات
      labelAssetEn: AppAssets.catEn6, // SALADS
      categoryId: 'fresh-farm',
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
      categoryId: 'cheese',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoSpreads,
      labelAssetAr: AppAssets.catAr4,
      labelAssetEn: AppAssets.catEn4,
      categoryId: 'bakery',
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
      categoryId: 'fresh-farm',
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
      categoryId: 'fresh-dairy',
    ),
    _CategoryTileSpec(
      photoAsset: AppAssets.catPhotoPackagedVegan,
      labelAssetAr: AppAssets.catAr4,
      labelAssetEn: AppAssets.catEn4,
      categoryId: 'butter-cream',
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
          return _CategoryHoverTile(
            photoAsset: spec.photoAsset,
            labelAsset: isArabic ? spec.labelAssetAr : spec.labelAssetEn,
            isPlainImage: spec.isOffers,
            onTap: spec.isOffers
                ? (onOffersTap ?? () => onCategoryTap(category))
                : () => onCategoryTap(category),
          );
        }
        if (showMoreTile && index == 6) {
          return _ExploreAllTile(
            onTap: onViewAll ?? () => onCategoryTap(categories.first),
          );
        }
        final specIndex = (!showMoreTile && index >= 6) ? index + 1 : index;
        final spec = HomeCategoryIndex._tileSpecs[specIndex]!;
        final category = categories.firstWhere(
          (c) => c.id == spec.categoryId,
          orElse: () => categories[specIndex % categories.length],
        );
        return _CategoryHoverTile(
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

class _CategoryHoverTile extends StatefulWidget {
  const _CategoryHoverTile({
    required this.photoAsset,
    required this.labelAsset,
    required this.onTap,
    this.isPlainImage = false,
  });

  final String photoAsset;
  final String labelAsset;
  final VoidCallback onTap;
  final bool isPlainImage;

  @override
  State<_CategoryHoverTile> createState() => _CategoryHoverTileState();
}

class _CategoryHoverTileState extends State<_CategoryHoverTile> {
  bool _showLabel = false;

  void _setShowLabel(bool value) {
    if (widget.isPlainImage || _showLabel == value) return;
    setState(() => _showLabel = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setShowLabel(true),
      onExit: (_) => _setShowLabel(false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _setShowLabel(true),
        onTapUp: (_) => _setShowLabel(false),
        onTapCancel: () => _setShowLabel(false),
        onLongPressStart: (_) => _setShowLabel(true),
        onLongPressEnd: (_) => _setShowLabel(false),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadii.radiusLg,
            border: context.isDarkMode ? Border.all(color: colors.border) : null,
            boxShadow: colors.xsShadow,
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: widget.isPlainImage
                  ? AppColors.surface
                  : colors.surfaceTint,
              borderRadius: AppRadii.radiusMd,
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.isPlainImage
                ? Image.asset(
                    widget.photoAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.local_offer_outlined,
                      color: colors.accentPrimary,
                    ),
                  )
                : AnimatedCrossFade(
                    duration: const Duration(milliseconds: 220),
                    firstCurve: Curves.easeOut,
                    secondCurve: Curves.easeIn,
                    crossFadeState: _showLabel
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    layoutBuilder: (topChild, topKey, bottomChild, bottomKey) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned.fill(key: bottomKey, child: bottomChild),
                          Positioned.fill(key: topKey, child: topChild),
                        ],
                      );
                    },
                    firstChild: Image.asset(
                      widget.photoAsset,
                      cacheWidth: 360,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.category_outlined,
                        color: colors.accentPrimary,
                      ),
                    ),
                    secondChild: Image.asset(
                      widget.labelAsset,
                      cacheWidth: 360,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.category_outlined,
                        color: colors.accentPrimary,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ExploreAllTile extends StatelessWidget {
  const _ExploreAllTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surfaceTintStrong,
          borderRadius: AppRadii.radiusLg,
          boxShadow: colors.xsShadow,
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.radiusMd,
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  AppAssets.exploreGridDots,
                  width: 19,
                  height: 19,
                  colorFilter: context.isDarkMode
                      ? ColorFilter.mode(colors.accentPrimary, BlendMode.srcIn)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.strings.viewMore,
              style: AppTypography.overline.copyWith(
                color: colors.accentPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: AppSpacing.none,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
