// "الاقسام" 3-col Arabic calligraphy category grid + Limited Offers + "عرض المزيد" — Main.png.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';

class HomeCategoryIndex extends StatelessWidget {
  const HomeCategoryIndex({
    required this.categories,
    required this.onCategoryTap,
    this.onViewAll,
    this.onOffersTap,
    super.key,
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity) onCategoryTap;
  final VoidCallback? onViewAll;
  final VoidCallback? onOffersTap;

  // Order matches screenshots/Home Page photos/Main.png:
  // Row 1: فريش طبيعي | حليب و رايب | Remas Limited Offers
  // Row 2: معلب نباتي | زبادي | معلب طبيعي
  // Row 3: عرض المزيد | حلويات | سلطات
  static const List<String?> _gridAssets = [
    AppAssets.catAr4,
    AppAssets.catAr1,
    AppAssets.remasLimitedOffers,
    AppAssets.catAr5,
    AppAssets.catAr3,
    AppAssets.catAr2,
    null, // "عرض المزيد" tile
    AppAssets.catAr6,
    AppAssets.catAr7,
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
    super.key,
  });

  final List<CategoryEntity> categories;
  final void Function(CategoryEntity) onCategoryTap;
  final VoidCallback? onViewAll;
  final VoidCallback? onOffersTap;
  final bool showMoreTile;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final itemCount = showMoreTile ? 9 : 8;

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
        if (showMoreTile && index == 6) {
          return _ExploreAllTile(
            onTap: onViewAll ?? () => onCategoryTap(categories.first),
          );
        }
        final assetIndex = (!showMoreTile && index >= 6) ? index + 1 : index;
        final asset = HomeCategoryIndex._gridAssets[assetIndex]!;
        final isLimitedOffers = assetIndex == 2;
        final category = categories[assetIndex % categories.length];
        if (!isArabic && !isLimitedOffers) {
          return _LocalizedCategoryTile(
            category: category,
            onTap: () => onCategoryTap(category),
          );
        }
        return _CategoryCalligraphyTile(
          imageAsset: asset,
          isPlainImage: isLimitedOffers,
          label: isLimitedOffers && !isArabic
              ? context.strings.limitedOffersTitle
              : null,
          onTap: isLimitedOffers
              ? (onOffersTap ?? () => onCategoryTap(category))
              : () => onCategoryTap(category),
        );
      },
    );
  }
}

class _LocalizedCategoryTile extends StatelessWidget {
  const _LocalizedCategoryTile({
    required this.category,
    required this.onTap,
  });

  final CategoryEntity category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: context.isDarkMode ? Border.all(color: colors.border) : null,
          boxShadow: colors.xsShadow,
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.surfaceTint,
                  borderRadius: AppRadii.radiusMd,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  category.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.category_outlined,
                    color: colors.accentPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              category.localizedName(context.isArabic),
              style: AppTypography.overline.copyWith(
                color: colors.inkPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: AppSpacing.none,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCalligraphyTile extends StatelessWidget {
  const _CategoryCalligraphyTile({
    required this.imageAsset,
    required this.onTap,
    this.isPlainImage = false,
    this.label,
  });

  final String imageAsset;
  final VoidCallback onTap;
  final bool isPlainImage;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: context.isDarkMode ? Border.all(color: colors.border) : null,
          boxShadow: colors.xsShadow,
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isPlainImage ? AppColors.surface : colors.surfaceTint,
                  borderRadius: AppRadii.radiusMd,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.category_outlined,
                    color: colors.accentPrimary,
                  ),
                ),
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                label!,
                style: AppTypography.overline.copyWith(
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: AppSpacing.none,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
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
