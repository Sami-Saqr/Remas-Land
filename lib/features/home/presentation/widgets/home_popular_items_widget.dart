import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// "Popular ITEMS" horizontal pill-card rail matching Figma node 2:592.
class HomePopularItemsSection extends StatelessWidget {
  const HomePopularItemsSection({
    required this.onItemTap,
    required this.onSeeAll,
    super.key,
  });

  final void Function(String query) onItemTap;
  final VoidCallback onSeeAll;

  static const List<_PopularItemSpec> _items = [
    _PopularItemSpec(
      label: 'MoMo',
      query: 'momo',
      imageAsset: AppAssets.popMomo,
      borderColor: AppColors.popularMomoBorder,
      textColor: AppColors.popularMomoText,
    ),
    _PopularItemSpec(
      label: 'Sheklata',
      query: 'sheklata',
      imageAsset: AppAssets.popSheklata,
      borderColor: AppColors.popularSheklataAccent,
      textColor: AppColors.popularSheklataAccent,
    ),
    _PopularItemSpec(
      label: 'Yogurt',
      query: 'yogurt',
      imageAsset: AppAssets.popYogurt,
      borderColor: AppColors.popularYogurtAccent,
      textColor: AppColors.popularYogurtAccent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
                fit: BoxFit.contain,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: AppStrings.popularTitle,
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: AppSpacing.xl,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkPureBlack,
                        ),
                      ),
                      TextSpan(
                        text: AppStrings.popularItemsSuffix,
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: AppSpacing.lg,
                          fontWeight: FontWeight.w700,
                          color: AppColors.popularSheklataAccent,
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
                      AppStrings.seeAll,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkMuted50,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    const Icon(
                      Icons.chevron_right,
                      size: AppSpacing.iconSizeSm,
                      color: AppColors.inkMuted50,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: AppSpacing.productThumbSm,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenHorizontal,
            itemCount: _items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final item = _items[index];
              return GestureDetector(
                onTap: () => onItemTap(item.query),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    right: AppSpacing.xl,
                    top: AppSpacing.tight,
                    bottom: AppSpacing.tight,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadii.radiusCompact,
                    border: Border.all(color: item.borderColor, width: 0.9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        item.imageAsset,
                        height: 26,
                        width: AppSpacing.xxxl,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        item.label,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 17,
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
  });

  final String label;
  final String query;
  final String imageAsset;
  final Color borderColor;
  final Color textColor;
}
