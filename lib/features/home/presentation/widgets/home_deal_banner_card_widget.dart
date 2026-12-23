import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';

/// Visual specification for a single promotional deal card in [HomeCoverCarousel].
class HomeBannerCardSpec {
  const HomeBannerCardSpec({
    required this.backgroundAsset,
    required this.productAsset,
    required this.discountColor,
    this.headline,
    this.discountText,
    this.description,
    this.ctaLabel,
    this.targetCategorySlug = AppConstants.categorySlugAll,
  });

  final String backgroundAsset;
  final String productAsset;
  final Color discountColor;
  final String? headline;
  final String? discountText;
  final String? description;
  final String? ctaLabel;
  final String targetCategorySlug;
}

/// Promotional banner card matching Figma node 56:961 with protruding 3D product tub.
class HomeDealBannerCard extends StatelessWidget {
  const HomeDealBannerCard({
    required this.spec,
    required this.cardHeight,
    required this.onTap,
    super.key,
  });

  final HomeBannerCardSpec spec;
  final double cardHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: cardHeight,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: AppRadii.radiusAuthButton,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AppProductImage(
                        imagePath: spec.backgroundAsset,
                        fit: BoxFit.cover,
                        fallback: Image.asset(
                          AppAssets.bannerGreenBg,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 8,
                      top: 7,
                      child: Transform.rotate(
                        angle: -14.86 * math.pi / 180,
                        child: Image.asset(
                          AppAssets.remasLogoAuth,
                          width: 49,
                          height: 14,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 6,
                      bottom: -6,
                      child: Image.asset(
                        AppAssets.cowMascot,
                        width: 50,
                        height: 64,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.compact,
                          26,
                          AppSpacing.compact,
                          AppSpacing.compact,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (spec.headline != null &&
                                spec.headline!.isNotEmpty)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  spec.headline!,
                                  style: AppTypography.authInput.copyWith(
                                    color: AppColors.authGreen50,
                                  ),
                                ),
                              )
                            else
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      strings.bannerDealsPrefix,
                                      style: AppTypography.authInput.copyWith(
                                        color: AppColors.authGreen500,
                                      ),
                                    ),
                                    Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        Text(
                                          strings.bannerDealsHighlight,
                                          style: AppTypography.authInput
                                              .copyWith(
                                                color: AppColors.authGreen50,
                                              ),
                                        ),
                                        Positioned(
                                          bottom: -7,
                                          child: SvgPicture.asset(
                                            AppAssets.bannerUnderline,
                                            width: 52,
                                            height: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              (spec.discountText != null &&
                                      spec.discountText!.isNotEmpty)
                                  ? spec.discountText!
                                  : strings.bannerDiscountBadge,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 14 / 12,
                                color: spec.discountColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                              ),
                              child: Text(
                                (spec.description != null &&
                                        spec.description!.isNotEmpty)
                                    ? spec.description!
                                    : strings.bannerDealsDescription,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.authMicro.copyWith(
                                  height: 1.2,
                                  color: AppColors.authGreen50,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 5,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.authGreen500,
                                borderRadius: AppRadii.radiusAuthButton,
                              ),
                              child: Text(
                                (spec.ctaLabel != null &&
                                        spec.ctaLabel!.isNotEmpty)
                                    ? spec.ctaLabel!
                                    : strings.buyNow,
                                style: AppTypography.authMicro.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 19,
              child: SvgPicture.asset(
                AppAssets.bannerShadowEllipse,
                width: 60,
                height: 5,
              ),
            ),
            Positioned(
              top: -40,
              child: IgnorePointer(
                child: AppProductImage(
                  imagePath: spec.productAsset,
                  width: 84,
                  height: 58,
                  fallback: const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
