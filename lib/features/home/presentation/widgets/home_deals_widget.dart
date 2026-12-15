// "Shop Deals & More" vertical curated deal banner cards.

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_buttons.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/home/domain/banner_entity.dart';
import 'package:remas_land/features/home/presentation/widgets/home_section_header_widget.dart';

class HomeDealsSection extends StatelessWidget {
  const HomeDealsSection({
    required this.deals,
    required this.onDealTap,
    super.key,
  });

  final List<BannerEntity> deals;
  final void Function(BannerEntity) onDealTap;

  @override
  Widget build(BuildContext context) {
    if (deals.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          overline: strings.curatedOverline,
          title: strings.shopDealsTitle,
        ),
        const SizedBox(height: AppSpacing.md),
        for (int index = 0; index < deals.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: AppSpacing.screenHorizontal,
            child: _DealCard(
              deal: deals[index],
              onTap: () => onDealTap(deals[index]),
            ),
          ),
        ],
      ],
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({required this.deal, required this.onTap});

  final BannerEntity deal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final colors = context.colors;
    final isWhiteGradient =
        deal.gradientStartHex == 0xFFFFFFFF && deal.gradientEndHex == 0xFFFFFFFF;
    final gradientStart = isWhiteGradient
        ? colors.brandPrimary
        : Color(deal.gradientStartHex);
    final gradientEnd = isWhiteGradient
        ? AppColors.categoryBannerGradientEnd
        : Color(deal.gradientEndHex);
    final subtitle = deal.localizedSubtitle(isArabic);

    return ClipRRect(
      borderRadius: AppRadii.radiusXl,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Gradient background
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradientStart, gradientEnd],
                  ),
                ),
              ),
              // Product image (trailing)
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: 140,
                child: AppProductImage(
                  imagePath: deal.imageAsset,
                  alignment: AlignmentDirectional.centerEnd,
                  fallback: const SizedBox.shrink(),
                ),
              ),
              // Text (leading)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  148,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.overlayWhite20,
                        borderRadius: AppRadii.radiusPill,
                      ),
                      child: Text(
                        deal.localizedBadgeText(isArabic),
                        style: AppTypography.overline.copyWith(
                          color: AppColors.onPrimary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: 170,
                      child: Text(
                        deal.localizedTitle(isArabic),
                        style: AppTypography.cardTitle.copyWith(
                          color: AppColors.onPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      SizedBox(
                        width: 160,
                        child: Text(
                          subtitle,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onPrimaryMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      label: deal.localizedCtaLabel(isArabic),
                      onPressed: onTap,
                      height: AppSpacing.buttonHeightSm,
                      expanded: false,
                      backgroundColor: AppColors.onPrimary,
                      foregroundColor: Color(deal.ctaTextColorHex),
                      borderRadius: AppRadii.radiusPill,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
