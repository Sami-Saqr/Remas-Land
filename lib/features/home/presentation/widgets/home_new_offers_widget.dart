import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/home/domain/banner_entity.dart';

/// "New Offers" alternating asymmetric bundle cards matching Figma Home
/// nodes 91:631 (Pink Light & Healthy Bundle) and 101:595 (Blue School Break).
class HomeNewOffersSection extends StatelessWidget {
  const HomeNewOffersSection({
    required this.onOfferTap,
    required this.onSeeAll,
    this.offerCards = const [],
    this.onBannerTap,
    super.key,
  });

  final List<BannerEntity> offerCards;
  final VoidCallback onOfferTap;
  final void Function(BannerEntity offer)? onBannerTap;
  final VoidCallback onSeeAll;

  static const List<_OfferBundleData> _defaultBundles = [
    _OfferBundleData(
      title: 'Light & Healthy Bundle!',
      bullets: [
        '250g Light Low-Salt Cheese',
        '¼ kg Fat-Free Cottage Cheese',
        '850ml Fat-Free Pasteurized Milk',
        '2 Large Fat-Free Yogurts',
      ],
      imageAsset: AppAssets.offerHealthawiya,
      hotline: '15446',
      rating: 4.5,
      backgroundColor: AppColors.figmaOfferPink,
      alignLeft: true,
    ),
    _OfferBundleData(
      title: 'School Break Bundle!',
      bullets: [
        '¼ kg Natural Low-Salt Cheese',
        '¼ kg Natural Full-Fat Qareesh Cheese',
        '¼ kg Natural Spread',
        "850 ml Full-Fat Pasteurized Cow's Milk",
      ],
      imageAsset: AppAssets.offerGarasElfosha,
      hotline: '15446',
      rating: 4.5,
      backgroundColor: AppColors.figmaOfferBlue,
      alignLeft: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    final bundles = List.generate(_defaultBundles.length, (i) {
      final base = _defaultBundles[i];
      if (i < offerCards.length) {
        final remote = offerCards[i];
        return _OfferBundleData(
          title: remote.title.isNotEmpty ? remote.title : base.title,
          bullets: base.bullets,
          imageAsset:
              remote.imageAsset.isNotEmpty ? remote.imageAsset : base.imageAsset,
          hotline: base.hotline,
          rating: remote.rating ?? base.rating,
          backgroundColor: base.backgroundColor,
          alignLeft: base.alignLeft,
          banner: remote,
        );
      }
      return base;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.newOffersTitle,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: context.isDarkMode
                      ? colors.inkPrimary
                      : AppColors.authGreen300,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  strings.seeAll,
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.authGreen200,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < bundles.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _AsymmetricOfferCard(
            bundle: bundles[i],
            onTap: () {
              final banner = bundles[i].banner;
              if (banner != null && onBannerTap != null) {
                onBannerTap!(banner);
              } else {
                onOfferTap();
              }
            },
          ),
        ],
      ],
    );
  }
}

class _AsymmetricOfferCard extends StatelessWidget {
  const _AsymmetricOfferCard({
    required this.bundle,
    required this.onTap,
  });

  final _OfferBundleData bundle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = bundle.alignLeft
        ? const BorderRadius.only(
            topRight: Radius.circular(48),
            bottomRight: Radius.circular(48),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(48),
            bottomLeft: Radius.circular(48),
          );

    final margin = bundle.alignLeft
        ? const EdgeInsets.only(right: 52)
        : const EdgeInsets.only(left: 52);

    final textBlock = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bundle.title,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.authGreen500,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in bundle.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: AppTypography.micro.copyWith(
                      fontSize: 9,
                      color: AppColors.figmaInkDeep,
                      height: 1.25,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.micro.copyWith(
                        fontSize: 9,
                        color: AppColors.figmaInkDeep,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final imageBlock = SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ClipOval(
              child: SizedBox(
                width: 82,
                height: 82,
                child: AppProductImage(
                  imagePath: bundle.imageAsset,
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: bundle.alignLeft ? -10 : null,
            right: bundle.alignLeft ? null : -6,
            child: Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.authGreen500,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.phone_in_talk_rounded,
                    size: 11,
                    color: AppColors.authGreen50,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    bundle.hotline,
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authGreen50,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final buyNowPill = GestureDetector(
      onTap: onTap,
      child: Container(
        height: 24,
        width: 80,
        decoration: BoxDecoration(
          color: AppColors.authGreen500,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          context.strings.buyNow,
          style: AppTypography.micro.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.figmaBg,
          ),
        ),
      ),
    );

    final ratingRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.star_rounded,
          size: 16,
          color: AppColors.figmaStarYellow,
        ),
        const SizedBox(width: 4),
        Text(
          bundle.rating.toStringAsFixed(1),
          style: AppTypography.micro.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.figmaInkDeep,
          ),
        ),
      ],
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: EdgeInsets.fromLTRB(
          bundle.alignLeft ? 24 : 18,
          12,
          bundle.alignLeft ? 18 : 24,
          12,
        ),
        decoration: BoxDecoration(
          color: bundle.backgroundColor,
          borderRadius: radius,
        ),
        child: Column(
          children: [
            Row(
              children: bundle.alignLeft
                  ? [textBlock, const SizedBox(width: 10), imageBlock]
                  : [imageBlock, const SizedBox(width: 12), textBlock],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: bundle.alignLeft
                  ? [buyNowPill, ratingRow]
                  : [ratingRow, buyNowPill],
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferBundleData {
  const _OfferBundleData({
    required this.title,
    required this.bullets,
    required this.imageAsset,
    required this.hotline,
    required this.rating,
    required this.backgroundColor,
    required this.alignLeft,
    this.banner,
  });

  final String title;
  final List<String> bullets;
  final String imageAsset;
  final String hotline;
  final double rating;
  final Color backgroundColor;
  final bool alignLeft;
  final BannerEntity? banner;
}
