import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Auto-scrolling "Discover Our New Products" carousel matching Figma node 2:850.
class HomeCoverCarousel extends StatefulWidget {
  const HomeCoverCarousel({required this.onBannerTap, super.key});

  final VoidCallback onBannerTap;

  @override
  State<HomeCoverCarousel> createState() => _HomeCoverCarouselState();
}

class _HomeCoverCarouselState extends State<HomeCoverCarousel> {
  static const List<({String topRightImage, String bottomRightImage})>
      _cardImages = [
    (
      topRightImage: AppAssets.discoverCheeseBlue,
      bottomRightImage: AppAssets.discoverCheeseGreen,
    ),
    (
      topRightImage: AppAssets.topMilkBottles,
      bottomRightImage: AppAssets.topZmixBottle,
    ),
    (
      topRightImage: AppAssets.recSpreadCheese,
      bottomRightImage: AppAssets.redSpreadCheese,
    ),
  ];

  static const int _initialPage = 999;

  late final PageController _controller;
  Timer? _timer;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: _initialPage,
      viewportFraction: 0.88,
    );

    _timer = Timer.periodic(AppConstants.bannerAutoSlideDuration, (_) {
      if (!mounted || !_controller.hasClients) return;
      final nextPage = (_controller.page?.round() ?? _initialPage) + 1;
      _controller.animateToPage(
        nextPage,
        duration: AppConstants.coverCarouselTransitionDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final localizedCards = strings.coverCards;
    final count = localizedCards.length;

    return Column(
      children: [
        SizedBox(
          height: 162,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() => _activeIndex = index % count);
            },
            itemBuilder: (context, index) {
              final cardIndex = index % count;
              final card = localizedCards[cardIndex];
              final imgs = _cardImages[cardIndex];
              return GestureDetector(
                onTap: widget.onBannerTap,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.radiusLg,
                    border: isDark ? Border.all(color: colors.border) : null,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.coverGradientStart,
                        colors.coverGradientEnd,
                      ],
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // Two product images on the trailing side
                      PositionedDirectional(
                        end: -20,
                        top: -60,
                        child: Image.asset(
                          imgs.topRightImage,
                          width: 120,
                          height: 186,
                          fit: BoxFit.contain,
                        ),
                      ),
                      PositionedDirectional(
                        end: -20,
                        bottom: -60,
                        child: Image.asset(
                          imgs.bottomRightImage,
                          width: 120,
                          height: 186,
                          fit: BoxFit.contain,
                        ),
                      ),
                      // Text details on the leading side
                      PositionedDirectional(
                        start: 20,
                        top: 16,
                        bottom: 16,
                        end: 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.headline,
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: colors.accentPrimary,
                                    height: 1.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  card.subline1,
                                  style: AppTypography.caption.copyWith(
                                    color: colors.inkSecondary,
                                    height: 1.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  card.subline2,
                                  style: AppTypography.caption.copyWith(
                                    color: colors.inkSecondary,
                                    height: 1.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.priceLabel,
                                  style: AppTypography.micro.copyWith(
                                    fontSize: AppSpacing.compact,
                                    color: colors.inkMuted,
                                  ),
                                ),
                                Text(
                                  card.priceValue,
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: colors.accentPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final isActive = index == _activeIndex;
            return AnimatedContainer(
              duration: AppConstants.indicatorAnimationDuration,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? colors.accentPrimary : colors.dotInactive,
              ),
            );
          }),
        ),
      ],
    );
  }
}
