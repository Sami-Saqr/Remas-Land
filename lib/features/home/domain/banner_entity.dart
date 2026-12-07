import 'package:freezed_annotation/freezed_annotation.dart';

part 'banner_entity.freezed.dart';

/// Pure domain entity representing a Home promo banner or curated deal card.
@freezed
abstract class BannerEntity with _$BannerEntity {
  const factory BannerEntity({
    required String id,
    required String badgeText,
    @Default('') String badgeTextAr,
    required String title,
    @Default('') String titleAr,
    String? subtitle,
    String? subtitleAr,
    required String ctaLabel,
    @Default('') String ctaLabelAr,
    required String targetCategoryId,
    required String imageAsset,
    required int gradientStartHex,
    required int gradientEndHex,
    required int ctaTextColorHex,
    required String bannerType,
    required int sortOrder,
  }) = _BannerEntity;

  const BannerEntity._();

  String localizedBadgeText(bool isArabic) =>
      isArabic && badgeTextAr.isNotEmpty ? badgeTextAr : badgeText;

  String localizedTitle(bool isArabic) =>
      isArabic && titleAr.isNotEmpty ? titleAr : title;

  String? localizedSubtitle(bool isArabic) =>
      isArabic && subtitleAr != null && subtitleAr!.isNotEmpty
          ? subtitleAr
          : subtitle;

  String localizedCtaLabel(bool isArabic) =>
      isArabic && ctaLabelAr.isNotEmpty ? ctaLabelAr : ctaLabel;
}
