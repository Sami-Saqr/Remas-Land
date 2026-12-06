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
                    fontSize: AppSpacing.lg,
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
          height: AppSpacing.offersRailHeight,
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
                  width: AppSpacing.productRailCardWidth,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
                    borderRadius: AppRadii.radiusCard,
                    boxShadow: AppShadows.shadowSoftCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: AppSpacing.iconSizeSm,
                            color: AppColors.accentAmber,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            offer.rating,
                            style: AppTypography.caption.copyWith(
                              color: isDark
                                  ? AppColors.darkInkPrimary
                                  : AppColors.inkDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.tight),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadii.radiusSm,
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
