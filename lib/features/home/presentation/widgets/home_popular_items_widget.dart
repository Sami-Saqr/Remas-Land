import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// "Popular ITEMS" horizontal pill-card rail matching Figma node 2:592.
///
/// Uses remote `products` where `is_popular = true` when synced, falling back
/// to the 3 hardcoded pills (`MoMo`, `Sheklata`, `Yogurt`) offline.
class HomePopularItemsSection extends StatelessWidget {
  const HomePopularItemsSection({
    required this.onItemTap,
    required this.onSeeAll,
    this.popularProducts = const [],
    this.onProductTap,
    super.key,
  });

  final List<ProductEntity> popularProducts;
  final void Function(String query) onItemTap;
  final void Function(ProductEntity product)? onProductTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    final remotePopular = popularProducts
        .where((p) => p.id.startsWith('sb_'))
        .toList();

    final palette = [
      (
        border: AppColors.popularMomoBorder,
        text: isDark ? AppColors.popularMomoBorder : AppColors.popularMomoText,
      ),
      (
        border: AppColors.popularSheklataAccent,
        text: isDark ? AppColors.accentPeach : AppColors.popularSheklataAccent,
      ),
      (
        border: isDark ? AppColors.navTeal : AppColors.popularYogurtAccent,
        text: isDark ? AppColors.navTeal : AppColors.popularYogurtAccent,
      ),
    ];

    final items = remotePopular.isNotEmpty
        ? List.generate(remotePopular.length, (i) {
            final product = remotePopular[i];
            final style = palette[i % palette.length];
            return _PopularItemSpec(
              label: product.localizedName(isArabic),
              query: product.name,
              imageAsset: product.imageAsset,
              borderColor: style.border,
              textColor: style.text,
              product: product,
            );
          })
        : [
            _PopularItemSpec(
              label: strings.popMomoLabel,
              query: 'momo',
              imageAsset: AppAssets.popMomo,
              borderColor: palette[0].border,
              textColor: palette[0].text,
            ),
            _PopularItemSpec(
              label: strings.popSheklataLabel,
              query: 'sheklata',
              imageAsset: AppAssets.popSheklata,
              borderColor: palette[1].border,
              textColor: palette[1].text,
            ),
            _PopularItemSpec(
              label: strings.popYogurtLabel,
              query: 'yogurt',
              imageAsset: AppAssets.popYogurt,
              borderColor: palette[2].border,
              textColor: palette[2].text,
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Image.asset(
                AppAssets.popCowBadge,
                width: AppSpacing.xl,
                height: AppSpacing.sectionGapLg,
                cacheWidth: 96,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: strings.popularTitle,
                        style: AppTypography.sectionTitle.copyWith(
                          //AppSpacing.xl
                          fontSize: AppSpacing.xl,
                          fontWeight: FontWeight.w700,
                          color: colors.inkPrimary,
                        ),
                      ),
                      TextSpan(
                        text: strings.popularItemsSuffix,
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: AppSpacing.lg,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.accentPeach
                              : AppColors.popularSheklataAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.seeAll,
                      style: AppTypography.caption.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      Icons.chevron_right,
                      size: AppSpacing.iconSizeSm,
                      color: colors.inkMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () {
                  if (item.product != null && onProductTap != null) {
                    onProductTap!(item.product!);
                  } else {
                    onItemTap(item.query);
                  }
                },
                child: Container(
                  height: 42,
                  padding: const EdgeInsetsDirectional.only(
                    //AppSpacing.sm
                    start: 10,
                    //AppSpacing.xl
                    end: 10,
                    //AppSpacing.tight
                    top: AppSpacing.tight,
                    //AppSpacing.tight
                    bottom: AppSpacing.tight,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadii.radiusCompact,
                    border: Border.all(color: item.borderColor, width: 0.9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppProductImage(
                        imagePath: item.imageAsset,
                        height: 40,
                        // AppSpacing.xxxl
                        width: AppSpacing.xxxl,
                      ),
                      const SizedBox(width: 5),
                      // momo , sheklata, yogurt text editing
                      Text(
                        item.label,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: item.textColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PopularItemSpec {
  const _PopularItemSpec({
    required this.label,
    required this.query,
    required this.imageAsset,
    required this.borderColor,
    required this.textColor,
    this.product,
  });

  final String label;
  final String query;
  final String imageAsset;
  final Color borderColor;
  final Color textColor;
  final ProductEntity? product;
}
