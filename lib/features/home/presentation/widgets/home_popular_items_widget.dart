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
      borderColor: Color(0xFFFA77FD),
      textColor: Color(0xFF773E66),
    ),
    _PopularItemSpec(
      label: 'Sheklata',
      query: 'sheklata',
      imageAsset: AppAssets.popSheklata,
      borderColor: Color(0xFFAC7F5E),
      textColor: Color(0xFFAC7F5E),
    ),
    _PopularItemSpec(
      label: 'Yogurt',
      query: 'yogurt',
      imageAsset: AppAssets.popYogurt,
      borderColor: Color(0xFF013C6A),
      textColor: Color(0xFF013C6A),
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
                width: 21,
                height: 28,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Popular ',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: 'ITEMS',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFAC7F5E),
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
                        fontSize: 12,
                        color: const Color(0x803B3B3B),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Color(0x803B3B3B),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 44,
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
                    top: 6,
                    bottom: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: item.borderColor, width: 0.9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        item.imageAsset,
                        height: 26,
                        width: 32,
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
