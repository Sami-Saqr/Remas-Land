import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// "New Offers" horizontal card rail using exact Figma offer posters (node 2:788).
class HomeNewOffersSection extends StatelessWidget {
  const HomeNewOffersSection({
    required this.onOfferTap,
    required this.onSeeAll,
    super.key,
  });

  final VoidCallback onOfferTap;
  final VoidCallback onSeeAll;

  static const List<_OfferCardSpec> _offers = [
    _OfferCardSpec(rating: '4.8', imageAsset: AppAssets.offerHealthawiya),
    _OfferCardSpec(rating: '4.8', imageAsset: AppAssets.offerGarasElfosha),
    _OfferCardSpec(rating: '4.8', imageAsset: AppAssets.offerHealthawiya),
    _OfferCardSpec(rating: '4.8', imageAsset: AppAssets.offerGarasElfosha),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.newOffersTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkInkPrimary : AppColors.primary,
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
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenHorizontal,
            itemCount: _offers.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final offer = _offers[index];
              return GestureDetector(
                onTap: onOfferTap,
                child: Container(
                  width: 158,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.accentAmber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            offer.rating,
                            style: AppTypography.caption.copyWith(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkInkPrimary
                                  : const Color(0xFF0D0D0D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset(
                            offer.imageAsset,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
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

class _OfferCardSpec {
  const _OfferCardSpec({
    required this.rating,
    required this.imageAsset,
  });

  final String rating;
  final String imageAsset;
}
