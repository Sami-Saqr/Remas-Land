import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/supabase/supabase_parsing.dart';
import 'package:remas_land/features/home/domain/banner_entity.dart';
import 'package:remas_land/features/home/presentation/widgets/home_deal_banner_card_widget.dart';

/// Auto-scrolling "Discover Our New Products" banner carousel matching Figma node 56:961.
///
/// Uses remote `home_banners` (`banner_type = 'cover'`) when available and falls
/// back to the 3 bundled Figma cards when offline or before sync.
class HomeCoverCarousel extends StatefulWidget {
  const HomeCoverCarousel({
    required this.onBannerTap,
    this.coverBanners = const [],
    super.key,
  });

  final List<BannerEntity> coverBanners;
  final void Function(String targetCategorySlug) onBannerTap;

  @override
  State<HomeCoverCarousel> createState() => _HomeCoverCarouselState();
}

class _HomeCoverCarouselState extends State<HomeCoverCarousel> {
  static const List<HomeBannerCardSpec> _fallbackCards = [
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerGreenBg,
      productAsset: AppAssets.bannerCheeseGreen,
      discountColor: AppColors.bannerDiscountGold,
    ),
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerBlueBg,
      productAsset: AppAssets.bannerCheeseBlue,
      discountColor: AppColors.bannerDiscountNavy,
    ),
    HomeBannerCardSpec(
      backgroundAsset: AppAssets.bannerRedBg,
      productAsset: AppAssets.bannerCheeseRed,
      discountColor: AppColors.bannerDiscountAmber,
    ),
  ];

  static const int _initialPage = 1000;
  static const double _cardHeight = 139;
  static const double _topProtrusion = 42;

  late final PageController _controller;
  Timer? _timer;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: _initialPage,
      viewportFraction: 0.65,
    );
    _activeIndex = _initialPage % _cardCount;

    _timer = Timer.periodic(AppConstants.bannerAutoSlideDuration, (_) {
      if (!mounted ||
          !_controller.hasClients ||
          !TickerMode.valuesOf(context).enabled) {
        return;
      }
      final nextPage = (_controller.page?.round() ?? _initialPage) + 1;
      _controller.animateToPage(
        nextPage,
        duration: AppConstants.coverCarouselTransitionDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  int get _cardCount => widget.coverBanners.isNotEmpty
      ? widget.coverBanners.length
      : _fallbackCards.length;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<HomeBannerCardSpec> _buildSpecs(bool isArabic) {
    if (widget.coverBanners.isEmpty) return _fallbackCards;
    return List.generate(widget.coverBanners.length, (i) {
      final b = widget.coverBanners[i];
      final fallback = _fallbackCards[i % _fallbackCards.length];
      final bg = (b.backgroundImageAsset?.isNotEmpty ?? false)
          ? b.backgroundImageAsset!
          : fallback.backgroundAsset;
      final img = b.imageAsset.isNotEmpty
          ? b.imageAsset
          : fallback.productAsset;
      final discountColor =
          SupabaseParsing.colorFromHex(b.discountColorHex) ??
          fallback.discountColor;
      return HomeBannerCardSpec(
        backgroundAsset: bg,
        productAsset: img,
        discountColor: discountColor,
        headline: b.localizedTitle(isArabic),
        discountText: b.localizedBadgeText(isArabic),
        description: b.localizedSubtitle(isArabic),
        ctaLabel: b.localizedCtaLabel(isArabic),
        targetCategorySlug: b.targetCategoryId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final specs = _buildSpecs(context.isArabic);
    final safeActiveIndex = _activeIndex % specs.length;

    return Column(
      children: [
        SizedBox(
          height: _cardHeight + _topProtrusion,
          child: PageView.builder(
            controller: _controller,
            clipBehavior: Clip.none,
            onPageChanged: (index) {
              setState(() => _activeIndex = index % specs.length);
            },
            itemBuilder: (context, index) {
              final spec = specs[index % specs.length];
              return Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.tight,
                  ),
                  child: RepaintBoundary(
                    child: HomeDealBannerCard(
                      spec: spec,
                      cardHeight: _cardHeight,
                      onTap: () => widget.onBannerTap(spec.targetCategorySlug),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(specs.length, (index) {
            final isActive = index == safeActiveIndex;
            return Padding(
              padding: EdgeInsetsDirectional.only(
                end: index == specs.length - 1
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
