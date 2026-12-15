import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/features/home/presentation/widgets/home_deal_banner_card_widget.dart';

/// Auto-scrolling "Discover Our New Products" banner carousel matching Figma node 56:961.
class HomeCoverCarousel extends StatefulWidget {
  const HomeCoverCarousel({required this.onBannerTap, super.key});

  final VoidCallback onBannerTap;

  @override
  State<HomeCoverCarousel> createState() => _HomeCoverCarouselState();
}

class _HomeCoverCarouselState extends State<HomeCoverCarousel> {
  static const List<HomeBannerCardSpec> _cards = [
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerGreenBg,
      productAsset: AppAssets.bannerCheeseGreen,
      discountColor: Color(0xFFE0A839),
    ),
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerBlueBg,
      productAsset: AppAssets.bannerCheeseBlue,
      discountColor: Color(0xFF003581),
    ),
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerRedBg,
      productAsset: AppAssets.bannerCheeseRed,
      discountColor: Color(0xFFEB9E12),
    ),
  ];

  static const int _initialPage = 1000;
  static const double _cardHeight = 139;
  static const double _topProtrusion = 42;

  late final PageController _controller;
  Timer? _timer;
  int _activeIndex = _initialPage % _cards.length;

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: _initialPage,
      viewportFraction: 0.65,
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
    final colors = context.colors;

    return Column(
      children: [
        SizedBox(
          height: _cardHeight + _topProtrusion,
          child: PageView.builder(
            controller: _controller,
            clipBehavior: Clip.none,
            onPageChanged: (index) {
              setState(() => _activeIndex = index % _cards.length);
            },
            itemBuilder: (context, index) {
              final spec = _cards[index % _cards.length];
              return Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.tight,
                  ),
                  child: HomeDealBannerCard(
                    spec: spec,
                    cardHeight: _cardHeight,
                    onTap: widget.onBannerTap,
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
            return Padding(
              padding: EdgeInsetsDirectional.only(
                end: index == _cards.length - 1
                    ? AppSpacing.none
                    : AppSpacing.xs,
              ),
              child: AnimatedContainer(
                duration: AppConstants.indicatorAnimationDuration,
                curve: Curves.easeOutCubic,
                width: isActive ? AppSpacing.xxl : AppSpacing.sm,
                height: isActive ? AppSpacing.sm : 5,
                decoration: BoxDecoration(
                  color: isActive ? colors.authPrimary : colors.authDotInactive,
                  borderRadius: AppRadii.radiusAuthButton,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
