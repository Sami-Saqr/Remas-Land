import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';

/// Auto-scrolling "Discover Our New Products" carousel matching Figma node 2:850.
/// Each card displays product details text on the left and two product images on the right.
class HomeCoverCarousel extends StatefulWidget {
  const HomeCoverCarousel({required this.onBannerTap, super.key});

  final VoidCallback onBannerTap;

  @override
  State<HomeCoverCarousel> createState() => _HomeCoverCarouselState();
}

class _HomeCoverCarouselState extends State<HomeCoverCarousel> {
  static const List<_DiscoverCardSpec> _cards = [
    _DiscoverCardSpec(
      headline: 'طعم اكتر .. بسعر أقل',
      subline1: 'عروض ريماس لاند',
      subline2: 'خصم لحد %10',
      priceLabel: 'أسعار تبدء من',
      priceValue: '80 جنية',
      topRightImage: AppAssets.discoverCheeseBlue,
      bottomRightImage: AppAssets.discoverCheeseGreen,
    ),
    _DiscoverCardSpec(
      headline: 'حليب طازج .. جودة يومية',
      subline1: 'منتجات ألبان طبيعية %100',
      subline2: 'توصيل مبرد لباب البيت',
      priceLabel: 'أسعار تبدء من',
      priceValue: '45 جنية',
      topRightImage: AppAssets.topMilkBottles,
      bottomRightImage: AppAssets.topZmixBottle,
    ),
    _DiscoverCardSpec(
      headline: 'أجبان كريمي..طعم أصيل',
      subline1: 'تشكيلة جبن ريماس لاند',
      subline2: 'مكونات طبيعية بالكامل',
      priceLabel: 'أسعار تبدء من',
      priceValue: '65 جنية',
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
    return Column(
      children: [
        SizedBox(
          height: 162,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() => _activeIndex = index % _cards.length);
            },
            itemBuilder: (context, index) {
              final card = _cards[index % _cards.length];
              return GestureDetector(
                onTap: widget.onBannerTap,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
                  decoration: const BoxDecoration(
                    borderRadius: AppRadii.radiusLg,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.coverCardGradientStart,
                        AppColors.coverCardGradientEnd,
                      ],
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // Two product images on the right side
                      Positioned(
                        right: -20,
                        top: -60,
                        child: Image.asset(
                          card.topRightImage,
                          width: 120,
                          height: 186,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        right: -20,
                        bottom: -60,
                        child: Image.asset(
                          card.bottomRightImage,
                          width: 120,
                          height: 186,
                          fit: BoxFit.contain,
                        ),
                      ),
                      // Text details on the left side
                      Positioned(
                        left: 20,
                        top: 16,
                        bottom: 16,
                        right: 120,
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
                                    color: AppColors.primary,
                                    height: 1.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  card.subline1,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.inkSubtle,
                                    height: 1.3,
                                  ),
                                ),
                                Text(
                                  card.subline2,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.inkSubtle,
                                    height: 1.3,
                                  ),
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
                                    color: AppColors.inkSubtle,
                                  ),
                                ),
                                Text(
                                  card.priceValue,
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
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
          children: List.generate(_cards.length, (index) {
            final isActive = index == _activeIndex;
            return AnimatedContainer(
              duration: AppConstants.indicatorAnimationDuration,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.primary : AppColors.dotInactive,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DiscoverCardSpec {
  const _DiscoverCardSpec({
    required this.headline,
    required this.subline1,
    required this.subline2,
    required this.priceLabel,
    required this.priceValue,
    required this.topRightImage,
    required this.bottomRightImage,
  });

  final String headline;
  final String subline1;
  final String subline2;
  final String priceLabel;
  final String priceValue;
  final String topRightImage;
  final String bottomRightImage;
}
