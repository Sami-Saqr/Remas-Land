// Hero banner carousel with auto-slide (3 s), gradient bg, dots.

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_buttons.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/home/domain/banner_entity.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    required this.banners,
    required this.onCtaTap,
    super.key,
  });

  final List<BannerEntity> banners;
  final void Function(String categoryId) onCtaTap;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  late final PageController _controller;
  late final Timer _timer;
  int _page = 0;

  static const double _bannerHeight = 184;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _timer = Timer.periodic(AppConstants.bannerAutoSlideDuration, (_) {
      if (!mounted || widget.banners.isEmpty) return;
      final nextPage = (_page + 1) % widget.banners.length;
      _controller.animateToPage(
        nextPage,
        duration: AppConstants.bannerTransitionDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: _bannerHeight,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.banners.length,
            onPageChanged: (pageIndex) => setState(() => _page = pageIndex),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: _BannerCard(
                  banner: widget.banners[index],
                  isPrimaryBanner: index == 0,
                  onCtaTap: () =>
                      widget.onCtaTap(widget.banners[index].targetCategoryId),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.banners.length,
            (index) => AnimatedContainer(
              duration: AppConstants.indicatorAnimationDuration,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: index == _page ? AppSpacing.xxl : AppSpacing.tight,
              height: AppSpacing.tight,
              decoration: BoxDecoration(
                color: index == _page
                    ? context.colors.accentPrimary
                    : context.colors.dotInactive,
                borderRadius: AppRadii.radiusPill,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.banner,
    required this.onCtaTap,
    this.isPrimaryBanner = false,
  });

  final BannerEntity banner;
  final VoidCallback onCtaTap;
  final bool isPrimaryBanner;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = context.isArabic;

    final gradientStart = isPrimaryBanner
        ? AppColors.zMixBannerStart
        : Color(banner.gradientStartHex);
    final gradientEnd = isPrimaryBanner
        ? AppColors.zMixBannerEnd
        : Color(banner.gradientEndHex);
    final imageAsset = isPrimaryBanner ? AppAssets.zMixBottle : banner.imageAsset;
    final title = isPrimaryBanner
        ? strings.zMixBannerTitle
        : banner.localizedTitle(isArabic);
    final subtitle = isPrimaryBanner
        ? strings.zMixBannerSubtitle
        : banner.localizedSubtitle(isArabic);
    final ctaColor = isPrimaryBanner
        ? AppColors.zMixBannerEnd
        : Color(banner.ctaTextColorHex);
    return ClipRRect(
      borderRadius: AppRadii.radiusLg,
      child: Stack(
        children: [
          // Gradient background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [gradientStart, gradientEnd],
                ),
              ),
            ),
          ),
          // Product image card (trailing side, 96x96 rounded)
          PositionedDirectional(
            end: AppSpacing.md,
            top: 0,
            bottom: 0,
            child: Center(
              child: Container(
                width: 96,
                height: 96,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  borderRadius: AppRadii.radiusMd,
                  boxShadow: AppShadows.shadowXs,
                ),
                child: AppProductImage(
                  imagePath: imageAsset,
                  fit: BoxFit.cover,
                  fallback: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          // Text content (leading side)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.md,
              120,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Badge pill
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
                    banner.localizedBadgeText(isArabic),
                    style: AppTypography.overline.copyWith(
                      color: AppColors.onPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: 170,
                  child: Text(
                    title,
                    style: AppTypography.bannerTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    width: 160,
                    child: Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onPrimaryMuted,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                // CTA button
                AppPrimaryButton(
                  label: banner.localizedCtaLabel(isArabic),
                  onPressed: onCtaTap,
                  height: AppSpacing.buttonHeightBanner,
                  expanded: false,
                  backgroundColor: AppColors.onPrimary,
                  foregroundColor: ctaColor,
                  borderRadius: AppRadii.radiusPill,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
